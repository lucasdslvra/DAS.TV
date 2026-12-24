import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';
import '../theme/verre_theme_data.dart';
import '../widgets/v_badge.dart';
import '../widgets/v_button.dart';
import '../widgets/v_channel_logo.dart';
import '../widgets/v_channel_row.dart';
import '../widgets/v_channel_tile.dart';
import '../widgets/v_chips.dart';
import '../widgets/v_dialog.dart';
import '../widgets/v_empty_state.dart';
import '../widgets/v_epg_grid.dart';
import '../widgets/v_episode.dart';
import '../widgets/v_feature_card.dart';
import '../widgets/v_field.dart';
import '../widgets/v_focusable.dart';
import '../widgets/v_hero.dart';
import '../widgets/v_icon.dart';
import '../widgets/v_icon_button.dart';
import '../widgets/v_media_card.dart';
import '../widgets/v_mobile_header.dart';
import '../widgets/v_nav_pill.dart';
import '../widgets/v_options_panel.dart';
import '../widgets/v_player_controls.dart';
import '../widgets/v_poster.dart';
import '../widgets/v_poster_more.dart';
import '../widgets/v_progress.dart';
import '../widgets/v_rail.dart';
import '../widgets/v_search_field.dart';
import '../widgets/v_settings_group.dart';
import '../widgets/v_source_card.dart';
import '../widgets/v_toast.dart';
import '../widgets/v_toggle.dart';
import '../widgets/v_tv_channel_panel.dart';
import '../widgets/v_tv_keyboard.dart';
import '../widgets/v_tv_pairing.dart';
import '../widgets/v_up_next.dart';

/// Noms fictifs de la charte : aucun nom de chaîne réel.
/// Titres de films fictifs (charte).
const List<String> _sampleMovies = [
  'Le Dernier Phare',
  'Basse saison',
  'Marée basse',
  'Quai Ouest',
];

const List<String> _sampleChannels = [
  'Canal Nord',
  'Atlas Info',
  'Découverte HD',
  'Horizon Sport',
];

/// Nom fictif d'un compte Xtream (maquette PC-03).
const String _sampleXtream = 'Fournisseur Xtream';

/// Largeur d'un téléphone de référence (maquettes mobiles, 390 pt).
const double _phoneWidth = 390;

/// Section Focus TV : colonne des noms, lignes (chaîne, réglage) et épisode
/// à une largeur proche des maquettes TV.
const double _tvLabelWidth = 200;
const double _tvRowWidth = 640;
const double _tvEpisodeWidth = 900;

Widget _labelled(BuildContext context, String label, Widget child) {
  final verre = context.verre;
  return Padding(
    padding: EdgeInsets.only(bottom: verre.space.s4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: verre.text.footnote.copyWith(
            color: verre.colors.textSecondary,
          ),
        ),
        SizedBox(height: verre.space.s2),
        child,
      ],
    ),
  );
}

/// Chips de groupe et contrôle segmenté (fiche Chips, US01).
class GalleryChipsSamples extends StatefulWidget {
  const GalleryChipsSamples({super.key});

  @override
  State<GalleryChipsSamples> createState() => _GalleryChipsSamplesState();
}

class _GalleryChipsSamplesState extends State<GalleryChipsSamples> {
  int _chip = 0;
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labelled(
          context,
          l10n.galleryVariants,
          VChips(
            semanticLabel: l10n.channelsGroups,
            labels: [
              l10n.channelsAll,
              l10n.navLive,
              l10n.navGuide,
              l10n.channelsUngrouped,
            ],
            selectedIndex: _chip,
            onSelected: (index) => setState(() => _chip = index),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: VSegmented(
            semanticLabel: l10n.addSourceType,
            labels: [l10n.addSourceTypeM3u, l10n.addSourceTypeFile],
            selectedIndex: _segment,
            onSelected: (index) => setState(() => _segment = index),
          ),
        ),
      ],
    );
  }
}

/// Champ : repos, aide, erreur (fiche Champ, US01).
class GalleryFieldSamples extends StatelessWidget {
  const GalleryFieldSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VField(
            label: l10n.addSourceName,
            placeholder: 'playlist.example.test',
            hint: l10n.addSourceNameHint,
          ),
          SizedBox(height: space.s5),
          VField(
            label: l10n.addSourceUrl,
            placeholder: 'https://',
            error: l10n.errorNotM3uUrl,
          ),
          SizedBox(height: space.s5),
          VField(
            label: l10n.addSourceEpg,
            placeholder: l10n.addSourceEpgPlaceholder,
            enabled: false,
          ),
        ],
      ),
    );
  }
}

/// Recherche : compacte vide, compacte remplie, grande (fiche Recherche,
/// US03).
class GallerySearchSamples extends StatelessWidget {
  const GallerySearchSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _labelled(
            context,
            'compact',
            VSearchField(
              label: l10n.channelsSearch,
              placeholder: l10n.channelsSearch,
              clearLabel: l10n.actionClearSearch,
            ),
          ),
          _labelled(
            context,
            'compact',
            VSearchField(
              label: l10n.channelsSearch,
              clearLabel: l10n.actionClearSearch,
              controller: TextEditingController(text: _sampleChannels[1]),
            ),
          ),
          SizedBox(height: space.s2),
          _labelled(
            context,
            'large',
            VSearchField(
              label: l10n.channelsSearch,
              placeholder: l10n.channelsSearch,
              clearLabel: l10n.actionClearSearch,
              size: VSearchFieldSize.large,
            ),
          ),
        ],
      ),
    );
  }
}

