import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../../sources/domain/playlist_importer.dart';
import '../../sources/domain/source_naming.dart';
import '../../sources/domain/xtream_server.dart';
import '../../sources/presentation/add_source_controller.dart';
import '../../sources/presentation/add_source_screen.dart';
import '../domain/pairing_page_texts.dart';
import '../domain/pairing_server.dart';
import '../domain/pairing_session.dart';
import '../domain/pairing_submission.dart';
import 'pairing_providers.dart';

/// Étape du jumelage, vue de la TV.
enum PairingStatus {
  /// Recherche de l'adresse locale, démarrage du serveur.
  starting,

  /// QR code, adresse et code affichés.
  ready,

  /// Aucune adresse locale : saisie à la télécommande seulement.
  noNetwork,

  /// Le serveur n'a pas démarré.
  unavailable,

  /// Arrêt après 5 minutes sans requête (RG12).
  expired,

  /// Arrêt après 5 requêtes invalides.
  closed,

  /// Source reçue et ajoutée : serveur arrêté (RG12).
  added,
}

/// État du jumelage affiché sur la TV.
final class PairingState {
  const PairingState({
    this.status = PairingStatus.starting,
    this.host,
    this.port,
    this.token,
    this.code,
    this.phoneSeen = false,
    this.networkHint = false,
    this.failure,
  });

  final PairingStatus status;
  final String? host;
  final int? port;
  final String? token;

  /// Code à 6 chiffres, sans espace.
  final String? code;

  /// Une requête est arrivée : un appareil joint la TV.
  final bool phoneSeen;

  /// 60 s sans aucune requête : expliquer le problème de réseau.
  final bool networkHint;

  /// Dernier ajout refusé, envoyé par le téléphone.
  final String? failure;

  /// Adresse en clair : `http://192.168.1.42:8080`.
  String? get address => host == null || port == null
      ? null
      : port == 80
      ? 'http://$host'
      : 'http://$host:$port';

  /// Contenu du QR code : l'adresse, `/pair` et le jeton (RG13).
  String? get qrData {
    final address = this.address;
    final token = this.token;
    if (status != PairingStatus.ready || address == null || token == null) {
      return null;
    }
    return '$address/pair?t=${Uri.encodeQueryComponent(token)}';
  }

  PairingState copyWith({
    PairingStatus? status,
    String? token,
    String? code,
    bool? phoneSeen,
    bool? networkHint,
    String? Function()? failure,
  }) => PairingState(
    status: status ?? this.status,
    host: host,
    port: port,
    token: token ?? this.token,
    code: code ?? this.code,
    phoneSeen: phoneSeen ?? this.phoneSeen,
    networkHint: networkHint ?? this.networkHint,
    failure: failure == null ? this.failure : failure(),
  );
}

/// Jumelage par QR code (US09, RG12 à RG14, ADR 0031).
///
/// Le serveur démarre avec [start], à l'ouverture de l'écran Bienvenue ou
/// Ajouter une source de la TV, et s'arrête :
/// - après une source ajoutée ;
/// - à la sortie de l'écran (le provider est libéré) ;
/// - après 5 minutes sans requête ;
/// - après 5 requêtes invalides.
///
/// Une source reçue passe par les contrôles de la saisie manuelle, puis
/// par le même [AddSourceController] (RG14) : l'écran montre la même
/// progression et le même toast.
class PairingController extends Notifier<PairingState> {
  /// Sans aucune requête après ce délai, l'écran explique le problème.
  static const Duration networkHintDelay = Duration(seconds: 60);

  /// Sans requête pendant ce délai, le serveur s'arrête (RG12).
  static const Duration inactivityTimeout = Duration(minutes: 5);

  PairingSession? _session;
  PairingServerHandle? _server;
  Timer? _hintTimer;
  Timer? _idleTimer;
  AppLocalizations? _l10n;
  int _generation = 0;

  @override
  PairingState build() {
    // Garde l'ajout en vie pendant un import lancé par le téléphone.
    ref.listen(addSourceControllerProvider, (_, _) {});
    ref.onDispose(() {
      _generation++;
      unawaited(_stop());
    });
    return const PairingState();
  }

