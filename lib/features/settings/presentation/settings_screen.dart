import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/layout/v_tv_focus_keeper.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_chips.dart';
import '../../../core/design/widgets/v_dialog.dart';
import '../../../core/design/widgets/v_field.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/design/widgets/v_progress.dart';
import '../../../core/design/widgets/v_settings_group.dart';
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../../../core/utils/app_version.dart';
import '../../epg/presentation/default_guide_controller.dart';
import '../../epg/presentation/default_guide_settings.dart';
import '../../epg/presentation/epg_providers.dart';
import '../../sources/domain/m3u_classifier.dart';
import '../../sources/presentation/sources_providers.dart';
import '../domain/app_settings.dart';
import '../domain/update_checker.dart';
import 'settings_providers.dart';
import 'update_check.dart';

/// Langues audio proposées (code ISO 639-1 et nom dans la langue), après
/// « Langue de l'app ».
const List<(String, String)> audioLanguages = [
  ('fr', 'Français'),
  ('en', 'English'),
  ('de', 'Deutsch'),
  ('es', 'Español'),
  ('it', 'Italiano'),
  ('pt', 'Português'),
  ('nl', 'Nederlands'),
  ('ar', 'العربية'),
  ('tr', 'Türkçe'),
  ('pl', 'Polski'),
];

/// Taille lisible : « 312 Mo », « 4,2 Mo », « 85 Ko ».
String formatBytes(int bytes, AppLocalizations l10n) {
  const kb = 1024;
  const mb = 1024 * 1024;
  if (bytes < mb) {
    final value = NumberFormat.decimalPattern(l10n.localeName)
        .format((bytes / kb).round());
    return l10n.settingsSizeKb(value);
  }
  final megabytes = bytes / mb;
  final format = megabytes < 10
      ? NumberFormat('0.#', l10n.localeName)
      : NumberFormat.decimalPattern(l10n.localeName);
  return l10n.settingsSizeMb(
    format.format(megabytes < 10 ? megabytes : megabytes.round()),
  );
}