/// États vides : sans action et avec actions (fiche État vide, US03).
class GalleryEmptyStateSamples extends StatelessWidget {
  const GalleryEmptyStateSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: context.verre.space.s10,
      runSpacing: context.verre.space.s10,
      children: [
        SizedBox(
          width: _phoneWidth,
          child: VEmptyState(
            icon: VIcons.heart,
            title: l10n.channelsFavoritesEmptyTitle,
            text: l10n.channelsFavoritesEmptyText,
          ),
        ),
        SizedBox(
          width: _phoneWidth,
          child: VEmptyState(
            icon: VIcons.live,
            title: l10n.channelsEmpty,
            actions: [
              VButton(
                label: l10n.gallerySampleAddSource,
                icon: VIcons.plus,
                block: true,
                onPressed: () {},
              ),
              VButton(
                label: l10n.gallerySampleUseXtream,
                variant: VButtonVariant.plain,
                block: true,
                onPressed: () {},
              ),
            ],
            note: l10n.gallerySampleNoContent,
          ),
        ),
      ],
    );
  }
}

/// Barres de progression : tailles et couleurs (fiche Progression, US01).
class GalleryProgressSamples extends StatelessWidget {
  const GalleryProgressSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _labelled(context, l10n.gallerySizes, const VProgress(value: 0.38)),
          const VProgress(value: 0.5, size: VProgressSize.medium),
          SizedBox(height: space.s4),
          VProgress(
            value: 0.72,
            size: VProgressSize.large,
            tone: VProgressTone.accent,
            semanticLabel: l10n.importProgressLabel,
          ),
        ],
      ),
    );
  }
}

/// Toasts de succès et d'erreur (fiche Toast, US01).
class GalleryToastSamples extends StatelessWidget {
  const GalleryToastSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return Wrap(
      spacing: space.s4,
      runSpacing: space.s4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        VToast(
          message: [
            l10n.importDoneChannels(_sampleChannels.first, 1284),
            l10n.importDoneSkipped(3),
          ].join(' · '),
        ),
        VToast(message: l10n.errorUnreachable, tone: VToastTone.error),
        VButton(
          label: l10n.gallerySectionToast,
          size: VButtonSize.small,
          variant: VButtonVariant.plain,
          onPressed: () => showVToast(
            context,
            message: l10n.importDoneChannels(_sampleChannels[1], 24),
          ),
        ),
      ],
    );
  }
}

/// Logos : tailles, initiales, variante claire (fiche Logo de chaîne).
class GalleryChannelLogoSamples extends StatelessWidget {
  const GalleryChannelLogoSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final space = context.verre.space;
    return Wrap(
      spacing: space.s4,
      runSpacing: space.s4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final size in VChannelLogoSize.values)
          VChannelLogo(name: _sampleChannels[2], size: size),
        VChannelLogo(name: _sampleChannels[0], light: true),
        VChannelLogo(name: _sampleChannels[1]),
      ],
    );
  }
}