  /// Démarre, ou relance, le jumelage ; la page du téléphone est écrite
  /// dans la langue de [l10n].
  Future<void> start(AppLocalizations l10n) async {
    _l10n = l10n;
    final generation = ++_generation;
    await _stop();
    if (!ref.mounted || generation != _generation) return;
    state = const PairingState();
    final host = await ref.read(localAddressFinderProvider).find();
    if (!ref.mounted || generation != _generation) return;
    if (host == null) {
      state = const PairingState(status: PairingStatus.noNetwork);
      return;
    }
    final session = PairingSession();
    final PairingServerHandle server;
    try {
      server = await ref
          .read(pairingServerHostProvider)
          .start(
            address: host,
            session: session,
            texts: pairingPageTexts(l10n),
            onSubmit: _onSubmit,
            onEvent: _onEvent,
          );
    } on Object catch (error) {
      AppLog.warning('Jumelage : serveur indisponible', error: error);
      if (ref.mounted && generation == _generation) {
        state = const PairingState(status: PairingStatus.unavailable);
      }
      return;
    }
    if (!ref.mounted || generation != _generation) {
      await server.close();
      return;
    }
    _session = session;
    _server = server;
    state = PairingState(
      status: PairingStatus.ready,
      host: server.address,
      port: server.port,
      token: session.token,
      code: session.code,
    );
    _hintTimer = Timer(networkHintDelay, () {
      if (ref.mounted && !state.phoneSeen && _server != null) {
        state = state.copyWith(networkHint: true);
      }
    });
    _restartIdleTimer();
  }

  void _onEvent(PairingEvent event) {
    if (!ref.mounted || _server == null) return;
    switch (event) {
      case PairingEvent.request:
        _hintTimer?.cancel();
        _restartIdleTimer();
        if (!state.phoneSeen || state.networkHint) {
          state = state.copyWith(phoneSeen: true, networkHint: false);
        }
      case PairingEvent.secretsChanged:
        final session = _session;
        if (session != null) {
          state = state.copyWith(token: session.token, code: session.code);
        }
      case PairingEvent.closed:
        _finish(PairingStatus.closed);
    }
  }

  Future<PairingOutcome> _onSubmit(PairingSubmission submission) async {
    final l10n = _l10n;
    if (!ref.mounted || l10n == null) return const PairingBusy();
    if (ref.read(addSourceControllerProvider).busy) return const PairingBusy();

    // RG14 : les contrôles de la saisie manuelle (US01, US05).
    final errors = pairingFieldErrors(submission, l10n);
    if (errors.isNotEmpty) return PairingInvalidFields(errors);

    // Un import peut durer : pas d'arrêt pour inactivité pendant ce temps.
    _idleTimer?.cancel();
    state = state.copyWith(failure: () => null);
    final mode = switch (submission) {
      M3uPairingSubmission() => AddSourceMode.url,
      XtreamPairingSubmission() => AddSourceMode.xtream,
    };
    final request = switch (submission) {
      M3uPairingSubmission(:final url) => AddSourceRequest(
        mode: mode,
        name: submission.name,
        url: url,
        untitledName: l10n.channelUntitled('{n}'),
      ),
      XtreamPairingSubmission(
        :final server,
        :final username,
        :final password,
      ) =>
        AddSourceRequest(
          mode: mode,
          name: submission.name,
          server: server,
          username: username,
          password: password,
          untitledName: l10n.channelUntitled('{n}'),
        ),
    };
    await ref.read(addSourceControllerProvider.notifier).submit(request);
    if (!ref.mounted) return PairingFailed(message: l10n.errorStorage);
    final result = ref.read(addSourceControllerProvider);
    final report = result.report;
    if (result.phase == AddSourcePhase.done && report != null) {
      // La réponse part d'abord, puis le serveur s'arrête (RG12).
      Timer.run(() => _finish(PairingStatus.added));
      return PairingAdded(
        summary: importSummary(l10n, result.sourceName ?? '', report),
      );
    }
    _restartIdleTimer();
    final error = result.error;
    if (error == null) {
      return PairingFailed(message: l10n.pairingCancelledOnTv);
    }
    if (error.failure == PlaylistImportFailure.nameTaken) {
      return PairingInvalidFields({PairingField.name: l10n.errorNameTaken});
    }
    final message = importErrorMessage(l10n, error, mode: mode);
    if (ref.mounted) state = state.copyWith(failure: () => message);
    return PairingFailed(
      message: message,
      field: switch (mode) {
        AddSourceMode.xtream =>
          error.failure == PlaylistImportFailure.rejected
              ? PairingField.password
              : PairingField.server,
        _ => PairingField.url,
      },
    );
  }

