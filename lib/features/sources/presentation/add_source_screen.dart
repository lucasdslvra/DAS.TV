import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_field.dart';
import '../../../core/design/widgets/v_focusable.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/design/widgets/v_nav_pill.dart';
import '../../../core/design/widgets/v_progress.dart';
import '../../../core/design/widgets/v_tv_keyboard.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../epg/domain/epg_importer.dart';
import '../../epg/presentation/default_guide_controller.dart';
import '../../epg/presentation/epg_providers.dart';
import '../../tv_pairing/presentation/pairing_panel.dart';
import '../domain/playlist_importer.dart';
import '../domain/playlist_loader.dart';
import '../domain/source_naming.dart';
import '../domain/xtream_server.dart';
import 'add_source_controller.dart';
import 'import_completion.dart';
import 'sources_providers.dart';

/// Largeur maximale du formulaire sur PC (maquette PC-02).
const double _formMaxWidth = 640;

/// Ajouter une source : playlist M3U par URL ou fichier local (US01), ou
/// compte Xtream Codes (US05 ; maquettes PC-02 et MO-02). Les identifiants
/// Xtream vont au coffre du système, jamais en base (RG6).
///
/// Pendant l'import, le formulaire laisse la place à la progression ; à la
/// fin, un toast résume l'import et [onImported] ouvre la liste des
/// chaînes.
class AddSourceScreen extends ConsumerStatefulWidget {
  const AddSourceScreen({
    super.key,
    required this.onImported,
    required this.onClose,
    this.initialMode = AddSourceMode.url,
    this.initialTvView = AddSourceTvView.pairing,
  });

  /// Import terminé : ouvrir l'Accueil (premier import, US13) ou la liste
  /// des chaînes.
  final VoidCallback onImported;

  /// Onglet ouvert d'abord : URL, Xtream ou fichier (cartes de l'écran
  /// Bienvenue, US13, US05).
  final AddSourceMode initialMode;

  /// Annuler ou revenir en arrière.
  final VoidCallback onClose;

  /// TV : vue ouverte d'abord. « Saisir avec la télécommande » de l'écran
  /// Bienvenue ouvre directement la saisie (US09).
  final AddSourceTvView initialTvView;

  @override
  ConsumerState<AddSourceScreen> createState() => _AddSourceScreenState();
}

/// Vues de l'ajout de source sur TV (US09).
enum AddSourceTvView {
  /// QR code, adresse et code : la source vient du téléphone.
  pairing,

  /// TV-02 : formulaire et clavier à l'écran, à la télécommande.
  remote,
}

class _AddSourceScreenState extends ConsumerState<AddSourceScreen> {
  final _name = TextEditingController();
  final _url = TextEditingController();
  final _epg = TextEditingController();
  final _userAgent = TextEditingController();
  final _referer = TextEditingController();
  final _server = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();

  late AddSourceMode _mode = widget.initialMode;
  late AddSourceTvView _tvView = widget.initialTvView;

  /// TV : champs suivis par le clavier à l'écran, qui écrit dans le
  /// dernier focalisé.
  final _urlFocus = FocusNode();
  final _serverFocus = FocusNode();
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();
  TextEditingController? _keyboardTarget;

  List<(FocusNode, TextEditingController)> get _keyboardFields => [
    (_urlFocus, _url),
    (_serverFocus, _server),
    (_usernameFocus, _username),
    (_passwordFocus, _password),
  ];
  PickedPlaylistFile? _file;

  /// Guide XMLTV choisi sur l'appareil (US04), à la place de l'URL.
  PickedGuideFile? _guideFile;
  bool _advanced = false;

  /// Erreurs de saisie relevées avant l'import.
  String? _urlError;
  String? _fileError;
  String? _serverError;
  String? _usernameError;
  String? _passwordError;

  List<TextEditingController> get _controllers => [
    _name,
    _url,
    _epg,
    _userAgent,
    _referer,
    _server,
    _username,
    _password,
  ];

  @override
  void initState() {
    super.initState();
    _url.addListener(_onUrlChanged);
    for (final (focus, controller) in _keyboardFields) {
      focus.addListener(() {
        if (focus.hasFocus) _keyboardTarget = controller;
      });
    }
    unawaited(
      guardDefaultGuide(ref.read(defaultGuideControllerProvider.notifier).load),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final (focus, _) in _keyboardFields) {
      focus.dispose();
    }
    super.dispose();
  }

