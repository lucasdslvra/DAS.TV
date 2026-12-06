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
import '../../player/presentation/live_player_controller.dart';
import 'home_providers.dart';

/// Accueil (US14 ; maquettes PC-04 et MO-04).
///
/// - Hero « En direct » (carte vedette sur mobile) : la dernière chaîne
///   regardée, à défaut le premier favori ; masqué sans l'un ni l'autre.
///   Sans EPG (avant US04), il montre le nom et le logo de la chaîne.
/// - Rangée « Chaînes favorites », masquée si vide ; « Tout voir » ouvre
///   Direct sur l'onglet Favoris.
/// - Ni l'un ni l'autre : un état vide renvoie vers Direct.
///
/// Seules les chaînes des sources actives apparaissent. Une tuile favorite
/// zappe dans les favoris ; le hero aussi si sa chaîne est favorite, sinon
/// dans toutes les chaînes (décision US14). La lecture s'arrête à la
/// fermeture du lecteur.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenPlayer,
    required this.onShowFavorites,
    required this.onShowChannels,
    this.topBar,
    this.headerActions = const [],
  });

  /// Ouvre le lecteur plein écran ; se termine à sa fermeture.
  final Future<void> Function() onOpenPlayer;

  /// Direct, onglet Favoris.
  final VoidCallback onShowFavorites;

  /// Direct, toutes les chaînes.
  final VoidCallback onShowChannels;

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

  /// Le hero zappe dans les favoris si sa chaîne en fait partie, sinon dans
  /// toutes les chaînes des sources actives.
  Future<void> _playHero(Channel channel, List<Channel> favorites) async {
    var queue = favorites;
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
    final logoImage = ref.watch(channelLogoImageProvider);
    final loading = !heroValue.hasValue || !favoritesValue.hasValue;
    final hero = heroValue.value;
    final favorites = favoritesValue.value ?? const <Channel>[];

    final empty = !loading && hero == null && favorites.isEmpty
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

    final rail = favorites.isEmpty
        ? null
        : VRail(
            title: l10n.homeFavorites,
            moreLabel: l10n.homeSeeAll,
            onMore: widget.onShowFavorites,
            previousLabel: l10n.railPrevious,
            nextLabel: l10n.railNext,
            gap: mobile ? null : VerreMetrics.railGapTight,
            itemCount: favorites.length,
            prototypeItem: const VChannelTile(name: 'A', onPressed: null),
            itemBuilder: (context, index) {
              final channel = favorites[index];
              return VChannelTile(
                name: channel.name,
                logo: logoImage(channel.logo),
                onPressed: () => unawaited(_play(favorites, index)),
              );
            },
          );

    Widget? logo(Channel channel, double fontSize) => channel.logo == null
        ? null
        : VChannelLogoArt(
            name: channel.name,
            image: logoImage(channel.logo),
            fontSize: fontSize,
            inset: 0,
          );

    void playHero() {
      if (hero != null) unawaited(_playHero(hero, favorites));
    }

    final badge = VBadge(label: l10n.playerLiveBadge, tone: VBadgeTone.live);

    if (mobile) {
      return _MobileHome(
        header: VMobileHeader(
          title: l10n.navHome,
          actions: widget.headerActions,
        ),
        feature: hero == null
            ? null
            : VFeatureCard(
                title: hero.name,
                caption: hero.group,
                badge: badge,
                placeholder: logo(
                  hero,
                  VerreMetrics.channelTileArtFontSizeMobile,
                ),
                semanticLabel: l10n.homeWatchChannel(hero.name),
                onPressed: playHero,
              ),
        rail: rail,
        empty: empty,
      );
    }

    return _DesktopHome(
      topBar: widget.topBar,
      hero: hero == null
          ? null
          : VHero(
              title: hero.name,
              badge: badge,
              eyebrow: hero.group,
              placeholder: logo(hero, VerreMetrics.channelTileArtFontSize),
              topBar: widget.topBar,
              actions: [
                VButton(
                  label: l10n.homeWatch,
                  icon: VIcons.play,
                  onPressed: playHero,
                ),
                FavoriteButton(
                  channelKey: hero.key,
                  size: VIconButtonSize.large,
                ),
              ],
            ),
      rail: rail,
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
    required this.rail,
    required this.empty,
  });

  final Widget? topBar;
  final Widget? hero;
  final Widget? rail;
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final hero = this.hero;
    final empty = this.empty;
    if (empty != null || (hero == null && rail == null)) {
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
            if (rail case final rail?)
              hero == null
                  ? rail
                  // Les rangées remontent sous le hero ; la marge perdue en
                  // bas est rendue par le padding de la liste.
                  : Transform.translate(
                      offset: const Offset(0, -overlap),
                      child: rail,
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
    required this.rail,
    required this.empty,
  });

  final Widget header;
  final Widget? feature;
  final Widget? rail;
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
          if (rail case final rail?) ...[
            SizedBox(height: verre.space.s5),
            rail,
          ],
        ],
      ),
    );
  }
}
