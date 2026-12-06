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
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/playlist_importer.dart';
import '../domain/playlist_loader.dart';
import '../domain/source_naming.dart';
import 'add_source_controller.dart';
import 'sources_providers.dart';

/// Largeur maximale du formulaire sur PC (maquette PC-02).
const double _formMaxWidth = 640;

/// Ajouter une source M3U : URL ou fichier local (US01 ; maquettes PC-02 et
/// MO-02). Xtream arrive avec US05.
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
  });

  /// Import terminé : ouvrir l'Accueil (premier import, US13) ou la liste
  /// des chaînes.
  final VoidCallback onImported;

  /// Onglet ouvert d'abord : URL, ou fichier (« Fichier local » de l'écran
  /// Bienvenue, US13).
  final AddSourceMode initialMode;

  /// Annuler ou revenir en arrière.
  final VoidCallback onClose;

  @override
  ConsumerState<AddSourceScreen> createState() => _AddSourceScreenState();
}

class _AddSourceScreenState extends ConsumerState<AddSourceScreen> {
  final _name = TextEditingController();
  final _url = TextEditingController();
  final _epg = TextEditingController();
  final _userAgent = TextEditingController();
  final _referer = TextEditingController();

  late AddSourceMode _mode = widget.initialMode;
  PickedPlaylistFile? _file;
  bool _advanced = false;

  /// Erreurs de saisie relevées avant l'import.
  String? _urlError;
  String? _fileError;

  @override
  void initState() {
    super.initState();
    _url.addListener(_onUrlChanged);
  }

  @override
  void dispose() {
    for (final controller in [_name, _url, _epg, _userAgent, _referer]) {
      controller.dispose();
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
      _urlError = null;
      _fileError = null;
    });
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

  void _submit(AppLocalizations l10n) {
    final controller = ref.read(addSourceControllerProvider.notifier);
    if (ref.read(addSourceControllerProvider).busy) return;
    String? urlError;
    String? fileError;
    if (_mode == AddSourceMode.url && !isValidPlaylistUrl(_url.text)) {
      urlError = l10n.errorUrlInvalid;
    }
    if (_mode == AddSourceMode.file && _file == null) {
      fileError = l10n.errorFileMissing;
    }
    setState(() {
      _urlError = urlError;
      _fileError = fileError;
    });
    if (urlError != null || fileError != null) return;

    controller.submit(
      AddSourceRequest(
        mode: _mode,
        name: _name.text,
        url: _url.text,
        file: _file,
        epgUrl: _epg.text,
        userAgent: _userAgent.text,
        referer: _referer.text,
        untitledName: l10n.channelUntitled('{n}'),
      ),
    );
  }

  void _onStateChanged(AddSourceState? previous, AddSourceState next) {
    final report = next.report;
    if (next.phase != AddSourcePhase.done || report == null) return;
    if (previous?.phase == AddSourcePhase.done) return;
    final l10n = AppLocalizations.of(context);
    showVToast(context, message: importSummary(l10n, next.sourceName!, report));
    widget.onImported();
  }

  String? get _proposedName => _mode == AddSourceMode.file
      ? (_file == null ? null : proposedNameForFile(_file!.name))
      : proposedNameForUrl(_url.text);

  @override
  Widget build(BuildContext context) {
    ref.listen(addSourceControllerProvider, _onStateChanged);
    final state = ref.watch(addSourceControllerProvider);
    final l10n = AppLocalizations.of(context);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final controller = ref.read(addSourceControllerProvider.notifier);

    final body = state.busy || state.phase == AddSourcePhase.done
        ? _ImportProgressPanel(
            state: state,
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
            onPressed: state.busy ? null : () => _submit(l10n),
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
    final nameError = failure?.failure == PlaylistImportFailure.nameTaken
        ? l10n.errorNameTaken
        : null;
    final sourceError = failure == null || nameError != null
        ? null
        : importErrorMessage(l10n, failure, fromFile: fromFile);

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
              l10n.addSourceIntro,
              style: verre.text.body.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      VSegmented(
        semanticLabel: l10n.addSourceType,
        labels: [l10n.addSourceTypeM3u, l10n.addSourceTypeFile],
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
      if (fromFile)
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
      VField(
        label: l10n.addSourceEpg,
        controller: _epg,
        placeholder: l10n.addSourceEpgPlaceholder,
        hint: l10n.addSourceEpgHint,
        keyboardType: TextInputType.url,
        autocorrect: false,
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
          l10n.addSourceIntro,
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
              label: l10n.addSourceSubmit,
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
class _ImportProgressPanel extends StatelessWidget {
  const _ImportProgressPanel({
    required this.state,
    required this.onCancel,
    required this.showCancel,
  });

  final AddSourceState state;
  final VoidCallback? onCancel;

  /// Sur mobile, « Annuler » est dans la barre du haut.
  final bool showCancel;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final title = switch (state.phase) {
      AddSourcePhase.downloading => l10n.importDownloading,
      AddSourcePhase.reading => l10n.importReading,
      AddSourcePhase.analysing => l10n.importAnalysing,
      AddSourcePhase.inserting || AddSourcePhase.done => l10n.importSaving,
      AddSourcePhase.idle => '',
    };
    final detail = switch (state.phase) {
      AddSourcePhase.downloading when state.totalBytes == null =>
        state.receivedBytes == 0
            ? null
            : l10n.importDownloaded(
                NumberFormat('0.0', locale).format(state.receivedBytes / 1e6),
              ),
      AddSourcePhase.inserting ||
      AddSourcePhase.done => l10n.importInserting(state.inserted, state.total),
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
/// chaînes importées · 212 films et séries masqués · 3 entrées ignorées ».
String importSummary(AppLocalizations l10n, String name, ImportReport report) =>
    [
      l10n.importDoneChannels(name, report.channelCount),
      if (report.hiddenVodCount > 0)
        l10n.importDoneHidden(report.hiddenVodCount),
      if (report.skippedCount > 0) l10n.importDoneSkipped(report.skippedCount),
    ].join(' · ');

/// Message d'erreur affiché sous l'URL ou le fichier : ce qui s'est passé,
/// puis quoi faire. Jamais le texte d'une exception (ADR 0002).
String importErrorMessage(
  AppLocalizations l10n,
  PlaylistImportException error, {
  required bool fromFile,
}) {
  final code = error.statusCode ?? 0;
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
    PlaylistImportFailure.empty => l10n.errorEmpty,
    PlaylistImportFailure.onlyVod => l10n.errorOnlyVod,
    PlaylistImportFailure.nameTaken => l10n.errorNameTaken,
    PlaylistImportFailure.storage ||
    PlaylistImportFailure.sourceMissing => l10n.errorStorage,
  };
}