  void _onUrlChanged() {
    // Le nom proposé suit l'URL saisie.
    setState(() => _urlError = null);
    ref.read(addSourceControllerProvider.notifier).clearError();
  }

  void _setMode(int index) {
    setState(() {
      _mode = AddSourceMode.values[index];
      _clearInputErrors();
    });
    ref.read(addSourceControllerProvider.notifier).clearError();
  }

  void _clearInputErrors() {
    _urlError = null;
    _fileError = null;
    _serverError = null;
    _usernameError = null;
    _passwordError = null;
  }

  /// Saisie corrigée : l'erreur affichée s'efface.
  void _onEdited() {
    if (_serverError != null ||
        _usernameError != null ||
        _passwordError != null) {
      setState(() {
        _serverError = null;
        _usernameError = null;
        _passwordError = null;
      });
    }
    ref.read(addSourceControllerProvider.notifier).clearError();
  }

  Future<void> _pickFile() async {
    final file = await ref.read(playlistFilePickerProvider)();
    if (!mounted || file == null) return;
    setState(() {
      _file = file;
      _fileError = null;
    });
    ref.read(addSourceControllerProvider.notifier).clearError();
  }

  Future<void> _pickGuideFile() async {
    final file = await ref.read(guideFilePickerProvider)();
    if (!mounted || file == null) return;
    setState(() => _guideFile = file);
  }

  void _submit(AppLocalizations l10n) {
    final controller = ref.read(addSourceControllerProvider.notifier);
    if (ref.read(addSourceControllerProvider).busy) return;
    String? urlError;
    String? fileError;
    String? serverError;
    String? usernameError;
    String? passwordError;
    switch (_mode) {
      case AddSourceMode.url:
        if (!isValidPlaylistUrl(_url.text)) urlError = l10n.errorUrlInvalid;
      case AddSourceMode.file:
        if (_file == null) fileError = l10n.errorFileMissing;
      case AddSourceMode.xtream:
        if (normalizeXtreamServer(_server.text) == null) {
          serverError = l10n.errorServerInvalid;
        }
        if (_username.text.trim().isEmpty) {
          usernameError = l10n.errorUsernameMissing;
        }
        if (_password.text.isEmpty) passwordError = l10n.errorPasswordMissing;
    }
    setState(() {
      _urlError = urlError;
      _fileError = fileError;
      _serverError = serverError;
      _usernameError = usernameError;
      _passwordError = passwordError;
    });
    if ([
      urlError,
      fileError,
      serverError,
      usernameError,
      passwordError,
    ].any((error) => error != null)) {
      return;
    }

    controller.submit(
      AddSourceRequest(
        mode: _mode,
        name: _name.text,
        url: _url.text,
        file: _file,
        epgUrl: _epg.text,
        guideFile: _guideFile,
        userAgent: _userAgent.text,
        referer: _referer.text,
        server: _server.text,
        username: _username.text,
        password: _password.text,
        untitledName: l10n.channelUntitled('{n}'),
      ),
    );
  }

  void _onStateChanged(AddSourceState? previous, AddSourceState next) =>
      handleAddSourceState(context, ref, previous, next, widget.onImported);

  /// TV : passe du jumelage à la saisie à la télécommande, ou l'inverse.
  void _setTvView(AddSourceTvView view) {
    setState(() {
      _tvView = view;
      if (_mode == AddSourceMode.file) _mode = AddSourceMode.url;
      _clearInputErrors();
    });
    ref.read(addSourceControllerProvider.notifier).clearError();
  }

  /// TV : retour de la saisie vers le jumelage, s'il a été ouvert d'abord.
  bool get _tvBackToPairing =>
      _tvView == AddSourceTvView.remote &&
      widget.initialTvView == AddSourceTvView.pairing;

  void _tvBack() {
    if (_tvBackToPairing) {
      _setTvView(AddSourceTvView.pairing);
    } else {
      widget.onClose();
    }
  }

  /// ↵ du clavier à l'écran : champ suivant, puis envoi.
  void _tvEnter(AppLocalizations l10n) {
    final next = switch (_keyboardTarget) {
      final target when identical(target, _server) => _usernameFocus,
      final target when identical(target, _username) => _passwordFocus,
      _ => null,
    };
    if (next != null) {
      next.requestFocus();
    } else {
      _submit(l10n);
    }
  }