  void _restartIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(inactivityTimeout, () => _finish(PairingStatus.expired));
  }

  /// Arrête le serveur et affiche [status].
  void _finish(PairingStatus status) {
    unawaited(_stop());
    if (ref.mounted) {
      state = PairingState(status: status);
    }
  }

  Future<void> _stop() async {
    _hintTimer?.cancel();
    _idleTimer?.cancel();
    _hintTimer = null;
    _idleTimer = null;
    _session = null;
    final server = _server;
    _server = null;
    if (server == null) return;
    try {
      await server.close();
    } on Object catch (error) {
      AppLog.warning('Jumelage : arrêt du serveur', error: error);
    }
  }
}

final pairingControllerProvider =
    NotifierProvider.autoDispose<PairingController, PairingState>(
      PairingController.new,
    );

/// Contrôles de la saisie manuelle (RG14) : URL bien formée, serveur,
/// identifiant et mot de passe renseignés.
Map<PairingField, String> pairingFieldErrors(
  PairingSubmission submission,
  AppLocalizations l10n,
) => switch (submission) {
  M3uPairingSubmission(:final url) => {
    if (!isValidPlaylistUrl(url)) PairingField.url: l10n.errorUrlInvalid,
  },
  XtreamPairingSubmission(:final server, :final username, :final password) => {
    if (normalizeXtreamServer(server) == null)
      PairingField.server: l10n.errorServerInvalid,
    if (username.trim().isEmpty)
      PairingField.username: l10n.errorUsernameMissing,
    if (password.isEmpty) PairingField.password: l10n.errorPasswordMissing,
  },
};

/// Textes de la page du téléphone, dans la langue de l'app sur la TV.
PairingPageTexts pairingPageTexts(AppLocalizations l10n) => PairingPageTexts(
  languageCode: l10n.localeName.split('_').first,
  appName: l10n.appTitle,
  pageTitle: l10n.pairingPageTitle,
  codeHeading: l10n.pairingPageCodeHeading,
  codeText: l10n.pairingPageCodeText,
  codeLabel: l10n.pairingPageCodeField,
  codeSubmit: l10n.pairingPageCodeSubmit,
  codeWrong: l10n.pairingPageCodeWrong,
  formHeading: l10n.pairingPageFormHeading,
  typeLabel: l10n.addSourceType,
  typeM3u: l10n.addSourceTypeM3u,
  typeXtream: l10n.addSourceTypeXtream,
  nameLabel: l10n.addSourceName,
  nameHint: l10n.pairingPageNameHint,
  urlLabel: l10n.addSourceUrl,
  serverLabel: l10n.addSourceServer,
  usernameLabel: l10n.addSourceUsername,
  passwordLabel: l10n.addSourcePassword,
  submit: l10n.pairingPageSubmit,
  sending: l10n.pairingPageSending,
  warning: l10n.pairingPageWarning,
  doneHeading: l10n.pairingPageDoneHeading,
  doneText: l10n.pairingPageDoneText,
  refusedHeading: l10n.pairingPageRefusedHeading,
  refusedText: l10n.pairingPageRefusedText,
  busyHeading: l10n.pairingPageBusyHeading,
  busyText: l10n.pairingPageBusyText,
  closedHeading: l10n.pairingPageClosedHeading,
  closedText: l10n.pairingPageClosedText,
  noContent: l10n.welcomeNoContent,
);
