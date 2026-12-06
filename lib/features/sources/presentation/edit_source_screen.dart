import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_field.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/design/widgets/v_nav_pill.dart';
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../../epg/domain/epg_importer.dart';
import '../../epg/presentation/epg_providers.dart';
import '../domain/playlist_importer.dart';
import '../domain/source.dart';
import '../domain/source_naming.dart';
import '../domain/xtream_server.dart';
import 'add_source_screen.dart'
    show GuideSourceField, SourceAdvancedSection, XtreamCredentialsFields;
import 'source_refresh_controller.dart';
import 'sources_providers.dart';

/// Largeur maximale du formulaire sur PC (comme PC-02).
const double _formMaxWidth = 640;

/// « Modifier » une source (US11) : nom (unique), URL, URL du guide,
/// User-Agent et Referer. Même présentation que l'ajout (PC-02, MO-02).
///
/// Une source issue d'un fichier local n'a pas d'URL à modifier :
/// « Rafraîchir » redemande le fichier. Une source Xtream montre son
/// serveur, son identifiant et un mot de passe vide qui garde l'actuel
/// (US05) ; si ses identifiants ne sont plus dans le coffre, ils sont
/// redemandés. Si l'URL, les en-têtes ou les identifiants changent, la
/// source se rafraîchit dès l'enregistrement, pour ne pas garder les
/// chaînes de l'ancienne adresse sous l'état « À jour ».
///
/// Le guide peut venir d'un fichier XMLTV de l'appareil (US04) : un nouveau
/// fichier choisi est importé après l'enregistrement, dans la file des
/// rafraîchissements.
class EditSourceScreen extends ConsumerStatefulWidget {
  const EditSourceScreen({
    super.key,
    required this.sourceId,
    required this.onDone,
  });

  final int sourceId;

  /// Enregistré, annulé ou source introuvable : revenir à l'écran Sources.
  final VoidCallback onDone;

  @override
  ConsumerState<EditSourceScreen> createState() => _EditSourceScreenState();
}

class _EditSourceScreenState extends ConsumerState<EditSourceScreen> {
  final _name = TextEditingController();
  final _url = TextEditingController();
  final _epg = TextEditingController();
  final _userAgent = TextEditingController();
  final _referer = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();

  Source? _source;
  bool _loaded = false;
  bool _advanced = false;
  bool _saving = false;
  String? _nameError;
  String? _urlError;
  String? _usernameError;
  String? _passwordError;

  /// Identifiant Xtream du coffre ; `null` : identifiants à ressaisir.
  String? _currentUsername;

  /// Nom du guide local (actuel ou choisi) ; `null` : guide par URL.
  String? _guideFileName;