/// Écran Réglages (US15 ; maquettes PC-14 et MO-14).
///
/// Chaque réglage s'applique aussitôt et persiste : en-têtes par défaut,
/// mémoire tampon (à la lecture suivante), langue audio, thème (masqué sur
/// TV, où seul le sombre existe), langue. « Vider le cache » efface les
/// images en cache sans toucher aux sources, favoris et historique.
/// « Rapports de plantage » garde les 5 derniers rapports sur l'appareil.
/// « Rechercher une mise à jour » interroge GitHub Releases (US17).
///
/// - PC : deux colonnes de groupes (une sous 2 × 420 px), thème en contrôle
///   segmenté, User-Agent et Referer sur deux lignes.
/// - Mobile : une colonne, choix du thème dans une feuille, en-têtes sur une
///   ligne.
/// - TV (TV-14, T10) : deux volets, sans le thème. À gauche les
///   catégories (Sources ouvre l'écran Sources) ; à droite le détail de la
///   catégorie focalisée. → entre dans le détail, ← revient à sa
///   catégorie.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onOpenSources,
    required this.onOpenCrashReports,
    required this.onClose,
    this.topBar,
  });

  final VoidCallback onOpenSources;
  final VoidCallback onOpenCrashReports;

  /// Retour (mobile).
  final VoidCallback onClose;

  /// Barre du haut PC (navigation principale).
  final Widget? topBar;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _clearing = false;
  bool _checkingUpdate = false;

  /// TV : catégorie montrée à droite (celle qui a eu le focus en dernier).
  _TvSection _tvSection = _TvSection.playback;
  final Map<_TvSection, FocusNode> _tvNav = {
    for (final section in _TvSection.values)
      section: FocusNode(debugLabel: 'réglages ${section.name}'),
  };

  /// TV : volet de détail ; → et OK y entrent par sa première ligne.
  final FocusNode _tvDetail = FocusNode(debugLabel: 'réglages détail');

  @override
  void dispose() {
    for (final node in _tvNav.values) {
      node.dispose();
    }
    _tvDetail.dispose();
    super.dispose();
  }

  SettingsController get _controller =>
      ref.read(settingsControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _loadDefaultGuide();
  }

  Future<void> _loadDefaultGuide() async {
    try {
      await ref.read(defaultGuideControllerProvider.notifier).load();
    } on Object catch (error) {
      AppLog.warning('Guide par défaut : état illisible', error: error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final formFactor = FormFactor.of(context);
    final mobile = formFactor == FormFactor.mobile;
    final tv = formFactor == FormFactor.tv;
    final settings = ref.watch(settingsControllerProvider);

    // Sans source (Réglages ouverts depuis l'écran Bienvenue), rien à gérer.
    final hasSources = ref.watch(hasSourcesProvider).value ?? false;
    if (tv) return _buildTv(l10n, settings, hasSources: hasSources);
    final content = hasSources ? _content(l10n, mobile: mobile) : null;
    final playback = _playback(l10n, settings, mobile: mobile);
    final display = _display(l10n, settings, mobile: mobile, tv: tv);
    final privacy = _crashReportRows(l10n, settings);
    final title = Semantics(
      header: true,
      child: Text(l10n.settingsTitle, style: verre.text.title1),
    );

    if (mobile) {
      final bottom = MediaQuery.paddingOf(context).bottom;
      final groups = [
        ?content,
        playback,
        display,
        VSettingsGroup(
          title: l10n.settingsGroupStoragePrivacy,
          children: [
            _clearCacheRow(l10n, withSize: true),
            _cacheLimitRow(l10n, settings),
            ...privacy,
          ],
        ),
        VSettingsGroup(
          title: l10n.settingsGroupAbout,
          footer: l10n.settingsNoContentWithVersion(appVersion),
          children: [_checkUpdateRow(l10n), _licensesRow(l10n)],
        ),
      ];
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VMobileHeader.navbar(
              leading: VIconButton(
                icon: VIcons.left,
                semanticLabel: l10n.actionBack,
                variant: VIconButtonVariant.solid,
                size: VIconButtonSize.small,
                onPressed: widget.onClose,
              ),
            ),
            Expanded(
              child: FocusTraversalGroup(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    verre.space.s5,
                    verre.space.s2,
                    verre.space.s5,
                    verre.space.s8 + bottom,
                  ),
                  children: [
                    title,
                    for (final group in groups) ...[
                      const SizedBox(
                        height: VerreMetrics.settingsSectionGapMobile,
                      ),
                      group,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final first = [?content, playback];
    final second = [
      display,
      VSettingsGroup(
        title: l10n.settingsGroupStorage,
        children: [
          _cacheSizeRow(l10n, settings),
          _cacheLimitRow(l10n, settings),
          _clearCacheRow(l10n, withSize: false),
        ],
      ),
      VSettingsGroup(title: l10n.settingsGroupPrivacy, children: privacy),
      VSettingsGroup(
        title: l10n.settingsGroupAbout,
        footer: l10n.settingsNoContent,
        children: [
          VSettingsRow.value(label: l10n.settingsVersion, value: appVersion),
          _checkUpdateRow(l10n),
          _licensesRow(l10n),
        ],
      ),
    ];
    final margin = tv ? verre.space.tv : verre.space.s6;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?widget.topBar,
          Expanded(
            child: FocusTraversalGroup(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  margin,
                  verre.space.s12,
                  margin,
                  verre.space.s16,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: VerreMetrics.settingsMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        title,
                        const SizedBox(height: VerreMetrics.settingsSectionGap),
                        LayoutBuilder(
                          builder: (context, constraints) =>
                              _columns(constraints.maxWidth, first, second),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// TV (TV-14) : catégories à gauche, détail de la catégorie focalisée à
  /// droite.
  Widget _buildTv(
    AppLocalizations l10n,
    AppSettings settings, {
    required bool hasSources,
  }) {
    final verre = context.verre;
    final sections = [
      if (hasSources) ...[_TvSection.sources, _TvSection.content],
      _TvSection.playback,
      _TvSection.language,
      _TvSection.storage,
      _TvSection.privacy,
      _TvSection.about,
    ];
    final shown = sections.contains(_tvSection)
        ? _tvSection
        : _TvSection.playback;
    final active = ref.watch(activeSourceCountProvider).value;
    final cacheSize = ref.watch(imageCacheSizeProvider).value;

    Widget navRow(_TvSection section) {
      final (label, icon, value) = switch (section) {
        _TvSection.sources => (
          l10n.sourcesTitle,
          VIcons.source,
          active?.toString(),
        ),
        _TvSection.content => (l10n.settingsGroupContent, VIcons.guide, null),
        _TvSection.playback => (l10n.settingsGroupPlayback, VIcons.play, null),
        _TvSection.language => (
          l10n.settingsLanguage,
          VIcons.globe,
          _languageLabel(l10n, settings.language),
        ),
        _TvSection.storage => (
          l10n.settingsGroupStorage,
          VIcons.storage,
          cacheSize == null ? null : formatBytes(cacheSize, l10n),
        ),
        _TvSection.privacy => (l10n.settingsGroupPrivacy, VIcons.alert, null),
        _TvSection.about => (l10n.settingsGroupAbout, VIcons.info, appVersion),
      };
      return Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: (focused) {
          // Sources ouvre un écran : le détail reste sur la catégorie
          // précédente.
          if (focused && section != _TvSection.sources) {
            setState(() => _tvSection = section);
          }
        },
        child: VSettingsRow.link(
          label: label,
          icon: icon,
          value: value,
          current: section == shown,
          autofocus: section == shown,
          onPressed: section == _TvSection.sources
              ? widget.onOpenSources
              : () => _enterTvDetail(),
        ),
      );
    }

    final detail = switch (shown) {
      _TvSection.sources ||
      _TvSection.content => _content(l10n, mobile: false, withSources: false),
      _TvSection.playback => _playback(l10n, settings, mobile: false),
      _TvSection.language => _display(l10n, settings, mobile: false, tv: true),
      _TvSection.storage => VSettingsGroup(
        title: l10n.settingsGroupStorage,
        children: [
          _cacheSizeRow(l10n, settings),
          _cacheLimitRow(l10n, settings),
          _clearCacheRow(l10n, withSize: false),
        ],
      ),
      _TvSection.privacy => VSettingsGroup(
        title: l10n.settingsGroupPrivacy,
        children: _crashReportRows(l10n, settings),
      ),
      _TvSection.about => VSettingsGroup(
        title: l10n.settingsGroupAbout,
        children: [
          VSettingsRow.value(label: l10n.settingsVersion, value: appVersion),
          _checkUpdateRow(l10n),
          _licensesRow(l10n),
        ],
      ),
    };

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: verre.space.tv,
          vertical: VerreMetrics.tvSafeVertical,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.settingsTitle,
                style: verre.text.tvTitle.copyWith(
                  fontSize: VerreMetrics.tvScreenTitleFontSize,
                  height: VerreMetrics.tvScreenTitleLineHeight,
                ),
              ),
            ),
            const SizedBox(height: VerreMetrics.tvScreenTitleGap),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: VerreMetrics.tvSettingsNavWidth,
                    child: FocusTraversalGroup(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (index, section)
                                in sections.indexed) ...[
                              if (index > 0)
                                const SizedBox(
                                  height: VerreMetrics.tvSettingsNavGap,
                                ),
                              Focus(
                                // Les catégories arrivent avec les sources :
                                // chaque ligne garde son élément et son focus.
                                key: ValueKey(section),
                                focusNode: _tvNav[section],
                                canRequestFocus: false,
                                skipTraversal: true,
                                includeSemantics: false,
                                // → entre dans le détail par le haut.
                                onKeyEvent: (node, event) {
                                  if (event is! KeyDownEvent ||
                                      event.logicalKey !=
                                          LogicalKeyboardKey.arrowRight ||
                                      section == _TvSection.sources) {
                                    return KeyEventResult.ignored;
                                  }
                                  _enterTvDetail();
                                  return KeyEventResult.handled;
                                },
                                child: navRow(section),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: VerreMetrics.tvPaneGap),
                  Expanded(
                    // ← dans le détail ramène à sa catégorie, pas à la
                    // ligne voisine.
                    child: Focus(
                      focusNode: _tvDetail,
                      canRequestFocus: false,
                      skipTraversal: true,
                      includeSemantics: false,
                      onKeyEvent: (node, event) {
                        if (event is KeyDownEvent &&
                            event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                          _focusTvNav(shown);
                          return KeyEventResult.handled;
                        }
                        // ↑/↓ ne quittent pas le détail.
                        return keepVerticalFocusIn(_tvDetail, event);
                      },
                      child: FocusTraversalGroup(
                        child: SingleChildScrollView(
                          key: ValueKey(shown),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              detail,
                              const SizedBox(
                                height: VerreMetrics.tvSettingsDetailGap,
                              ),
                              Text(
                                l10n.settingsNoContent,
                                style: verre.text.tvCaption.copyWith(
                                  color: verre.colors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// OK ou → sur une catégorie : le focus passe à la première ligne du
  /// détail.
  void _enterTvDetail() {
    for (final node in _tvDetail.traversalDescendants) {
      if (node.canRequestFocus) {
        node.requestFocus();
        return;
      }
    }
  }

  /// Rend le focus à la ligne de [section] dans les catégories.
  void _focusTvNav(_TvSection section) {
    for (final node in _tvNav[section]!.traversalDescendants) {
      if (node.canRequestFocus) {
        node.requestFocus();
        return;
      }
    }
  }

  /// Deux colonnes de groupes si la place le permet (`minmax(420px, 1fr)`),
  /// sinon une seule.
  Widget _columns(double width, List<Widget> first, List<Widget> second) {
    final gap = context.verre.space.s8;
    Widget column(List<Widget> groups) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, group) in groups.indexed) ...[
          if (index > 0)
            const SizedBox(height: VerreMetrics.settingsSectionGap),
          group,
        ],
      ],
    );
    if (width < 2 * VerreMetrics.settingsColumnMinWidth + gap) {
      return column([...first, ...second]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: column(first)),
        SizedBox(width: gap),
        Expanded(child: column(second)),
      ],
    );
  }

  // ---- Groupes

  Widget _content(
    AppLocalizations l10n, {
    required bool mobile,
    bool withSources = true,
  }) {
    final active = ref.watch(activeSourceCountProvider).value;
    final guide = ref.watch(defaultGuideControllerProvider);
    return VSettingsGroup(
      title: l10n.settingsGroupContent,
      children: [
        if (withSources)
          VSettingsRow.link(
            label: l10n.sourcesTitle,
            subtitle: mobile ? null : l10n.settingsSourcesSubtitle,
            icon: VIcons.source,
            value: active == null ? null : l10n.settingsSourcesActive(active),
            onPressed: widget.onOpenSources,
          ),
        // Guide par défaut (US04, ADR 0026 ; ligne Guide de PC-14, MO-14).
        VSettingsRow.link(
          label: l10n.settingsGuide,
          subtitle: mobile || !guide.status.enabled
              ? null
              : defaultGuideStatusLabel(
                  l10n,
                  guide,
                  ref.watch(clockProvider)(),
                ),
          icon: VIcons.guide,
          value: guide.status.enabled
              ? l10n.settingsGuideOn
              : l10n.settingsGuideOff,
          onPressed: () => showDefaultGuideSettings(context),
        ),
        // Groupes classés hors du direct (RG7, US06 ; PC-14).
        VSettingsRow.link(
          label: l10n.settingsVodPrefixes,
          subtitle: mobile ? null : l10n.settingsVodPrefixesSubtitle,
          icon: VIcons.film,
          value: ref
              .watch(settingsControllerProvider)
              .vodGroupPrefixes
              .join(', '),
          onPressed: () => _editVodPrefixes(l10n),
        ),
      ],
    );
  }

  Widget _playback(
    AppLocalizations l10n,
    AppSettings settings, {
    required bool mobile,
  }) => VSettingsGroup(
    title: l10n.settingsGroupPlayback,
    children: [
      VSettingsRow.link(
        label: l10n.settingsBuffer,
        value: l10n.settingsBufferValue(settings.bufferSeconds),
        onPressed: () => _chooseBuffer(l10n, settings),
      ),
      if (mobile)
        VSettingsRow.link(
          label: l10n.settingsHeaders,
          onPressed: () => _editHeaders(l10n, settings),
        )
      else ...[
        VSettingsRow.link(
          label: l10n.settingsUserAgent,
          subtitle: l10n.settingsUserAgentSubtitle,
          value: settings.effectiveUserAgent,
          onPressed: () => _editHeaders(l10n, settings),
        ),
        VSettingsRow.link(
          label: l10n.settingsReferer,
          value: settings.referer ?? l10n.settingsRefererNone,
          onPressed: () => _editHeaders(l10n, settings, focusReferer: true),
        ),
      ],
      VSettingsRow.toggle(
        label: l10n.settingsAutoNextEpisode,
        toggled: settings.autoNextEpisode,
        onChanged: _controller.setAutoNextEpisode,
      ),
      VSettingsRow.link(
        label: l10n.settingsAudioLanguage,
        value: _audioLanguageLabel(l10n, settings.audioLanguage),
        onPressed: () => _chooseAudioLanguage(l10n, settings),
      ),
    ],
  );

  /// Affichage : thème (sauf sur TV) et langue.
  Widget _display(
    AppLocalizations l10n,
    AppSettings settings, {
    required bool mobile,
    required bool tv,
  }) {
    const themes = ThemePreference.values;
    final themeRow = mobile
        ? VSettingsRow.link(
            label: l10n.settingsTheme,
            value: _themeLabel(l10n, settings.theme),
            onPressed: () => _chooseTheme(l10n, settings),
          )
        : VSettingsRow.custom(
            label: l10n.settingsTheme,
            trailing: VSegmented(
              labels: [for (final theme in themes) _themeLabel(l10n, theme)],
              selectedIndex: themes.indexOf(settings.theme),
              onSelected: (index) => _controller.setTheme(themes[index]),
              semanticLabel: l10n.settingsTheme,
              expand: false,
              inGroup: true,
            ),
          );
    return VSettingsGroup(
      title: l10n.settingsGroupDisplay,
      children: [
        if (!tv) themeRow,
        VSettingsRow.link(
          label: l10n.settingsLanguage,
          icon: mobile ? null : VIcons.globe,
          value: _languageLabel(l10n, settings.language),
          onPressed: () => _chooseLanguage(l10n, settings),
        ),
      ],
    );
  }

  /// « 312 Mo sur 500 Mo » et jauge (PC-14).
  Widget _cacheSizeRow(AppLocalizations l10n, AppSettings settings) {
    final size = ref.watch(imageCacheSizeProvider).value;
    final limit = settings.imageCacheLimitBytes;
    return VSettingsRow.custom(
      label: l10n.settingsImageCache,
      value: size == null
          ? '…'
          : l10n.settingsImageCacheUsage(
              formatBytes(size, l10n),
              _limitLabel(l10n, settings.imageCacheLimitMb),
            ),
      below: size == null
          ? null
          : VProgress(
              value: (size / limit).clamp(0, 1).toDouble(),
              size: VProgressSize.medium,
              semanticLabel: l10n.settingsImageCache,
            ),
    );
  }

  /// Plafond du cache d'images (RG11).
  Widget _cacheLimitRow(AppLocalizations l10n, AppSettings settings) =>
      VSettingsRow.link(
        label: l10n.settingsImageCacheLimit,
        value: _limitLabel(l10n, settings.imageCacheLimitMb),
        onPressed: () => _chooseCacheLimit(l10n, settings),
      );

  /// « 500 Mo », « 1 Go ».
  static String _limitLabel(AppLocalizations l10n, int megabytes) =>
      megabytes >= 1000
      ? l10n.settingsSizeGb(megabytes ~/ 1000)
      : l10n.settingsSizeMb('$megabytes');

  Widget _clearCacheRow(AppLocalizations l10n, {required bool withSize}) {
    final size = withSize ? ref.watch(imageCacheSizeProvider).value : null;
    return VSettingsRow.action(
      label: l10n.settingsClearCache,
      value: size == null ? null : formatBytes(size, l10n),
      danger: true,
      onPressed: _clearing ? null : () => _clearCache(l10n),
    );
  }

  /// Interrupteur, puis l'accès aux rapports enregistrés s'il est actif.
  List<Widget> _crashReportRows(AppLocalizations l10n, AppSettings settings) {
    final count = settings.crashReports
        ? ref.watch(crashReportsProvider).value?.length
        : null;
    return [
      VSettingsRow.toggle(
        label: l10n.settingsCrashReports,
        subtitle: l10n.settingsCrashReportsSubtitle,
        toggled: settings.crashReports,
        onChanged: (enabled) async {
          await _controller.setCrashReports(enabled);
          ref.invalidate(crashReportsProvider);
        },
      ),
      if (settings.crashReports)
        VSettingsRow.link(
          label: l10n.settingsCrashReportsView,
          value: count == null ? null : l10n.settingsCrashReportsCount(count),
          onPressed: widget.onOpenCrashReports,
        ),
    ];
  }

  /// « Rechercher une mise à jour » (US17) : même vérification qu'au
  /// démarrage, sans la limite d'une par jour, avec un retour dans tous les
  /// cas.
  Widget _checkUpdateRow(AppLocalizations l10n) => VSettingsRow.link(
    label: l10n.settingsCheckUpdate,
    value: _checkingUpdate ? l10n.settingsCheckingUpdate : null,
    onPressed: _checkForUpdate,
  );

  Future<void> _checkForUpdate() async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    UpdateCheckResult result;
    try {
      result = await ref.read(updateCheckerProvider).checkNow();
    } on Object catch (error) {
      result = UpdateCheckFailed(error);
    }
    logUpdateResult(result);
    if (!mounted) return;
    setState(() => _checkingUpdate = false);
    await presentUpdateResult(
      context,
      result,
      openUrl: ref.read(urlOpenerProvider),
      manual: true,
    );
  }

  Widget _licensesRow(AppLocalizations l10n) => VSettingsRow.link(
    label: l10n.settingsLicenses,
    onPressed: () => showLicensePage(
      context: context,
      applicationName: l10n.appTitle,
      applicationVersion: appVersion,
      applicationLegalese: l10n.settingsNoContent,
    ),
  );

  // ---- Libellés

  static String _themeLabel(AppLocalizations l10n, ThemePreference theme) =>
      switch (theme) {
        ThemePreference.dark => l10n.settingsThemeDark,
        ThemePreference.light => l10n.settingsThemeLight,
        ThemePreference.system => l10n.settingsThemeSystem,
      };

  static String _languageLabel(
    AppLocalizations l10n,
    LanguagePreference language,
  ) => switch (language) {
    LanguagePreference.system => l10n.settingsLanguageSystem,
    LanguagePreference.fr => 'Français',
    LanguagePreference.en => 'English',
  };

  static String _audioLanguageLabel(AppLocalizations l10n, String? code) {
    if (code == null) return l10n.settingsAudioLanguageApp;
    for (final (known, name) in audioLanguages) {
      if (known == code) return name;
    }
    return code.toUpperCase();
  }

  // ---- Actions

  Future<void> _chooseBuffer(
    AppLocalizations l10n,
    AppSettings settings,
  ) async {
    final seconds = await _choose<int>(
      title: l10n.settingsBuffer,
      text: l10n.settingsBufferText,
      options: [
        for (final seconds in AppSettings.bufferChoices)
          (seconds, l10n.settingsBufferValue(seconds)),
      ],
      current: settings.bufferSeconds,
    );
    if (seconds != null) await _controller.setBufferSeconds(seconds.$1);
  }

  Future<void> _chooseCacheLimit(
    AppLocalizations l10n,
    AppSettings settings,
  ) async {
    final megabytes = await _choose<int>(
      title: l10n.settingsImageCacheLimit,
      text: l10n.settingsImageCacheLimitText,
      options: [
        for (final megabytes in AppSettings.imageCacheLimitChoices)
          (megabytes, _limitLabel(l10n, megabytes)),
      ],
      current: settings.imageCacheLimitMb,
    );
    if (megabytes == null) return;
    await _controller.setImageCacheLimitMb(megabytes.$1);
    ref.invalidate(imageCacheSizeProvider);
  }

  /// Préfixes des groupes de films et séries (RG7), séparés par des
  /// virgules ; vide : les préfixes par défaut. Pris en compte au prochain
  /// rafraîchissement des sources.
  Future<void> _editVodPrefixes(AppLocalizations l10n) async {
    final settings = ref.read(settingsControllerProvider);
    final draft = _PrefixesDraft(settings.vodGroupPrefixes.join(', '));
    final save = await showVDialog<bool>(
      context,
      title: l10n.settingsVodPrefixes,
      text: l10n.settingsVodPrefixesText,
      content: (dialogContext) => _PrefixesField(
        draft: draft,
        onSubmitted: () => Navigator.of(dialogContext).pop(true),
      ),
      actions: [
        VDialogAction(
          label: l10n.editSourceSave,
          value: true,
          variant: VButtonVariant.primary,
        ),
        VDialogAction(label: l10n.actionCancel, value: false),
      ],
    );
    if (save == true) await _controller.setVodGroupPrefixes(draft.text);
  }

  Future<void> _chooseAudioLanguage(
    AppLocalizations l10n,
    AppSettings settings,
  ) async {
    final code = await _choose<String?>(
      title: l10n.settingsAudioLanguage,
      text: l10n.settingsAudioLanguageText,
      options: [
        (null, l10n.settingsAudioLanguageApp),
        for (final (code, name) in audioLanguages) (code, name),
      ],
      current: settings.audioLanguage,
    );
    if (code != null) await _controller.setAudioLanguage(code.$1);
  }

  Future<void> _chooseTheme(AppLocalizations l10n, AppSettings settings) async {
    final theme = await _choose<ThemePreference>(
      title: l10n.settingsTheme,
      options: [
        for (final theme in ThemePreference.values)
          (theme, _themeLabel(l10n, theme)),
      ],
      current: settings.theme,
    );
    if (theme != null) await _controller.setTheme(theme.$1);
  }

  Future<void> _chooseLanguage(
    AppLocalizations l10n,
    AppSettings settings,
  ) async {
    final language = await _choose<LanguagePreference>(
      title: l10n.settingsLanguage,
      options: [
        for (final language in LanguagePreference.values)
          (language, _languageLabel(l10n, language)),
      ],
      current: settings.language,
    );
    if (language != null) await _controller.setLanguage(language.$1);
  }

  /// Liste de choix dans un dialogue (feuille sur mobile). Rend l'option
  /// choisie dans un tuple (elle peut valoir `null`), ou `null` si le
  /// dialogue est fermé sans choix.
  Future<(T,)?> _choose<T>({
    required String title,
    String? text,
    required List<(T, String)> options,
    required T current,
  }) {
    final l10n = AppLocalizations.of(context);
    return showVDialog<(T,)?>(
      context,
      title: title,
      text: text,
      content: (dialogContext) => VSettingsGroup(
        children: [
          for (final (value, label) in options)
            VSettingsRow.choice(
              label: label,
              selected: value == current,
              onPressed: () => Navigator.of(dialogContext).pop((value,)),
            ),
        ],
      ),
      actions: [VDialogAction(label: l10n.actionCancel, value: null)],
    );
  }

  /// User-Agent et Referer par défaut. Un champ vide reprend le défaut.
  Future<void> _editHeaders(
    AppLocalizations l10n,
    AppSettings settings, {
    bool focusReferer = false,
  }) async {
    final draft = _HeadersDraft(
      userAgent: settings.userAgent ?? '',
      referer: settings.referer ?? '',
    );
    final save = await showVDialog<bool>(
      context,
      title: l10n.settingsHeaders,
      text: l10n.settingsHeadersText,
      content: (dialogContext) => _HeadersFields(
        draft: draft,
        focusReferer: focusReferer,
        onSubmitted: () => Navigator.of(dialogContext).pop(true),
      ),
      actions: [
        VDialogAction(
          label: l10n.editSourceSave,
          value: true,
          variant: VButtonVariant.primary,
        ),
        VDialogAction(label: l10n.actionCancel, value: false),
      ],
    );
    if (save == true) {
      await _controller.setHeaders(
        userAgent: draft.userAgent,
        referer: draft.referer,
      );
    }
  }

  Future<void> _clearCache(AppLocalizations l10n) async {
    setState(() => _clearing = true);
    try {
      final freed = await ref.read(imageCacheStoreProvider).clear();
      if (!mounted) return;
      showVToast(
        context,
        message: l10n.settingsCacheCleared(formatBytes(freed, l10n)),
      );
    } on Object catch (error) {
      AppLog.warning('Cache des images non vidé', error: error);
      if (!mounted) return;
      showVToast(
        context,
        message: l10n.settingsCacheClearFailed,
        tone: VToastTone.error,
      );
    } finally {
      ref.invalidate(imageCacheSizeProvider);
      if (mounted) setState(() => _clearing = false);
    }
  }
}

/// Saisie en cours des en-têtes par défaut.
final class _HeadersDraft {
  _HeadersDraft({required this.userAgent, required this.referer});

  String userAgent;
  String referer;
}

/// Champs User-Agent et Referer du dialogue. Ils possèdent leurs
/// contrôleurs, libérés avec eux, après l'animation de fermeture.
class _HeadersFields extends StatefulWidget {
  const _HeadersFields({
    required this.draft,
    required this.focusReferer,
    required this.onSubmitted,
  });

  final _HeadersDraft draft;
  final bool focusReferer;
  final VoidCallback onSubmitted;

  @override
  State<_HeadersFields> createState() => _HeadersFieldsState();
}

class _HeadersFieldsState extends State<_HeadersFields> {
  late final _userAgent = TextEditingController(text: widget.draft.userAgent);
  late final _referer = TextEditingController(text: widget.draft.referer);

  @override
  void dispose() {
    _userAgent.dispose();
    _referer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        VField(
          label: l10n.settingsUserAgentField,
          controller: _userAgent,
          placeholder: defaultUserAgent,
          hint: l10n.settingsUserAgentHint(defaultUserAgent),
          autocorrect: false,
          autofocus: !widget.focusReferer,
          textInputAction: TextInputAction.next,
          onChanged: (value) => widget.draft.userAgent = value,
        ),
        SizedBox(height: context.verre.space.s4),
        VField(
          label: l10n.settingsRefererField,
          controller: _referer,
          placeholder: l10n.settingsRefererPlaceholder,
          hint: l10n.settingsRefererHint,
          keyboardType: TextInputType.url,
          autocorrect: false,
          autofocus: widget.focusReferer,
          onChanged: (value) => widget.draft.referer = value,
          onSubmitted: (_) => widget.onSubmitted(),
        ),
      ],
    );
  }
}

/// Champ de la clé TMDB, masqué ; vide : la clé enregistrée reste.
final class _PrefixesDraft {
  _PrefixesDraft(this.text);

  String text;
}

/// Champ des préfixes. Il possède son contrôleur, libéré avec lui, après
/// l'animation de fermeture.
class _PrefixesField extends StatefulWidget {
  const _PrefixesField({required this.draft, required this.onSubmitted});

  final _PrefixesDraft draft;
  final VoidCallback onSubmitted;

  @override
  State<_PrefixesField> createState() => _PrefixesFieldState();
}

class _PrefixesFieldState extends State<_PrefixesField> {
  late final _text = TextEditingController(text: widget.draft.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return VField(
      label: l10n.settingsVodPrefixesField,
      controller: _text,
      placeholder: defaultVodGroupPrefixes.join(', '),
      hint: l10n.settingsVodPrefixesHint,
      autocorrect: false,
      autofocus: true,
      onChanged: (value) => widget.draft.text = value,
      onSubmitted: (_) => widget.onSubmitted(),
    );
  }
}

/// Catégories des Réglages TV (TV-14), dans l'ordre affiché.
enum _TvSection {
  sources,
  content,
  playback,
  language,
  storage,
  privacy,
  about,
}