/// Lignes de chaîne : liste mobile et variante carte (fiche Ligne de
/// chaîne).
class GalleryChannelRowSamples extends StatelessWidget {
  const GalleryChannelRowSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: math.min(constraints.maxWidth, 460),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < 3; i++)
              VChannelRow(
                name: _sampleChannels[i],
                logo: VChannelLogo(name: _sampleChannels[i]),
                showSeparator: i < 2,
                playing: i == 1,
                onPressed: () {},
              ),
            SizedBox(height: space.s4),
            VChannelRow(
              name: _sampleChannels[3],
              logo: VChannelLogo(name: _sampleChannels[3]),
              number: 12,
              subtitle: l10n.gallerySampleProgram,
              endTime: '21:30',
              progress: 0.51,
              card: true,
              onPressed: () {},
            ),
            SizedBox(height: space.s4),
            // Résultat de recherche (US16) : partie trouvée et source.
            VChannelRow(
              name: _sampleChannels[2],
              logo: VChannelLogo(name: _sampleChannels[2]),
              highlight: const TextRange(start: 0, end: 5),
              trailing: l10n.gallerySampleSource,
              subtitle: l10n.gallerySampleProgram,
              onPressed: () {},
            ),
            // Programme en cours trouvé par la recherche (US04).
            VChannelRow(
              name: l10n.gallerySampleProgramDoc,
              logo: VChannelLogo(name: _sampleChannels[2]),
              highlight: const TextRange(start: 4, end: 7),
              badge: VBadge(label: l10n.searchLiveBadge, tone: VBadgeTone.live),
              subtitle: '${_sampleChannels[2]} · 20:50 – 21:45',
              progress: 0.38,
              showSeparator: false,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

/// En-têtes mobiles : grand titre et barre de second niveau (fiche En-tête
/// mobile).
class GalleryMobileHeaderSamples extends StatelessWidget {
  const GalleryMobileHeaderSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: math.min(constraints.maxWidth, _phoneWidth),
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: VerreLayout(
            formFactor: FormFactor.mobile,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VMobileHeader(
                  title: l10n.navLive,
                  actions: [
                    VIconButton(
                      icon: VIcons.plus,
                      semanticLabel: l10n.actionAddSource,
                      variant: VIconButtonVariant.solid,
                      size: VIconButtonSize.small,
                      onPressed: () {},
                    ),
                  ],
                  bottom: [
                    VChips(
                      labels: [l10n.channelsAll, l10n.channelsUngrouped],
                      selectedIndex: 0,
                      onSelected: (_) {},
                    ),
                  ],
                ),
                VMobileHeader.navbar(
                  title: l10n.addSourceMobileTitle,
                  leading: VButton(
                    label: l10n.actionCancel,
                    variant: VButtonVariant.link,
                    onPressed: () {},
                  ),
                  trailing: VButton(
                    label: l10n.addSourceSubmit,
                    variant: VButtonVariant.link,
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Badges dans toutes leurs variantes (fiche Badges, US02).
class GalleryBadgeSamples extends StatelessWidget {
  const GalleryBadgeSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return Wrap(
      spacing: space.s3,
      runSpacing: space.s3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        VBadge(label: l10n.playerLiveBadge, tone: VBadgeTone.live),
        const VBadge(label: '4K'),
        VBadge(label: l10n.gallerySampleNew),
        const VBadge(label: 'HD', tone: VBadgeTone.outline),
        VBadge(label: l10n.gallerySampleUpToDate, tone: VBadgeTone.success),
        VBadge(label: l10n.gallerySampleExpires, tone: VBadgeTone.warning),
        VBadge(label: l10n.gallerySampleError, tone: VBadgeTone.danger),
      ],
    );
  }
}

/// Panneaux d'options audio et sous-titres (fiche Panneau d'options, US02),
/// posés sur un fond sombre comme dans le lecteur.
class GalleryOptionsPanelSamples extends StatefulWidget {
  const GalleryOptionsPanelSamples({super.key});

  @override
  State<GalleryOptionsPanelSamples> createState() =>
      _GalleryOptionsPanelSamplesState();
}

class _GalleryOptionsPanelSamplesState
    extends State<GalleryOptionsPanelSamples> {
  int _audio = 0;
  int _subtitles = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Theme(
      data: buildVerreTheme(Brightness.dark),
      child: Builder(
        builder: (context) {
          final verre = context.verre;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: verre.colors.surface2,
              borderRadius: BorderRadius.circular(verre.radius.lg),
            ),
            child: Padding(
              padding: EdgeInsets.all(verre.space.s4),
              child: Wrap(
                spacing: verre.space.s4,
                runSpacing: verre.space.s4,
                children: [
                  VOptionsPanel(
                    title: l10n.playerAudio,
                    options: [
                      l10n.playerLanguageName('fr'),
                      l10n.playerLanguageName('en'),
                    ],
                    selectedIndex: _audio,
                    onSelected: (i) => setState(() => _audio = i),
                  ),
                  VOptionsPanel(
                    title: l10n.playerSubtitles,
                    options: [
                      l10n.playerSubtitlesOff,
                      l10n.playerLanguageName('fr'),
                    ],
                    selectedIndex: _subtitles,
                    onSelected: (i) => setState(() => _subtitles = i),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Commandes du lecteur direct sur une image fictive (fiche Commandes du
/// lecteur, US02).
class GalleryPlayerControlsSamples extends StatelessWidget {
  const GalleryPlayerControlsSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Theme(
      data: buildVerreTheme(Brightness.dark),
      child: Builder(
        builder: (context) {
          final verre = context.verre;
          return ClipRRect(
            borderRadius: BorderRadius.circular(verre.radius.lg),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ColoredBox(
                color: verre.colors.surface2,
                child: VPlayerControls(
                  visible: true,
                  title: l10n.gallerySampleProgramDoc,
                  kicker: _sampleChannels[2],
                  caption: l10n.programmeNext(
                    '21:45',
                    l10n.gallerySampleProgramNext,
                  ),
                  logo: VChannelLogo(
                    name: _sampleChannels[2],
                    size: VChannelLogoSize.small,
                  ),
                  leading: VIconButton(
                    icon: VIcons.down,
                    semanticLabel: l10n.actionClosePlayer,
                    onPressed: () {},
                  ),
                  topActions: [
                    VIconButton(
                      icon: VIcons.cc,
                      semanticLabel: l10n.playerAudioAndSubtitles,
                      onPressed: () {},
                    ),
                  ],
                  primaryAction: VIconButton(
                    icon: VIcons.pause,
                    semanticLabel: l10n.actionPause,
                    variant: VIconButtonVariant.primary,
                    onPressed: () {},
                  ),
                  // Programme en cours (US04) : barre de temps du direct.
                  status: VLiveScrubber(
                    start: '20:50',
                    end: '21:45',
                    progress: 0.38,
                    trailing: VBadge(
                      label: l10n.playerLive,
                      tone: VBadgeTone.live,
                    ),
                  ),
                  previous: VZapTarget(
                    label: l10n.playerPreviousChannel,
                    name: _sampleChannels[1],
                    onPressed: () {},
                  ),
                  next: VZapTarget(
                    label: l10n.playerNextChannel,
                    name: _sampleChannels[3],
                    onPressed: () {},
                  ),
                  notice: VToast(
                    tone: VToastTone.error,
                    message: l10n.playerReconnecting(2, 3),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Hero de l'accueil PC sans image : fond `surface-1`, couleurs du thème,
/// logo à droite (fiche Hero, US14) ; programme en cours, avancement et
/// temps restant (US04).
class GalleryHeroSamples extends StatelessWidget {
  const GalleryHeroSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return VerreLayout(
      formFactor: FormFactor.desktop,
      child: VHero(
        title: l10n.gallerySampleProgramDoc,
        badge: VBadge(label: l10n.playerLiveBadge, tone: VBadgeTone.live),
        eyebrow: '${_sampleChannels[0]} · 20:50 – 21:45',
        description: l10n.gallerySampleProgramDesc,
        progress: 0.38,
        progressLabel: l10n.programmeRemainingMinutes(34),
        placeholder: VChannelLogoArt(
          name: _sampleChannels[0],
          fontSize: VerreMetrics.channelTileArtFontSize,
          inset: 0,
        ),
        actions: [
          VButton(label: l10n.homeWatch, icon: VIcons.play, onPressed: () {}),
          VButton(
            label: l10n.navGuide,
            variant: VButtonVariant.glass,
            onPressed: () {},
          ),
          VIconButton(
            icon: VIcons.heart,
            semanticLabel: l10n.actionAddFavorite,
            size: VIconButtonSize.large,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

/// Carte vedette mobile sans image (fiche Carte vedette, US14).
class GalleryFeatureCardSamples extends StatelessWidget {
  const GalleryFeatureCardSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: math.min(constraints.maxWidth, _phoneWidth - 2 * space.s5),
        child: VFeatureCard(
          title: l10n.gallerySampleProgramDoc,
          caption:
              '${_sampleChannels[2]} · ${l10n.programmeRemainingMinutes(34)}',
          progress: 0.38,
          badge: VBadge(label: l10n.playerLiveBadge, tone: VBadgeTone.live),
          placeholder: VChannelLogoArt(
            name: _sampleChannels[2],
            fontSize: VerreMetrics.channelTileArtFontSizeMobile,
            inset: 0,
          ),
          onPressed: () {},
        ),
      ),
    );
  }
}

/// Cartes de choix de l'écran Bienvenue PC (US13) et lignes de l'écran
/// Sources (US11) : à jour, mise à jour en cours, erreur, désactivée ; menu
/// du bouton « Plus » (fiches Carte source et Panneau d'options).
class GallerySourceCardSamples extends StatefulWidget {
  const GallerySourceCardSamples({super.key});

  @override
  State<GallerySourceCardSamples> createState() =>
      _GallerySourceCardSamplesState();
}

class _GallerySourceCardSamplesState extends State<GallerySourceCardSamples> {
  bool _active = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    String summary(int count) =>
        '${l10n.sourceTypeM3u} · ${l10n.sourceChannelCount(count)}';
    final name = l10n.gallerySampleSource;
    final rows = <Widget>[
      VSourceCard.row(
        icon: VIcons.link,
        title: name,
        meta: [summary(1284), l10n.sourceUpdatedHours(3)],
        status: VBadge(
          label: l10n.sourceStatusUpToDate,
          tone: VBadgeTone.success,
        ),
        trailing: VIconButton(
          icon: VIcons.refresh,
          semanticLabel: l10n.sourceRefreshLabel(name),
          variant: VIconButtonVariant.solid,
          size: VIconButtonSize.small,
          onPressed: () {},
        ),
        active: _active,
        onActiveChanged: (value) => setState(() => _active = value),
        activeLabel: l10n.sourceActiveLabel(name),
        onMore: () {},
        moreLabel: l10n.sourceOptionsLabel(name),
      ),
      VSourceCard.row(
        icon: VIcons.link,
        title: _sampleChannels[1],
        meta: [summary(3410)],
        active: true,
        onActiveChanged: (_) {},
        activeLabel: l10n.sourceActiveLabel(_sampleChannels[1]),
        onMore: () {},
        moreLabel: l10n.sourceOptionsLabel(_sampleChannels[1]),
        progress: 0.72,
        progressLabel: l10n.sourceStatusUpdating,
        progressValueLabel: '72 %',
      ),
      VSourceCard.row(
        icon: VIcons.link,
        title: _sampleChannels[2],
        meta: [summary(24)],
        status: VBadge(
          label: l10n.sourceErrorUnreachable,
          tone: VBadgeTone.danger,
        ),
        trailing: VButton(
          label: l10n.actionRetry,
          variant: VButtonVariant.plain,
          size: VButtonSize.small,
          onPressed: () {},
        ),
        active: true,
        onActiveChanged: (_) {},
        activeLabel: l10n.sourceActiveLabel(_sampleChannels[2]),
        onMore: () {},
        moreLabel: l10n.sourceOptionsLabel(_sampleChannels[2]),
      ),
      // Compte Xtream qui expire dans moins de 7 jours (US05).
      VSourceCard.row(
        icon: VIcons.server,
        title: _sampleXtream,
        meta: [
          '${l10n.sourceTypeXtream} · ${l10n.sourceChannelCount(3410)}',
          l10n.sourceMaxConnections(2),
        ],
        status: VBadge(
          label: l10n.sourceExpiresOn(
            DateFormat.MMMd(Localizations.localeOf(context).toString())
                .format(DateTime(2026, 12, 2)),
          ),
          tone: VBadgeTone.warning,
        ),
        trailing: VIconButton(
          icon: VIcons.refresh,
          semanticLabel: l10n.sourceRefreshLabel(_sampleXtream),
          variant: VIconButtonVariant.solid,
          size: VIconButtonSize.small,
          onPressed: () {},
        ),
        active: true,
        onActiveChanged: (_) {},
        activeLabel: l10n.sourceActiveLabel(_sampleXtream),
        onMore: () {},
        moreLabel: l10n.sourceOptionsLabel(_sampleXtream),
      ),
      VSourceCard.row(
        icon: VIcons.file,
        title: _sampleChannels[3],
        meta: [summary(860), l10n.sourceStatusDisabled],
        active: false,
        onActiveChanged: (_) {},
        activeLabel: l10n.sourceActiveLabel(_sampleChannels[3]),
        onMore: () {},
        moreLabel: l10n.sourceOptionsLabel(_sampleChannels[3]),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: space.s4,
          runSpacing: space.s4,
          children: [
            for (final (icon, title, text) in [
              (VIcons.link, l10n.welcomeChoiceM3u, l10n.welcomeChoiceM3uText),
              (
                VIcons.server,
                l10n.welcomeChoiceXtream,
                l10n.welcomeChoiceXtreamText,
              ),
              (VIcons.file, l10n.welcomeChoiceFile, l10n.welcomeChoiceFileText),
            ])
              SizedBox(
                width: VerreMetrics.sourceChoiceMinWidth,
                child: VSourceCard.choice(
                  icon: icon,
                  title: title,
                  description: text,
                  onPressed: () {},
                ),
              ),
          ],
        ),
        SizedBox(height: space.s6),
        for (final row in rows) ...[row, SizedBox(height: space.s3)],
        SizedBox(height: space.s3),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: VOptionsPanel.menu(
            title: name,
            options: [l10n.sourceActionEdit, l10n.sourceActionDelete],
            destructive: const {1},
            onSelected: (_) {},
          ),
        ),
      ],
    );
  }
}

/// Interrupteurs activé, désactivé et indisponible (fiche Interrupteur).
class GalleryToggleSamples extends StatefulWidget {
  const GalleryToggleSamples({super.key});

  @override
  State<GalleryToggleSamples> createState() => _GalleryToggleSamplesState();
}

class _GalleryToggleSamplesState extends State<GalleryToggleSamples> {
  bool _on = true;
  bool _off = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = l10n.gallerySampleSource;
    return Wrap(
      spacing: context.verre.space.s6,
      runSpacing: context.verre.space.s4,
      children: [
        VToggle(
          value: _on,
          onChanged: (value) => setState(() => _on = value),
          semanticLabel: l10n.sourceActiveLabel(name),
        ),
        VToggle(
          value: _off,
          onChanged: (value) => setState(() => _off = value),
          semanticLabel: l10n.sourceActiveLabel(name),
        ),
        VToggle(
          value: true,
          onChanged: null,
          semanticLabel: l10n.sourceActiveLabel(name),
        ),
      ],
    );
  }
}

/// Dialogue centré (PC) et feuille (mobile) de confirmation de suppression
/// d'une source (fiche Dialogue et feuille, US11), plus un bouton qui ouvre
/// le vrai dialogue.
class GalleryDialogSamples extends StatelessWidget {
  const GalleryDialogSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    final name = l10n.gallerySampleSource;
    final actions = [
      VDialogAction(
        label: l10n.sourceDeleteConfirm,
        value: true,
        variant: VButtonVariant.danger,
      ),
      VDialogAction(label: l10n.actionCancel, value: false),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: space.s6,
          runSpacing: space.s6,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: VerreMetrics.dialogMaxWidth,
              child: VDialog(
                title: l10n.sourceDeleteTitle(name),
                text: l10n.sourceDeleteText(1284),
                actions: actions,
                onSelected: (_) {},
              ),
            ),
            SizedBox(
              width: _phoneWidth,
              child: VDialog(
                title: l10n.sourceDeleteTitle(name),
                text: l10n.sourceDeleteText(1284),
                actions: actions,
                sheet: true,
                onSelected: (_) {},
              ),
            ),
          ],
        ),
        SizedBox(height: space.s4),
        VButton(
          label: l10n.sourceActionDelete,
          variant: VButtonVariant.danger,
          size: VButtonSize.small,
          onPressed: () => showVDialog<bool>(
            context,
            title: l10n.sourceDeleteTitle(name),
            text: l10n.sourceDeleteText(1284),
            actions: actions,
          ),
        ),
      ],
    );
  }
}

/// Rangée de tuiles de chaîne, dont une focalisée (fiches Rangée et Tuile
/// de chaîne, US14).
class GalleryRailSamples extends StatelessWidget {
  const GalleryRailSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final names = [..._sampleChannels, ..._sampleChannels];
    return VRail(
      title: l10n.homeFavorites,
      moreLabel: l10n.homeSeeAll,
      onMore: () {},
      previousLabel: l10n.railPrevious,
      nextLabel: l10n.railNext,
      gap: FormFactor.of(context) == FormFactor.mobile
          ? null
          : VerreMetrics.railGapTight,
      itemCount: names.length,
      prototypeItem: const VChannelTile(
        name: 'A',
        title: 'A',
        progress: 0,
        endTime: '00:00',
        onPressed: null,
      ),
      itemBuilder: (context, index) {
        // Une tuile sur deux avec son programme en cours (US04).
        final tile = index.isEven
            ? VChannelTile(
                name: names[index],
                title: l10n.gallerySampleProgram,
                progress: 0.7,
                endTime: '21:10',
                onPressed: () {},
              )
            : VChannelTile(name: names[index], onPressed: () {});
        return index == 1 ? VFocusPreview(child: tile) : tile;
      },
    );
  }
}

/// Groupes de réglages (fiche Groupe de réglages, US15) : lien, contrôle
/// segmenté, interrupteur, action destructrice, valeur seule ; liste de
/// choix ; ligne focalisée sur TV.
class GallerySettingsGroupSamples extends StatefulWidget {
  const GallerySettingsGroupSamples({super.key});

  @override
  State<GallerySettingsGroupSamples> createState() =>
      _GallerySettingsGroupSamplesState();
}

class _GallerySettingsGroupSamplesState
    extends State<GallerySettingsGroupSamples> {
  int _theme = 0;
  bool _reports = false;
  int _buffer = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    final themes = [
      l10n.settingsThemeDark,
      l10n.settingsThemeLight,
      l10n.settingsThemeSystem,
    ];
    const buffers = [1, 3, 5, 10];
    return Wrap(
      spacing: space.s6,
      runSpacing: space.s6,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        SizedBox(
          width: VerreMetrics.settingsColumnMinWidth + space.s10,
          child: VSettingsGroup(
            title: l10n.settingsGroupDisplay,
            footer: l10n.settingsNoContent,
            children: [
              VSettingsRow.link(
                label: l10n.sourcesTitle,
                subtitle: l10n.settingsSourcesSubtitle,
                icon: VIcons.source,
                value: l10n.settingsSourcesActive(3),
                onPressed: () {},
              ),
              VSettingsRow.custom(
                label: l10n.settingsTheme,
                trailing: VSegmented(
                  labels: themes,
                  selectedIndex: _theme,
                  onSelected: (index) => setState(() => _theme = index),
                  expand: false,
                  inGroup: true,
                ),
              ),
              VSettingsRow.toggle(
                label: l10n.settingsCrashReports,
                subtitle: l10n.settingsCrashReportsSubtitle,
                toggled: _reports,
                onChanged: (value) => setState(() => _reports = value),
              ),
              VSettingsRow.action(
                label: l10n.settingsClearCache,
                value: l10n.settingsSizeMb('312'),
                danger: true,
                onPressed: () {},
              ),
              VSettingsRow.value(label: l10n.settingsVersion, value: '1.0.0'),
            ],
          ),
        ),
        SizedBox(
          width: _phoneWidth,
          child: VSettingsGroup(
            title: l10n.settingsBuffer,
            children: [
              for (final (index, seconds) in buffers.indexed)
                VSettingsRow.choice(
                  label: l10n.settingsBufferValue(seconds),
                  selected: index == _buffer,
                  onPressed: () => setState(() => _buffer = index),
                ),
            ],
          ),
        ),
        SizedBox(
          width: _phoneWidth,
          child: VerreLayout(
            formFactor: FormFactor.tv,
            child: VFocusPreview(
              child: VSettingsGroup(
                title: l10n.settingsGroupPlayback,
                children: [
                  VSettingsRow.link(
                    label: l10n.settingsBuffer,
                    value: l10n.settingsBufferValue(3),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Grille du guide (US04, PC-06) : programmes passés, en cours, à venir,
/// sélection, chaîne sans programme ; panneau du programme sélectionné.
class GalleryEpgSamples extends StatefulWidget {
  const GalleryEpgSamples({super.key});

  @override
  State<GalleryEpgSamples> createState() => _GalleryEpgSamplesState();
}

class _GalleryEpgSamplesState extends State<GalleryEpgSamples> {
  static final _start = DateTime(2026, 11, 27, 18);
  static final _end = DateTime(2026, 11, 28);
  static final _now = DateTime(2026, 11, 27, 20, 20);

  /// Programme sélectionné : (ligne, rang dans la ligne).
  (int, int) _selected = (0, 2);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final titles = [
      l10n.gallerySampleProgram,
      l10n.gallerySampleProgramNext,
      l10n.gallerySampleProgramDoc,
    ];
    String time(DateTime t) => DateFormat.Hm(l10n.localeName).format(t);

    /// Programmes d'une ligne : durées en minutes depuis 18:00.
    List<VEpgCell> cells(int row) {
      final lengths = [
        [60, 50, 55, 95, 100],
        [90, 75, 75, 120],
        [45, 45, 70, 80, 120],
      ][row];
      var start = _start;
      return [
        for (final (index, minutes) in lengths.indexed)
          () {
            final end = start.add(Duration(minutes: minutes));
            final cell = VEpgCell(
              start: start,
              end: end,
              title: titles[(row + index) % titles.length],
              time: '${time(start)} – ${time(end)}',
              compactTime: time(start),
              state: !end.isAfter(_now)
                  ? VEpgCellState.past
                  : start.isAfter(_now)
                  ? VEpgCellState.upcoming
                  : VEpgCellState.now,
              selected: _selected == (row, index),
              onPressed: () => setState(() => _selected = (row, index)),
            );
            start = end;
            return cell;
          }(),
      ];
    }

    final (row, index) = _selected;
    final selected = cells(row)[index];
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: math.min(constraints.maxWidth, 900),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: mobile ? 300 : 360,
              child: VEpgGrid(
                start: _start,
                end: _end,
                now: _now,
                initialTime: _now,
                rowCount: _sampleChannels.length,
                timeLabel: time,
                channelBuilder: (context, row) => VEpgChannel(
                  name: _sampleChannels[row],
                  logo: VChannelLogo(
                    name: _sampleChannels[row],
                    size: VChannelLogoSize.extraSmall,
                  ),
                ),
                rowBuilder: (context, row) => VEpgRow(
                  cells: row < 3 ? cells(row) : const [],
                  emptyLabel: l10n.guideNoInformation,
                ),
              ),
            ),
            if (!mobile) ...[
              SizedBox(height: space.s4),
              VEpgDetails(
                logo: VChannelLogo(name: _sampleChannels[row]),
                kicker: '${_sampleChannels[row]} · ${selected.time}',
                title: selected.title,
                description: l10n.gallerySampleProgramDesc,
                action: VButton(
                  label: l10n.guideWatch,
                  icon: VIcons.play,
                  size: VButtonSize.small,
                  onPressed: () {},
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Affiches (fiche Affiche, US06) : légende, badge « Nouveau », reprise,
/// petite taille, une focalisée.
class GalleryPosterSamples extends StatelessWidget {
  const GalleryPosterSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    return Wrap(
      spacing: VerreMetrics.posterRailGap,
      runSpacing: verre.space.s5,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        VPoster(
          title: _sampleMovies[0],
          caption: true,
          subtitle: '2024 · 1 h 44',
          badge: l10n.movieNew,
          onPressed: () {},
        ),
        VFocusPreview(
          child: VPoster(
            title: _sampleMovies[1],
            caption: true,
            subtitle: '2022',
            onPressed: () {},
          ),
        ),
        VPoster(title: _sampleMovies[2], progress: 0.4, onPressed: () {}),
        VPoster(
          title: _sampleMovies[3],
          size: VPosterSize.small,
          onPressed: () {},
        ),
        VPosterMore(label: l10n.railSeeMore, onPressed: () {}),
        VFocusPreview(
          child: VPosterMore(label: l10n.railSeeMore, onPressed: () {}),
        ),
        VPosterMore(
          label: l10n.railSeeMore,
          size: VPosterSize.small,
          onPressed: () {},
        ),
      ],
    );
  }
}

/// Barre de temps du lecteur VOD (PC-12, MO-12) : toucher ou glisser pour
/// se déplacer, mémoire tampon en clair.
class GalleryVodScrubberSamples extends StatefulWidget {
  const GalleryVodScrubberSamples({super.key});

  @override
  State<GalleryVodScrubberSamples> createState() =>
      _GalleryVodScrubberSamplesState();
}

class _GalleryVodScrubberSamplesState extends State<GalleryVodScrubberSamples> {
  static const _duration = Duration(minutes: 104);
  Duration _position = const Duration(minutes: 42, seconds: 10);

  String _time(Duration value) {
    final seconds = value.inSeconds;
    final h = seconds ~/ 3600;
    final m = ((seconds % 3600) ~/ 60).toString().padLeft(h > 0 ? 2 : 1, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  void _seek(Duration value) => setState(
    () => _position = Duration(
      milliseconds: value.inMilliseconds.clamp(0, _duration.inMilliseconds),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Theme(
      data: buildVerreTheme(Brightness.dark),
      child: Builder(
        builder: (context) => ColoredBox(
          color: context.verre.colors.bg,
          child: Padding(
            padding: EdgeInsets.all(context.verre.space.s5),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: context.verre.colors.onMedia),
              child: VVodScrubber(
                position: _position,
                duration: _duration,
                buffered: _position + const Duration(minutes: 6),
                elapsedLabel: _time(_position),
                remainingLabel: '\u2212${_time(_duration - _position)}',
                semanticLabel: l10n.playerPosition,
                semanticValue: l10n.playerPositionValue(
                  _time(_position),
                  _time(_duration),
                ),
                onChangeEnd: _seek,
                onIncrease: () =>
                    _seek(_position + const Duration(seconds: 10)),
                onDecrease: () =>
                    _seek(_position - const Duration(seconds: 10)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cartes média (fiche MediaCard, US08) : épisode et film entamés, sans
/// méta (MO-07).
class GalleryMediaCardSamples extends StatelessWidget {
  const GalleryMediaCardSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: context.verre.space.s6,
      runSpacing: context.verre.space.s6,
      children: [
        VMediaCard(
          title: 'Kilomètre 0',
          meta: 'S1 · É4 — La frontière',
          trailing: l10n.programmeRemainingMinutes(18),
          progress: 0.64,
          onPressed: () {},
        ),
        VMediaCard(
          title: _sampleMovies[0],
          meta: l10n.resumeAt('42:10'),
          trailing: l10n.programmeRemainingHours(1, '02'),
          progress: 0.41,
          onPressed: () {},
        ),
        VMediaCard(title: _sampleMovies[1], progress: 0.8, onPressed: () {}),
      ],
    );
  }
}

/// Épisodes (fiche Episode, US07) : vu, en cours, sans résumé, compact.
class GalleryEpisodeSamples extends StatelessWidget {
  const GalleryEpisodeSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: VerreMetrics.episodeListMaxWidth,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VEpisode(
            title: '3. Le col',
            meta: '48 min',
            description:
                'Le convoi franchit la frontière de nuit, sans papiers ni '
                'carburant de réserve.',
            progress: 1,
            seenLabel: l10n.episodeSeen,
            onPressed: () {},
          ),
          VEpisode(
            title: '4. La frontière',
            meta: '51 min',
            description: "Ana doit choisir entre le chargement et l'équipage.",
            progress: 0.64,
            onPressed: () {},
          ),
          VEpisode(title: '5. Le retour', meta: '52 min', onPressed: () {}),
          VEpisode(
            title: '6. La dette',
            meta: '49 min',
            description: "Ana rembourse ce qu'elle peut.",
            compact: true,
            divider: false,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

/// Carte « Épisode suivant » (fiche UpNext, US07), sur fond sombre.
class GalleryUpNextSamples extends StatelessWidget {
  const GalleryUpNextSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Theme(
      data: buildVerreTheme(Brightness.dark),
      child: Builder(
        builder: (context) => ColoredBox(
          color: context.verre.colors.bg,
          child: Padding(
            padding: EdgeInsets.all(context.verre.space.s5),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: VUpNext.maxWidthOf(context),
                child: VUpNext(
                  countdownLabel: l10n.upNextCountdown(8),
                  title: 'S1 · É5 — Le retour',
                  playLabel: l10n.upNextPlayNow,
                  cancelLabel: l10n.actionCancel,
                  onPlay: () {},
                  onCancel: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Focus TV (fiche Focus TV, T09) : chaque widget focalisable en format
/// TV, au repos puis focalisé (`.is-focused`), sur le thème sombre seul.
class GalleryTvFocusSamples extends StatelessWidget {
  const GalleryTvFocusSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void noop() {}
    final samples = <(String, Widget Function(), double?)>[
      (
        'VButton',
        () => VButton(
          label: l10n.gallerySampleAddSource,
          variant: VButtonVariant.glass,
          onPressed: noop,
        ),
        null,
      ),
      (
        'VButton',
        () => VButton(
          label: l10n.galleryStateFocused,
          variant: VButtonVariant.plain,
          onPressed: noop,
        ),
        null,
      ),
      (
        'VIconButton',
        () => VIconButton(
          icon: VIcons.search,
          semanticLabel: l10n.actionSearch,
          onPressed: noop,
        ),
        null,
      ),
      (
        'VChips',
        () => VChips(
          semanticLabel: l10n.channelsGroups,
          labels: [l10n.channelsAll, l10n.navLive],
          selectedIndex: 0,
          onSelected: (_) {},
        ),
        null,
      ),
      (
        'VChannelRow',
        () => VChannelRow(
          name: _sampleChannels[0],
          logo: VChannelLogo(name: _sampleChannels[0]),
          number: 1,
          subtitle: l10n.gallerySampleProgram,
          progress: 0.4,
          showSeparator: false,
          onPressed: noop,
        ),
        _tvRowWidth,
      ),
      (
        'VMediaCard',
        () =>
            VMediaCard(title: _sampleMovies[0], progress: 0.4, onPressed: noop),
        null,
      ),
      (
        'VPoster',
        () => VPoster(title: _sampleMovies[1], onPressed: noop),
        null,
      ),
      (
        'VPosterMore',
        () => VPosterMore(label: l10n.railSeeMore, onPressed: noop),
        null,
      ),
      (
        'VEpisode',
        () =>
            VEpisode(title: '4. La frontière', meta: '51 min', onPressed: noop),
        _tvEpisodeWidth,
      ),
      (
        'VSettingsRow',
        () => VSettingsRow.link(
          label: l10n.settingsBuffer,
          value: l10n.settingsBufferValue(3),
          onPressed: noop,
        ),
        _tvRowWidth,
      ),
    ];
    return Theme(
      data: buildVerreTheme(Brightness.dark),
      child: VerreLayout(
        formFactor: FormFactor.tv,
        child: Builder(
          builder: (context) {
            final verre = context.verre;
            final space = verre.space;
            Widget sized(Widget child, double? width) =>
                width == null ? child : SizedBox(width: width, child: child);
            return DecoratedBox(
              decoration: BoxDecoration(
                color: verre.colors.bg,
                borderRadius: BorderRadius.circular(verre.radius.lg),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.all(space.s8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VNavPill(
                      semanticLabel: l10n.navMain,
                      items: [l10n.navHome, l10n.navLive, l10n.navGuide],
                      selectedIndex: 0,
                      onSelected: (_) {},
                    ),
                    for (final (name, build, width) in samples)
                      Padding(
                        padding: EdgeInsets.only(top: space.s8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: _tvLabelWidth,
                              child: Text(name, style: verre.text.tvCaption),
                            ),
                            _labelled(
                              context,
                              l10n.galleryStateRest,
                              sized(build(), width),
                            ),
                            SizedBox(width: space.s12),
                            _labelled(
                              context,
                              l10n.galleryStateFocused,
                              VFocusPreview(child: sized(build(), width)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Pose [child] sur une surface TV sombre (`.v-root.v-tv`).
class _TvSurface extends StatelessWidget {
  const _TvSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: buildVerreTheme(Brightness.dark),
    child: VerreLayout(
      formFactor: FormFactor.tv,
      child: Builder(
        builder: (context) {
          final verre = context.verre;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: verre.colors.bg,
              borderRadius: BorderRadius.circular(verre.radius.lg),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.all(verre.space.s8),
              child: child,
            ),
          );
        },
      ),
    ),
  );
}

/// Jumelage TV (fiche TvPairing, US09) : en ligne (fiche), en colonne
/// (TV-01) et serveur arrêté. QR code et adresse d'exemple.
class GalleryTvPairingSamples extends StatelessWidget {
  const GalleryTvPairingSamples({super.key});

  static const _address = 'http://192.168.1.42:8080';
  static const _code = '482 913';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    VTvPairing sample(VTvPairingLayout layout, {bool stopped = false}) =>
        VTvPairing(
          layout: layout,
          qrData: stopped ? null : '$_address/pair?t=exemple',
          qrSemanticLabel: l10n.pairingQrLabel,
          title: l10n.pairingTitle,
          text: l10n.pairingText,
          addressIntro: stopped ? null : l10n.pairingAddressIntro,
          address: stopped ? null : _address,
          codeIntro: stopped ? null : l10n.pairingCodeIntro,
          code: stopped ? null : _code,
          status: stopped ? l10n.pairingExpired : null,
          statusTone: VTvPairingTone.warning,
          action: stopped
              ? VButton(
                  label: l10n.pairingRestart,
                  variant: VButtonVariant.plain,
                  onPressed: () {},
                )
              : null,
        );

    return _TvSurface(
      child: Builder(
        builder: (context) {
          final space = context.verre.space;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: VerreMetrics.pairColumnWidth + space.s16,
                child: sample(VTvPairingLayout.row),
              ),
              SizedBox(width: space.s12),
              sample(VTvPairingLayout.column),
              SizedBox(width: space.s12),
              sample(VTvPairingLayout.column, stopped: true),
            ],
          );
        },
      ),
    );
  }
}

/// Liste des chaînes du lecteur direct TV (TV-11, T10) : chaîne lancée
/// marquée, programme en cours.
class GalleryTvChannelPanelSamples extends StatelessWidget {
  const GalleryTvChannelPanelSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _TvSurface(
      child: SizedBox(
        height: VerreMetrics.tvChannelListWidth,
        child: VTvChannelPanel(
          title: l10n.playerChannelsTitle,
          caption: l10n.channelsCount(_sampleChannels.length),
          hint: l10n.playerTvListHint,
          child: ListView(
            children: [
              for (final (i, name) in _sampleChannels.indexed)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: VerreMetrics.tvChannelListRowGap,
                  ),
                  child: VChannelRow(
                    name: name,
                    logo: VChannelLogo(name: name),
                    subtitle: l10n.gallerySampleProgram,
                    endTime: '21:30',
                    progress: 0.4,
                    card: true,
                    showSeparator: false,
                    playing: i == 1,
                    onPressed: () {},
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Clavier à l'écran (fiche TvKeyboard, US09) : taille de la fiche, taille
/// TV-02 et disposition de la Recherche TV (TV-13), qui écrivent dans un
/// champ d'exemple.
class GalleryTvKeyboardSamples extends StatefulWidget {
  const GalleryTvKeyboardSamples({super.key});

  @override
  State<GalleryTvKeyboardSamples> createState() =>
      _GalleryTvKeyboardSamplesState();
}

class _GalleryTvKeyboardSamplesState extends State<GalleryTvKeyboardSamples> {
  final _text = TextEditingController(text: 'http://fournisseur.exem');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = VTvKeyboardLabels(
      keyboard: l10n.tvKeyboardLabel,
      backspace: l10n.tvKeyBackspace,
      enter: l10n.tvKeyEnter,
      shift: l10n.tvKeyShift,
      shiftKey: l10n.tvKeyShiftShort,
      symbols: l10n.tvKeySymbols,
      letters: l10n.tvKeyLetters,
      space: l10n.tvKeySpace,
      clear: l10n.tvKeyClear,
    );
    return _TvSurface(
      child: Builder(
        builder: (context) {
          final space = context.verre.space;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: VerreMetrics.pairColumnWidth,
                child: VField(label: l10n.addSourceServer, controller: _text),
              ),
              SizedBox(height: space.s8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VTvKeyboard(controller: _text, labels: labels),
                  SizedBox(width: space.s16),
                  VTvKeyboard(
                    controller: _text,
                    labels: labels,
                    size: VTvKeyboardSize.large,
                  ),
                  SizedBox(width: space.s16),
                  // Recherche (TV-13).
                  VTvKeyboard(
                    controller: _text,
                    labels: labels,
                    size: VTvKeyboardSize.large,
                    layout: VTvKeyboardLayout.search,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
