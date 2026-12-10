import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_badge.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_channel_logo.dart';
import '../../../core/design/widgets/v_channel_tile.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_feature_card.dart';
import '../../../core/design/widgets/v_hero.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/design/widgets/v_rail.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../channels/domain/channel.dart';
import '../../channels/presentation/channels_providers.dart';
import '../../channels/presentation/favorite_button.dart';
import '../../epg/domain/programme.dart';
import '../../epg/presentation/channel_schedule_builder.dart';
import '../../epg/presentation/epg_providers.dart';
import '../../epg/presentation/programme_labels.dart';
import '../../player/presentation/live_player_controller.dart';
import '../../vod/domain/playback_progress.dart';
import '../../vod/presentation/resume_rail.dart';
import '../../vod/presentation/vod_providers.dart';
import 'home_providers.dart';

/// Accueil (US14 ; maquettes PC-04 et MO-04).
///
/// - Hero « En direct » (carte vedette sur mobile) : la dernière chaîne
///   regardée, à défaut le premier favori ; masqué sans l'un ni l'autre.
///   Avec un guide (US04) : programme en cours, horaires, description,
///   avancement, temps restant et image du programme ; sans guide, le nom
///   et le logo de la chaîne.
/// - Rangée « Reprendre » (US08) : films et épisodes entamés, du plus
///   récent au plus ancien, masquée si vide ; une carte reprend la lecture
///   à la position enregistrée.
/// - Tuiles : programme en cours, avancement et heure de fin (US04).
/// - Rangée « Chaînes favorites », masquée si vide ; « Tout voir » ouvre
///   Direct sur l'onglet Favoris.
/// - Rangée « Récemment regardées » (US12), de la plus récente à la plus
///   ancienne, masquée si vide ; la chaîne du hero y figure aussi.
/// - Rien de tout cela : un état vide renvoie vers Direct.
///
/// Seules les chaînes des sources actives apparaissent. Une tuile favorite
/// zappe dans les favoris ; une tuile récente dans toutes les chaînes, comme
/// Direct (décision US12) ; le hero dans les favoris si sa chaîne en fait
/// partie, sinon dans toutes les chaînes (décision US14). La lecture
/// s'arrête à la fermeture du lecteur.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenPlayer,
    required this.onShowFavorites,
    required this.onShowChannels,
    required this.onOpenGuide,
    required this.onResume,
    this.topBar,
    this.headerActions = const [],
  });

  /// Ouvre le lecteur plein écran ; se termine à sa fermeture.
  final Future<void> Function() onOpenPlayer;

  /// Direct, onglet Favoris.
  final VoidCallback onShowFavorites;

  /// Direct, toutes les chaînes.
  final VoidCallback onShowChannels;

  /// Guide des programmes (bouton du hero PC).
  final VoidCallback onOpenGuide;

  /// Reprend un film ou un épisode de la rangée « Reprendre » (US08).
  final ValueChanged<ResumeEntry> onResume;

  /// Barre de navigation PC, posée sur le hero.
  final Widget? topBar;

  /// Boutons icône de l'en-tête mobile.
  final List<Widget> headerActions;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Future<void> _play(List<Channel> queue, int index) async {
    final player = ref.read(livePlayerProvider.notifier);
    final language = Localizations.localeOf(context).languageCode;
    unawaited(player.start(queue, index, appLanguage: language));
    await widget.onOpenPlayer();
    await player.close();
  }

  /// Lance [channel] et zappe dans [preferred] si elle en fait partie,
  /// sinon dans toutes les chaînes des sources actives, comme Direct.
  Future<void> _playWithin(Channel channel, List<Channel> preferred) async {
    var queue = preferred;
    var index = queue.indexWhere((c) => c.key == channel.key);
    if (index < 0) {
      queue = await ref
          .read(channelRepositoryProvider)
          .watchChannels(const AllChannels())
          .first;
      index = queue.indexWhere((c) => c.key == channel.key);
    }
    if (index < 0) (queue, index) = ([channel], 0);
    if (!mounted) return;
    await _play(queue, index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final heroValue = ref.watch(homeHeroProvider);
    final favoritesValue = ref.watch(
      channelsProvider(const FavoriteChannels()),
    );
    final recentValue = ref.watch(recentChannelsProvider);
    final resumeValue = ref.watch(resumeEntriesProvider(ResumeKind.all));
    final logoImage = ref.watch(channelLogoImageProvider);
    final withGuide = ref.watch(hasGuideProvider).value ?? false;
    // Un historique illisible compte comme vide, comme pour le hero.
    final loading =
        !heroValue.hasValue ||
        !favoritesValue.hasValue ||
        (recentValue.isLoading && !recentValue.hasValue) ||
        (resumeValue.isLoading && !resumeValue.hasValue);
    final hero = heroValue.value;
    final favorites = favoritesValue.value ?? const <Channel>[];
    final recent = recentValue.value ?? const <Channel>[];
    // Une progression illisible compte comme vide.
    final resume = resumeValue.value ?? const <ResumeEntry>[];
    final now = ref.watch(minuteProvider).value ?? ref.watch(clockProvider)();
    final current = ref.watch(channelScheduleProvider(hero?.guideId)).current;

    final empty =
        !loading &&
            hero == null &&
            favorites.isEmpty &&
            recent.isEmpty &&
            resume.isEmpty
        ? VEmptyState(
            icon: VIcons.live,
            title: l10n.homeEmptyTitle,
            text: l10n.homeEmptyText,
            actions: [
              VButton(
                label: l10n.homeShowChannels,
                block: true,
                onPressed: widget.onShowChannels,
              ),
            ],
          )
        : null;

    /// Rangée de tuiles ; [onTap] lance la chaîne touchée.
    Widget channelRail(
      String title,
      List<Channel> channels, {
      required void Function(int index) onTap,
      String? moreLabel,
      VoidCallback? onMore,
    }) => VRail(
      title: title,
      moreLabel: moreLabel,
      onMore: onMore,
      previousLabel: l10n.railPrevious,
      nextLabel: l10n.railNext,
      gap: mobile ? null : VerreMetrics.railGapTight,
      itemCount: channels.length,
      // Avec un guide, la rangée prend la hauteur d'une tuile avec programme.
      prototypeItem: withGuide
          ? const VChannelTile(
              name: 'A',
              title: 'A',
              progress: 0,
              endTime: '00:00',
              onPressed: null,
            )
          : const VChannelTile(name: 'A', onPressed: null),
      itemBuilder: (context, index) {
        final channel = channels[index];
        return ChannelScheduleBuilder(
          guideId: channel.guideId,
          builder: (context, schedule, now) {
            final programme = schedule.current;
            return VChannelTile(
              name: channel.name,
              title: programme?.title,
              progress: programme?.progressAt(now),
              endTime: programme == null
                  ? null
                  : programmeTime(l10n, programme.end),
              logo: logoImage(channel.logo),
              onPressed: () => onTap(index),
            );
          },
        );
      },
    );

    final rails = [
      if (resume.isNotEmpty)
        ResumeRail(entries: resume, mixed: true, onResume: widget.onResume),
      if (favorites.isNotEmpty)
        channelRail(
          l10n.homeFavorites,
          favorites,
          onTap: (index) => unawaited(_play(favorites, index)),
          moreLabel: l10n.homeSeeAll,
          onMore: widget.onShowFavorites,
        ),
      if (recent.isNotEmpty)
        channelRail(
          l10n.homeRecent,
          recent,
          // Zapper depuis une chaîne récente parcourt toutes les chaînes,
          // comme Direct, et non l'historique.
          onTap: (index) => unawaited(_playWithin(recent[index], const [])),
        ),
    ];

    Widget? logo(Channel channel, double fontSize) => channel.logo == null
        ? null
        : VChannelLogoArt(
            name: channel.name,
            image: logoImage(channel.logo),
            fontSize: fontSize,
            inset: 0,
          );

    void playHero() {
      if (hero != null) unawaited(_playWithin(hero, favorites));
    }

    final badge = VBadge(label: l10n.playerLiveBadge, tone: VBadgeTone.live);

    /// Image du programme en cours, chargée à l'affichage (cache disque).
    Widget? art(Programme? programme) {
      final image = logoImage(programme?.image);
      if (image == null) return null;
      return Image(
        image: image,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      );
    }

    if (mobile) {
      return _MobileHome(
        header: VMobileHeader(
          title: l10n.navHome,
          actions: widget.headerActions,
        ),
        feature: hero == null
            ? null
            : VFeatureCard(
                title: current?.title ?? hero.name,
                caption: current == null
                    ? hero.group
                    : '${hero.name} · '
                          '${programmeRemaining(l10n, current.remainingAt(now))}',
                progress: current?.progressAt(now),
                art: art(current),
                badge: badge,
                placeholder: logo(
                  hero,
                  VerreMetrics.channelTileArtFontSizeMobile,
                ),
                semanticLabel: l10n.homeWatchChannel(hero.name),
                onPressed: playHero,
              ),
        rails: rails,
        empty: empty,
      );
    }

    return _DesktopHome(
      topBar: widget.topBar,
      hero: hero == null
          ? null
          : VHero(
              title: current?.title ?? hero.name,
              badge: badge,
              eyebrow: current == null
                  ? hero.group
                  : '${hero.name} · ${programmeRange(l10n, current)}',
              description: current?.description,
              progress: current?.progressAt(now),
              progressLabel: current == null
                  ? null
                  : programmeRemaining(l10n, current.remainingAt(now)),
              art: art(current),
              placeholder: logo(hero, VerreMetrics.channelTileArtFontSize),
              topBar: widget.topBar,
              actions: [
                VButton(
                  label: l10n.homeWatch,
                  icon: VIcons.play,
                  onPressed: playHero,
                ),
                VButton(
                  label: l10n.navGuide,
                  variant: VButtonVariant.glass,
                  onPressed: widget.onOpenGuide,
                ),
                FavoriteButton(
                  channelKey: hero.key,
                  size: VIconButtonSize.large,
                ),
              ],
            ),
      rails: rails,
      empty: empty,
    );
  }
}