  /// Fichier choisi dans cet écran, à importer à l'enregistrement.
  PickedGuideFile? _guideFile;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _url,
      _epg,
      _userAgent,
      _referer,
      _username,
      _password,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final source = await ref
        .read(sourceRepositoryProvider)
        .find(widget.sourceId);
    if (!mounted) return;
    if (source == null) {
      widget.onDone();
      return;
    }
    if (source.isXtream) {
      _currentUsername = await ref
          .read(sourceRepositoryProvider)
          .xtreamUsername(source.id);
      if (!mounted) return;
      _username.text = _currentUsername ?? '';
    }
    _name.text = source.name;
    if (!source.isLocalFile) _url.text = source.url;
    _guideFileName = source.localGuideName;
    _epg.text = _guideFileName == null ? source.epgUrl ?? '' : '';
    _userAgent.text = source.userAgent ?? '';
    _referer.text = source.referer ?? '';
    setState(() {
      _source = source;
      _loaded = true;
      _advanced = source.userAgent != null || source.referer != null;
    });
  }

  Future<void> _pickGuideFile() async {
    final file = await ref.read(guideFilePickerProvider)();
    if (!mounted || file == null) return;
    setState(() {
      _guideFile = file;
      _guideFileName = file.name;
    });
  }

  Future<void> _save(AppLocalizations l10n) async {
    final source = _source;
    if (source == null || _saving) return;
    final typedName = _name.text.trim();
    final xtream = source.isXtream;
    final server = xtream ? normalizeXtreamServer(_url.text) : null;
    final url = source.isLocalFile
        ? source.url
        : (server != null ? xtreamServerUrl(server) : _url.text.trim());
    final String? urlError;
    if (xtream) {
      urlError = server == null ? l10n.errorServerInvalid : null;
    } else {
      urlError = !source.isLocalFile && !isValidPlaylistUrl(url)
          ? l10n.errorUrlInvalid
          : null;
    }
    final username = _username.text.trim();
    final password = _password.text;
    final usernameError = xtream && username.isEmpty
        ? l10n.errorUsernameMissing
        : null;
    // Sans identifiants dans le coffre, le mot de passe est obligatoire.
    final passwordError = xtream && _currentUsername == null && password.isEmpty
        ? l10n.errorPasswordMissing
        : null;
    setState(() {
      _urlError = urlError;
      _usernameError = usernameError;
      _passwordError = passwordError;
      _nameError = null;
    });
    if (urlError != null || usernameError != null || passwordError != null) {
      return;
    }

    final credentialsChanged =
        xtream && (username != _currentUsername || password.isNotEmpty);
    final edit = SourceEdit(
      // Nom effacé : l'actuel est gardé.
      name: typedName.isEmpty ? source.name : typedName,
      url: url,
      epgUrl: switch (_guideFileName) {
        final name? => localFileSourceUrl(name),
        null => _filled(_epg.text),
      },
      userAgent: _filled(_userAgent.text),
      referer: _filled(_referer.text),
      username: credentialsChanged ? username : null,
      newPassword: credentialsChanged && password.isNotEmpty ? password : null,
    );
    setState(() => _saving = true);
    try {
      await ref.read(sourceRepositoryProvider).update(source.id, edit);
    } on PlaylistImportException catch (error) {
      // Coffre inaccessible : le reste est enregistré, pas les identifiants.
      if (!mounted) return;
      setState(() => _saving = false);
      showVToast(
        context,
        message: error.failure == PlaylistImportFailure.credentialsMissing
            ? l10n.errorCredentialsMissing
            : l10n.errorVault,
        tone: VToastTone.error,
      );
      return;
    } on SourceNameTakenException {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _nameError = l10n.errorNameTaken;
      });
      return;
    } catch (error, stackTrace) {
      AppLog.error(
        'Modification de la source : échec',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      showVToast(context, message: l10n.errorStorage, tone: VToastTone.error);
      return;
    }
    if (!mounted) return;
    final refresh =
        edit.changesDownload(source, currentUsername: _currentUsername) &&
        !source.isLocalFile;
    final guideFile = _guideFile;
    if (refresh || guideFile != null) {
      final updated = await ref.read(sourceRepositoryProvider).find(source.id);
      if (updated != null && mounted) {
        final controller = ref.read(sourceRefreshControllerProvider.notifier);
        if (refresh) {
          unawaited(
            controller.refresh(
              updated,
              untitledName: l10n.channelUntitled('{n}'),
            ),
          );
        }
        // Après le rafraîchissement : la même file les enchaîne.
        if (guideFile != null) {
          unawaited(controller.importGuideFile(updated, guideFile));
        }
      }
    }
    if (!mounted) return;
    showVToast(context, message: l10n.editSourceSaved(edit.name));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final body = _loaded ? _form(context, l10n, mobile) : const SizedBox();
    return Scaffold(
      body: mobile
          ? _mobileLayout(context, l10n, body)
          : _desktopLayout(context, l10n, body),
    );
  }

  Widget _mobileLayout(
    BuildContext context,
    AppLocalizations l10n,
    Widget body,
  ) {
    final space = context.verre.space;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VMobileHeader.navbar(
          title: l10n.editSourceTitle,
          leading: VButton(
            label: l10n.actionCancel,
            variant: VButtonVariant.link,
            onPressed: widget.onDone,
          ),
          trailing: VButton(
            label: l10n.editSourceSave,
            variant: VButtonVariant.link,
            onPressed: _loaded && !_saving ? () => _save(l10n) : null,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              space.s5,
              space.s6,
              space.s5,
              space.s8 + MediaQuery.paddingOf(context).bottom,
            ),
            child: body,
          ),
        ),
      ],
    );
  }

  Widget _desktopLayout(
    BuildContext context,
    AppLocalizations l10n,
    Widget body,
  ) {
    final verre = context.verre;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VTopBar(
            brand: VIconButton(
              icon: VIcons.left,
              semanticLabel: l10n.actionBack,
              variant: VIconButtonVariant.solid,
              onPressed: widget.onDone,
            ),
            navigation: Semantics(
              header: true,
              child: Text(l10n.editSourceTitle, style: verre.text.headline),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: verre.space.s6,
                vertical: verre.space.s12,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _formMaxWidth),
                  child: body,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n, bool mobile) {
    final verre = context.verre;
    final colors = verre.colors;
    final source = _source!;
    final gap = mobile ? verre.space.s5 : verre.space.s6;
    final xtream = source.isXtream;
    final missing = xtream && _currentUsername == null;

    final children = <Widget>[
      if (!mobile)
        Semantics(
          header: true,
          child: Text(source.name, style: verre.text.title2),
        ),
      VField(
        label: l10n.addSourceName,
        controller: _name,
        placeholder: source.name,
        hint: l10n.addSourceNameHint,
        error: _nameError,
        textInputAction: TextInputAction.next,
        onChanged: (_) {
          if (_nameError != null) setState(() => _nameError = null);
        },
      ),
      if (source.isLocalFile)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.addSourceFile,
              style: verre.text.footnote.copyWith(
                fontWeight: VerreMetrics.fieldLabelWeight,
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: verre.space.s2),
            Text(
              Uri.decodeComponent(
                Uri.parse(source.url).pathSegments.lastOrNull ?? '',
              ),
              style: verre.text.callout.copyWith(color: colors.textPrimary),
            ),
            SizedBox(height: verre.space.s2),
            Text(
              l10n.editSourceFileHint,
              style: verre.text.footnote.copyWith(color: colors.textTertiary),
            ),
          ],
        )
      else
        VField(
          label: xtream ? l10n.addSourceServer : l10n.addSourceUrl,
          controller: _url,
          placeholder: xtream ? 'http://' : 'https://',
          error: _urlError,
          keyboardType: TextInputType.url,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.url],
          onChanged: (_) {
            if (_urlError != null) setState(() => _urlError = null);
          },
        ),
      if (xtream)
        XtreamCredentialsFields(
          username: _username,
          password: _password,
          usernameError: _usernameError,
          passwordError: _passwordError,
          passwordPlaceholder: missing ? null : l10n.editSourcePasswordKeep,
          passwordHint: missing
              ? l10n.errorCredentialsMissing
              : l10n.editSourcePasswordHint,
          onChanged: () {
            if (_usernameError != null || _passwordError != null) {
              setState(() {
                _usernameError = null;
                _passwordError = null;
              });
            }
          },
        ),
      GuideSourceField(
        controller: _epg,
        fileName: _guideFileName,
        placeholder: xtream ? l10n.addSourceXtreamEpgPlaceholder : null,
        hint: xtream ? l10n.addSourceXtreamEpgHint : l10n.addSourceEpgHint,
        onPickFile: _pickGuideFile,
        onRemoveFile: () => setState(() {
          _guideFile = null;
          _guideFileName = null;
        }),
      ),
      SourceAdvancedSection(
        expanded: _advanced,
        onToggle: () => setState(() => _advanced = !_advanced),
        children: [
          VField(
            label: l10n.addSourceUserAgent,
            controller: _userAgent,
            autocorrect: false,
            raised: true,
          ),
          VField(
            label: l10n.addSourceReferer,
            controller: _referer,
            hint: l10n.addSourceHeadersHint,
            keyboardType: TextInputType.url,
            autocorrect: false,
            onSubmitted: (_) => _save(l10n),
            raised: true,
          ),
        ],
      ),
      if (!mobile)
        Wrap(
          alignment: WrapAlignment.end,
          spacing: verre.space.s3,
          runSpacing: verre.space.s3,
          children: [
            VButton(
              label: l10n.actionCancel,
              variant: VButtonVariant.plain,
              onPressed: widget.onDone,
            ),
            VButton(
              label: l10n.editSourceSave,
              onPressed: _saving ? null : () => _save(l10n),
            ),
          ],
        ),
    ];

    return FocusTraversalGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      ),
    );
  }
}

String? _filled(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
