import 'package:dastv/features/tv_pairing/domain/pairing_page_texts.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_server.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_session.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_submission.dart';
import 'package:dastv/features/tv_pairing/presentation/pairing_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// Adresse locale d'exemple (réseau privé).
const fakeTvAddress = '192.168.1.42';

/// Serveur de jumelage en mémoire : garde la session et les rappels pour
/// que les tests jouent le rôle du téléphone.
final class FakePairingHost implements PairingServerHost {
  FakePairingHost({this.port = 8080, this.failure});

  final int port;

  /// Erreur levée au démarrage.
  Object? failure;

  int starts = 0;
  int closes = 0;
  PairingSession? session;
  PairingPageTexts? texts;
  PairingSubmitHandler? onSubmit;
  void Function(PairingEvent event)? onEvent;

  bool get running => starts > closes;

  @override
  Future<PairingServerHandle> start({
    required String address,
    required PairingSession session,
    required PairingPageTexts texts,
    required PairingSubmitHandler onSubmit,
    required void Function(PairingEvent event) onEvent,
  }) async {
    final failure = this.failure;
    if (failure != null) throw failure;
    starts++;
    this.session = session;
    this.texts = texts;
    this.onSubmit = onSubmit;
    this.onEvent = onEvent;
    return _FakeHandle(this, address);
  }

  /// Le téléphone envoie [submission].
  Future<PairingOutcome> submit(PairingSubmission submission) {
    onEvent!(PairingEvent.request);
    return onSubmit!(submission);
  }
}

final class _FakeHandle implements PairingServerHandle {
  _FakeHandle(this._host, this.address);

  final FakePairingHost _host;

  @override
  final String address;

  @override
  int get port => _host.port;

  @override
  Future<void> close() async => _host.closes++;
}

final class FakeAddressFinder implements LocalAddressFinder {
  const FakeAddressFinder([this.address = fakeTvAddress]);

  final String? address;

  @override
  Future<String?> find() async => address;
}

/// Jumelage sans réseau pour les tests d'écrans.
List<Override> pairingOverrides({
  FakePairingHost? host,
  String? address = fakeTvAddress,
}) => [
  pairingServerHostProvider.overrideWithValue(host ?? FakePairingHost()),
  localAddressFinderProvider.overrideWithValue(FakeAddressFinder(address)),
];