/// Mise en page PC et TV : hero sous la barre de navigation, puis les
/// rangées, remontées sous le hero (PC-04).
class _DesktopHome extends StatelessWidget {
  const _DesktopHome({
    required this.topBar,
    required this.hero,
    required this.rails,
    required this.empty,
  });

  final Widget? topBar;
  final Widget? hero;
  final List<Widget> rails;
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final hero = this.hero;
    final empty = this.empty;
    if (empty != null || (hero == null && rails.isEmpty)) {
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?topBar,
            Expanded(child: empty ?? const SizedBox.shrink()),
          ],
        ),
      );
    }
    const overlap = VerreMetrics.heroRailOverlap;
    final railColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: VerreMetrics.homeRailGap,
      children: rails,
    );
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: verre.space.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hero != null)
              hero
            else ...[
              ?topBar,
              SizedBox(height: verre.space.s10),
            ],
            if (rails.isNotEmpty)
              hero == null
                  ? railColumn
                  // Les rangées remontent sous le hero ; la marge perdue en
                  // bas est rendue par le padding de la liste.
                  : Transform.translate(
                      offset: const Offset(0, -overlap),
                      child: railColumn,
                    ),
          ],
        ),
      ),
    );
  }
}

/// Mise en page mobile : en-tête, carte vedette, rangées (MO-04). La barre
/// d'onglets flotte au-dessus ; le shell agrandit la marge du bas.
class _MobileHome extends StatelessWidget {
  const _MobileHome({
    required this.header,
    required this.feature,
    required this.rails,
    required this.empty,
  });

  final Widget header;
  final Widget? feature;
  final List<Widget> rails;
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final feature = this.feature;
    final empty = this.empty;
    if (empty != null) {
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Expanded(child: empty),
          ],
        ),
      );
    }
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(
          bottom: verre.space.s8 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          header,
          if (feature != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                verre.space.s5,
                VerreMetrics.mobileHeaderGap,
                verre.space.s5,
                0,
              ),
              child: feature,
            ),
          for (final (index, rail) in rails.indexed) ...[
            SizedBox(
              height: index == 0
                  ? verre.space.s5
                  : VerreMetrics.homeRailGapMobile,
            ),
            rail,
          ],
        ],
      ),
    );
  }
}