  String? get _proposedName => switch (_mode) {
    AddSourceMode.file =>
      _file == null ? null : proposedNameForFile(_file!.name),
    AddSourceMode.url => proposedNameForUrl(_url.text),
    AddSourceMode.xtream => proposedNameForXtream(_server.text),
  };

  @override
  Widget build(BuildContext context) {
    ref.listen(addSourceControllerProvider, _onStateChanged);
    final state = ref.watch(addSourceControllerProvider);
    final l10n = AppLocalizations.of(context);
    final formFactor = FormFactor.of(context);
    final mobile = formFactor == FormFactor.mobile;
    final controller = ref.read(addSourceControllerProvider.notifier);

    if (formFactor == FormFactor.tv) {
      return PopScope(
        canPop: !state.busy && !_tvBackToPairing,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !state.busy && _tvBackToPairing) {
            _setTvView(AddSourceTvView.pairing);
          }
        },
        child: Scaffold(body: _tvLayout(context, l10n, state)),
      );
    }

    final body = state.busy || state.phase == AddSourcePhase.done
        ? ImportProgressPanel(
            state: state,
            localGuide: _guideFile != null,
            onCancel: state.cancellable ? controller.cancel : null,
            showCancel: !mobile,
          )
        : _form(context, l10n, state, mobile);

    return PopScope(
      canPop: !state.busy,
      child: Scaffold(
        body: mobile
            ? _mobileLayout(context, l10n, state, body)
            : _desktopLayout(context, l10n, body),
      ),
    );
  }

  Widget _mobileLayout(
    BuildContext context,
    AppLocalizations l10n,
    AddSourceState state,
    Widget body,
  ) {
    final controller = ref.read(addSourceControllerProvider.notifier);
    final space = context.verre.space;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VMobileHeader.navbar(
          title: l10n.addSourceMobileTitle,
          leading: VButton(
            label: l10n.actionCancel,
            variant: VButtonVariant.link,
            onPressed: state.busy
                ? (state.cancellable ? controller.cancel : null)
                : widget.onClose,
          ),
          trailing: VButton(
            label: l10n.addSourceSubmit,
            variant: VButtonVariant.link,
            onPressed: state.busy || state.phase == AddSourcePhase.done
                ? null
                : () => _submit(l10n),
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
    final state = ref.watch(addSourceControllerProvider);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VTopBar(
            brand: VIconButton(
              icon: VIcons.left,
              semanticLabel: l10n.actionBack,
              variant: VIconButtonVariant.solid,
              onPressed: state.busy ? null : widget.onClose,
            ),
            navigation: Semantics(
              header: true,
              child: Text(l10n.addSourceTitle, style: verre.text.headline),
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

  /// TV (US09) : jumelage par QR code, ou saisie à la télécommande avec le
  /// clavier à l'écran (TV-02).
  Widget _tvLayout(
    BuildContext context,
    AppLocalizations l10n,
    AddSourceState state,
  ) {
    final verre = context.verre;
    final colors = verre.colors;
    final space = verre.space;
    final back = VIconButton(
      icon: VIcons.left,
      semanticLabel: l10n.actionBack,
      variant: VIconButtonVariant.solid,
      onPressed: state.busy ? null : _tvBack,
    );
    if (_tvView == AddSourceTvView.pairing) {
      return TvPairingLayout(
        top: back,
        title: l10n.addSourceTitle,
        text: l10n.addSourceTvText,
        actions: [
          VButton(
            label: l10n.tvRemoteEntry,
            variant: VButtonVariant.plain,
            autofocus: true,
            onPressed: state.busy
                ? null
                : () => _setTvView(AddSourceTvView.remote),
          ),
        ],
      );
    }

    final controller = ref.read(addSourceControllerProvider.notifier);
    final xtream = _mode == AddSourceMode.xtream;
    final showProgress = state.busy || state.phase == AddSourcePhase.done;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: space.tv,
        vertical: VerreMetrics.tvSafeVertical,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FocusTraversalGroup(
            child: Row(
              children: [
                back,
                SizedBox(width: space.s6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.addSourceMobileTitle,
                        style: verre.text.tvCaption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      SizedBox(height: space.s2),
                      Semantics(
                        header: true,
                        child: Text(
                          xtream
                              ? l10n.addSourceTypeXtream
                              : l10n.addSourceTypeM3u,
                          style: verre.text.tvTitle.copyWith(
                            color: colors.textPrimary,
                            fontSize: VerreMetrics.tvAddSourceTitleFontSize,
                            height: VerreMetrics.tvAddSourceTitleLineHeight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                VButton(
                  label: l10n.tvUsePhone,
                  variant: VButtonVariant.glass,
                  size: VButtonSize.small,
                  onPressed: showProgress
                      ? null
                      : () => _setTvView(AddSourceTvView.pairing),
                ),
              ],
            ),
          ),
          SizedBox(height: space.s12),
          Expanded(
            child: showProgress
                ? Center(
                    child: SizedBox(
                      width: VerreMetrics.pairColumnWidth,
                      child: ImportProgressPanel(
                        state: state,
                        onCancel: state.cancellable ? controller.cancel : null,
                        showCancel: true,
                      ),
                    ),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: _tvForm(context, l10n, state),
                        ),
                      ),
                      const SizedBox(width: VerreMetrics.tvPairingScreenGap),
                      Padding(
                        padding: const EdgeInsets.only(
                          top: VerreMetrics.tvAddSourceKeyboardTop,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            VTvKeyboard(
                              size: VTvKeyboardSize.large,
                              controller:
                                  _keyboardTarget ?? (xtream ? _server : _url),
                              labels: VTvKeyboardLabels(
                                keyboard: l10n.tvKeyboardLabel,
                                backspace: l10n.tvKeyBackspace,
                                enter: l10n.tvKeyEnter,
                                shift: l10n.tvKeyShift,
                                shiftKey: l10n.tvKeyShiftShort,
                                symbols: l10n.tvKeySymbols,
                                letters: l10n.tvKeyLetters,
                                space: l10n.tvKeySpace,
                              ),
                              onChanged: (_) => _onEdited(),
                              onEnter: () => _tvEnter(l10n),
                            ),
                            SizedBox(height: space.s4),
                            Text(
                              l10n.addSourceTvKeyboardTip,
                              style: verre.text.tvCaption.copyWith(
                                color: colors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// TV-02 : type de source, URL ou compte Xtream, puis Annuler et l'envoi.
  /// Le nom est proposé automatiquement ; guide et en-têtes se règlent
  /// ensuite dans « Modifier ».
  Widget _tvForm(
    BuildContext context,
    AppLocalizations l10n,
    AddSourceState state,
  ) {
    final space = context.verre.space;
    final xtream = _mode == AddSourceMode.xtream;
    final failure = state.error;
    final sourceError = failure == null
        ? null
        : importErrorMessage(l10n, failure, mode: _mode);
    final rejected = failure?.failure == PlaylistImportFailure.rejected;
    final children = <Widget>[
      VSegmented(
        semanticLabel: l10n.addSourceType,
        labels: [l10n.addSourceTypeM3u, l10n.addSourceTypeXtream],
        selectedIndex: xtream ? 1 : 0,
        onSelected: (index) {
          _setMode(
            (index == 1 ? AddSourceMode.xtream : AddSourceMode.url).index,
          );
          _keyboardTarget = null;
        },
      ),
      if (xtream) ...[
        VField(
          label: l10n.addSourceServer,
          controller: _server,
          focusNode: _serverFocus,
          placeholder: 'http://',
          hint: l10n.addSourceServerHint,
          error: _serverError ?? (rejected ? null : sourceError),
          keyboardType: TextInputType.url,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          onChanged: (_) => _onEdited(),
        ),
        VField(
          label: l10n.addSourceUsername,
          controller: _username,
          focusNode: _usernameFocus,
          placeholder: l10n.addSourceUsername,
          error: _usernameError,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          onChanged: (_) => _onEdited(),
        ),
        VField(
          label: l10n.addSourcePassword,
          controller: _password,
          focusNode: _passwordFocus,
          placeholder: l10n.addSourcePassword,
          obscureText: true,
          error: _passwordError ?? (rejected ? sourceError : null),
          onChanged: (_) => _onEdited(),
          onSubmitted: (_) => _submit(l10n),
        ),
      ] else
        VField(
          label: l10n.addSourceUrl,
          controller: _url,
          focusNode: _urlFocus,
          placeholder: 'https://',
          error: _urlError ?? sourceError,
          keyboardType: TextInputType.url,
          autocorrect: false,
          onSubmitted: (_) => _submit(l10n),
        ),
      Row(
        children: [
          VButton(
            label: l10n.actionCancel,
            variant: VButtonVariant.plain,
            onPressed: widget.onClose,
          ),
          SizedBox(width: space.s5),
          VButton(
            label: xtream ? l10n.addSourceConnect : l10n.addSourceSubmit,
            onPressed: () => _submit(l10n),
          ),
        ],
      ),
    ];
    return FocusTraversalGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: space.s6 + space.s1),
            children[i],
          ],
        ],
      ),
    );
  }

  Widget _form(
    BuildContext context,
    AppLocalizations l10n,
    AddSourceState state,
    bool mobile,
  ) {
    final verre = context.verre;
    final colors = verre.colors;
    final gap = mobile ? verre.space.s5 : verre.space.s6;
    final failure = state.error;
    final fromFile = _mode == AddSourceMode.file;
    final xtream = _mode == AddSourceMode.xtream;
    final nameError = failure?.failure == PlaylistImportFailure.nameTaken
        ? l10n.errorNameTaken
        : null;
    final sourceError = failure == null || nameError != null
        ? null
        : importErrorMessage(l10n, failure, mode: _mode);
    // Identifiants refusés : sous le mot de passe ; le reste (réseau,
    // serveur) sous le serveur.
    final rejected = failure?.failure == PlaylistImportFailure.rejected;
    final intro = xtream
        ? (mobile ? l10n.addSourceXtreamIntroMobile : l10n.addSourceXtreamIntro)
        : l10n.addSourceIntro;

    final children = <Widget>[
      if (!mobile)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.addSourceHeading, style: verre.text.title2),
            ),
            SizedBox(height: verre.space.s2),
            Text(
              intro,
              style: verre.text.body.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      VSegmented(
        semanticLabel: l10n.addSourceType,
        labels: mobile
            ? [
                l10n.addSourceTypeM3uShort,
                l10n.addSourceTypeXtreamShort,
                l10n.addSourceTypeFileShort,
              ]
            : [
                l10n.addSourceTypeM3u,
                l10n.addSourceTypeXtream,
                l10n.addSourceTypeFile,
              ],
        selectedIndex: _mode.index,
        onSelected: _setMode,
      ),
      VField(
        label: l10n.addSourceName,
        controller: _name,
        placeholder: _proposedName,
        hint: l10n.addSourceNameHint,
        error: nameError,
        textInputAction: TextInputAction.next,
        onChanged: (_) =>
            ref.read(addSourceControllerProvider.notifier).clearError(),
      ),
      if (xtream) ...[
        VField(
          label: l10n.addSourceServer,
          controller: _server,
          placeholder: 'http://',
          error: _serverError ?? (rejected ? null : sourceError),
          keyboardType: TextInputType.url,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.url],
          onChanged: (_) {
            // Le nom proposé suit le serveur saisi.
            setState(() {});
            _onEdited();
          },
        ),
        XtreamCredentialsFields(
          username: _username,
          password: _password,
          usernameError: _usernameError,
          passwordError: _passwordError ?? (rejected ? sourceError : null),
          onChanged: _onEdited,
        ),
      ] else if (fromFile)
        _FilePicker(
          file: _file,
          error: _fileError ?? sourceError,
          onPick: _pickFile,
        )
      else
        VField(
          label: l10n.addSourceUrl,
          controller: _url,
          placeholder: 'https://',
          error: _urlError ?? sourceError,
          keyboardType: TextInputType.url,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.url],
        ),
      GuideSourceField(
        controller: _epg,
        placeholder: xtream
            ? l10n.addSourceXtreamEpgPlaceholder
            : l10n.addSourceEpgPlaceholder,
        hint: xtream ? l10n.addSourceXtreamEpgHint : l10n.addSourceEpgHint,
        fileName: _guideFile?.name,
        onPickFile: _pickGuideFile,
        onRemoveFile: () => setState(() => _guideFile = null),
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
            onSubmitted: (_) => _submit(l10n),
            raised: true,
          ),
        ],
      ),
      if (mobile)
        Text(
          intro,
          style: verre.text.footnote.copyWith(color: colors.textTertiary),
        )
      else
        Wrap(
          alignment: WrapAlignment.end,
          spacing: verre.space.s3,
          runSpacing: verre.space.s3,
          children: [
            VButton(
              label: l10n.actionCancel,
              variant: VButtonVariant.plain,
              onPressed: widget.onClose,
            ),
            VButton(
              label: xtream ? l10n.addSourceConnect : l10n.addSourceSubmit,
              onPressed: () => _submit(l10n),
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

/// Choix du fichier local, présenté comme un champ (fiche Champ).
class _FilePicker extends StatelessWidget {
  const _FilePicker({
    required this.file,
    required this.error,
    required this.onPick,
  });

  final PickedPlaylistFile? file;
  final String? error;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final l10n = AppLocalizations.of(context);
    final file = this.file;
    final error = this.error;
    return Column(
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
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: verre.space.s3,
          runSpacing: verre.space.s2,
          children: [
            VButton(
              label: file == null
                  ? l10n.addSourceChooseFile
                  : l10n.addSourceChangeFile,
              icon: VIcons.file,
              variant: VButtonVariant.plain,
              size: VButtonSize.small,
              onPressed: onPick,
            ),
            Text(
              file?.name ?? l10n.addSourceNoFile,
              style: verre.text.callout.copyWith(
                color: file == null ? colors.textTertiary : colors.textPrimary,
              ),
            ),
          ],
        ),
        if (error != null) ...[
          SizedBox(height: verre.space.s2),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: verre.text.footnote.copyWith(color: colors.danger),
            ),
          ),
        ],
      ],
    );
  }
}

/// « Guide des programmes (facultatif) » (ajout et modification) : URL du
/// guide, ou fichier XMLTV choisi sur l'appareil (US04).
///
/// Sans fichier : le champ d'URL, puis « Choisir un fichier… ». Avec un
/// fichier : son nom, « Changer de fichier » et « Retirer », et le rappel
/// que ce guide ne se met pas à jour tout seul.
class GuideSourceField extends StatelessWidget {
  const GuideSourceField({
    super.key,
    required this.controller,
    required this.fileName,
    required this.onPickFile,
    required this.onRemoveFile,
    this.placeholder,
    this.hint,
  });

  final TextEditingController controller;

  /// Fichier choisi ; `null` : guide par URL.
  final String? fileName;
  final VoidCallback onPickFile;
  final VoidCallback onRemoveFile;
  final String? placeholder;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final l10n = AppLocalizations.of(context);
    final fileName = this.fileName;
    if (fileName == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VField(
            label: l10n.addSourceEpg,
            controller: controller,
            placeholder: placeholder,
            hint: hint,
            keyboardType: TextInputType.url,
            autocorrect: false,
          ),
          SizedBox(height: verre.space.s2),
          VButton(
            label: l10n.addSourceGuideChooseFile,
            icon: VIcons.file,
            variant: VButtonVariant.plain,
            size: VButtonSize.small,
            onPressed: onPickFile,
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.addSourceEpg,
          style: verre.text.footnote.copyWith(
            fontWeight: VerreMetrics.fieldLabelWeight,
            color: colors.textSecondary,
          ),
        ),
        SizedBox(height: verre.space.s2),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: verre.space.s3,
          runSpacing: verre.space.s2,
          children: [
            VButton(
              label: l10n.addSourceChangeFile,
              icon: VIcons.file,
              variant: VButtonVariant.plain,
              size: VButtonSize.small,
              onPressed: onPickFile,
            ),
            Text(
              fileName,
              style: verre.text.callout.copyWith(color: colors.textPrimary),
            ),
            VButton(
              label: l10n.addSourceGuideRemoveFile,
              variant: VButtonVariant.link,
              size: VButtonSize.small,
              onPressed: onRemoveFile,
            ),
          ],
        ),
        SizedBox(height: verre.space.s2),
        Text(
          l10n.addSourceGuideFileHint,
          style: verre.text.footnote.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

/// « Options avancées : User-Agent et Referer », dépliable (ajout US01 et
/// modification US11).
class SourceAdvancedSection extends StatelessWidget {
  const SourceAdvancedSection({
    super.key,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(verre.radius.lg);
    // En-tête replié : toute la carte ; déplié : son haut seulement.
    final headerRadius = expanded
        ? BorderRadius.vertical(top: Radius.circular(verre.radius.lg))
        : radius;
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.surface1, borderRadius: radius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dans la carte : pas d'agrandissement, qui la déborderait ;
          // survol en `surface-2`, focus clavier en liseré `accent`.
          VFocusable(
            onPressed: onToggle,
            borderRadius: headerRadius,
            selected: expanded,
            focusScale: 1,
            showShadow: false,
            builder: (context, state) => AnimatedContainer(
              duration: verre.effects.durationFocus,
              decoration: BoxDecoration(
                color: state.highlighted ? colors.surface2 : null,
                borderRadius: headerRadius,
              ),
              foregroundDecoration: BoxDecoration(
                border: vInsetFocusBorder(verre, state),
                borderRadius: headerRadius,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: verre.space.s4,
                vertical: verre.space.s3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.addSourceAdvanced,
                          style: verre.text.callout.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          l10n.addSourceAdvancedDetail,
                          style: verre.text.footnote.copyWith(
                            color: colors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  VIcon(
                    expanded ? VIcons.up : VIcons.down,
                    size: VIcon.sm,
                    color: colors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: EdgeInsets.fromLTRB(
                verre.space.s4,
                verre.space.s3,
                verre.space.s4,
                verre.space.s4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) SizedBox(height: verre.space.s4),
                    children[i],
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Progression de l'import, à la place du formulaire.
class ImportProgressPanel extends StatelessWidget {
  const ImportProgressPanel({
    super.key,
    required this.state,
    required this.onCancel,
    required this.showCancel,
    this.localGuide = false,
  });

  final AddSourceState state;

  /// Guide lu depuis un fichier de l'appareil : « Lecture du guide… ».
  final bool localGuide;
  final VoidCallback? onCancel;

  /// Sur mobile, « Annuler » est dans la barre du haut.
  final bool showCancel;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final guideTitle = localGuide ? l10n.importGuideFile : l10n.importGuide;
    final title = switch (state.phase) {
      AddSourcePhase.connecting => l10n.importConnecting,
      AddSourcePhase.downloading => l10n.importDownloading,
      AddSourcePhase.catalog => l10n.importDownloadingChannels,
      AddSourcePhase.reading => l10n.importReading,
      AddSourcePhase.analysing => l10n.importAnalysing,
      AddSourcePhase.inserting => l10n.importSaving,
      AddSourcePhase.guide => guideTitle,
      AddSourcePhase.done =>
        state.report?.guide == null ? l10n.importSaving : guideTitle,
      AddSourcePhase.idle => '',
    };
    final detail = switch (state.phase) {
      AddSourcePhase.downloading when state.totalBytes == null =>
        state.receivedBytes == 0
            ? null
            : l10n.importDownloaded(
                NumberFormat('0.0', locale).format(state.receivedBytes / 1e6),
              ),
      AddSourcePhase.inserting => l10n.importInserting(
        state.inserted,
        state.total,
      ),
      AddSourcePhase.done when state.report?.guide == null =>
        l10n.importInserting(state.inserted, state.total),
      _ => null,
    };
    final percent = NumberFormat.percentPattern(locale).format(state.progress);

    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: verre.text.headline),
          SizedBox(height: verre.space.s4),
          VProgress(
            value: state.progress,
            size: VProgressSize.large,
            tone: VProgressTone.accent,
            semanticLabel: l10n.importProgressLabel,
          ),
          SizedBox(height: verre.space.s2),
          Row(
            children: [
              Expanded(
                child: Text(
                  detail ?? '',
                  style: verre.text.footnote.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              ExcludeSemantics(
                child: Text(
                  percent,
                  style: verre.text.footnote.tabular.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (showCancel) ...[
            SizedBox(height: verre.space.s6),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: VButton(
                label: l10n.actionCancel,
                variant: VButtonVariant.plain,
                onPressed: onCancel,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Résumé du toast de fin d'import (maquette PC-03) : « Maison : 1 284
/// chaînes importées · 212 films · 40 séries · 3 entrées
/// ignorées »,
/// et pour Xtream le guide (« guide : 12 400 programmes » ou « guide
/// indisponible »).
String importSummary(AppLocalizations l10n, String name, ImportReport report) {
  final guide = report.guide;
  return [
    l10n.importDoneChannels(name, report.channelCount),
    if (report.movieCount > 0) l10n.importDoneMovies(report.movieCount),
    if (report.seriesCount > 0) l10n.importDoneSeries(report.seriesCount),
    if (report.skippedCount > 0) l10n.importDoneSkipped(report.skippedCount),
    if (guide != null)
      switch (guide.programmeCount) {
        final count? => l10n.importDoneGuide(count),
        null => l10n.importDoneGuideFailed,
      },
  ].join(' · ');
}

/// Message d'erreur affiché sous l'URL, le fichier, le serveur ou le mot de
/// passe : ce qui s'est passé, puis quoi faire. Jamais le texte d'une
/// exception (ADR 0002) ; pour des identifiants Xtream refusés, le message
/// du serveur, déjà masqué, s'il en donne un (décision US05).
String importErrorMessage(
  AppLocalizations l10n,
  PlaylistImportException error, {
  AddSourceMode mode = AddSourceMode.url,
}) {
  final code = error.statusCode ?? 0;
  final fromFile = mode == AddSourceMode.file;
  return switch (error.failure) {
    PlaylistImportFailure.unreachable ||
    PlaylistImportFailure.cancelled => l10n.errorUnreachable,
    PlaylistImportFailure.accessDenied => l10n.errorAccessDenied(code),
    PlaylistImportFailure.notFound => l10n.errorNotFound(code),
    PlaylistImportFailure.serverError => l10n.errorServer(code),
    PlaylistImportFailure.badCertificate => l10n.errorBadCertificate,
    PlaylistImportFailure.unreadableFile => l10n.errorUnreadableFile,
    PlaylistImportFailure.notM3u =>
      fromFile ? l10n.errorNotM3uFile : l10n.errorNotM3uUrl,
    PlaylistImportFailure.empty =>
      mode == AddSourceMode.xtream ? l10n.errorXtreamEmpty : l10n.errorEmpty,
    PlaylistImportFailure.nameTaken => l10n.errorNameTaken,
    PlaylistImportFailure.rejected =>
      error.serverMessage ?? l10n.errorXtreamRejected,
    PlaylistImportFailure.notXtream => l10n.errorNotXtream,
    PlaylistImportFailure.credentialsMissing => l10n.errorCredentialsMissing,
    PlaylistImportFailure.vault => l10n.errorVault,
    PlaylistImportFailure.storage ||
    PlaylistImportFailure.sourceMissing => l10n.errorStorage,
  };
}

/// Largeur minimale d'un champ d'identifiant côte à côte (PC-02 :
/// `minmax(240px, 1fr)`).
const double _credentialFieldMinWidth = 240;

/// Identifiant et mot de passe Xtream, côte à côte s'il y a la place, l'un
/// sous l'autre sinon (ajout PC-02 et MO-02, modification US05).
class XtreamCredentialsFields extends StatelessWidget {
  const XtreamCredentialsFields({
    super.key,
    required this.username,
    required this.password,
    this.usernameError,
    this.passwordError,
    this.passwordPlaceholder,
    this.passwordHint,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController username;
  final TextEditingController password;
  final String? usernameError;
  final String? passwordError;
  final String? passwordPlaceholder;
  final String? passwordHint;
  final VoidCallback? onChanged;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gap = context.verre.space.s4;
    final user = VField(
      label: l10n.addSourceUsername,
      controller: username,
      error: usernameError,
      autocorrect: false,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.username],
      onChanged: (_) => onChanged?.call(),
    );
    final secret = VField(
      label: l10n.addSourcePassword,
      controller: password,
      error: passwordError,
      placeholder: passwordPlaceholder,
      hint: passwordHint,
      obscureText: true,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.password],
      onChanged: (_) => onChanged?.call(),
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 2 * _credentialFieldMinWidth + gap &&
            MediaQuery.textScalerOf(context).scale(1) < 1.5;
        if (!sideBySide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              user,
              SizedBox(height: gap),
              secret,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: user),
            SizedBox(width: gap),
            Expanded(child: secret),
          ],
        );
      },
    );
  }
}
