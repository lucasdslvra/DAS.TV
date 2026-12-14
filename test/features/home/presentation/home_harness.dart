import 'dart:async';

import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_channel_tile.dart';
import 'package:dastv/core/design/widgets/v_rail.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/home/presentation/home_screen.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:dastv/features/vod/domain/playback_progress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../channels/presentation/channels_harness.dart';
import '../../player/presentation/live_player_fakes.dart';

export '../../channels/presentation/channels_harness.dart'
    show testChannel, testPlaylist;

/// Accueil monté avec ses doublures : historique, favoris et chaînes en
/// mémoire, lecteur scripté.
final class HomeScreenHarness {
  final bed = ScreenTestBed();
  int favoritesRequests = 0;
  int channelsRequests = 0;
  int guideRequests = 0;

  /// Cartes « Reprendre » touchées (US08).
  final List<ResumeEntry> resumed = [];

  /// Fiches ouvertes et « Voir plus » des rangées « ajoutés récemment ».
  final List<int> openedMovies = [];
  final List<int> openedSeries = [];
  int moviesRequests = 0;
  int seriesRequests = 0;

  /// Ouvertures du lecteur plein écran ; le compléter le ferme.
  final List<Completer<void>> playerRoutes = [];

  FakeFavorites get favorites => bed.favorites;
  FakeHistory get history => bed.history;

  Future<void> pump(
    WidgetTester tester,
    List<Channel> channels, {
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
    Brightness brightness = Brightness.dark,
  }) async {
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1440, 900),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...bed.overrides,
          channelRepositoryProvider.overrideWithValue(
            FakeChannels(channels, bed.favorites),
          ),
        ],
        child: verreHarness(
          HomeScreen(
            onOpenPlayer: () {
              final route = Completer<void>();
              playerRoutes.add(route);
              return route.future;
            },
            onShowFavorites: () => favoritesRequests++,
            onShowChannels: () => channelsRequests++,
            onOpenGuide: () => guideRequests++,
            onResume: resumed.add,
            onOpenMovie: openedMovies.add,
            onOpenSeries: openedSeries.add,
            onShowMovies: () => moviesRequests++,
            onShowSeries: () => seriesRequests++,
          ),
          formFactor: formFactor,
          textScale: textScale,
          brightness: brightness,
          center: false,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  /// État du lecteur direct partagé.
  LivePlayerState player(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(HomeScreen)))
          .read(livePlayerProvider);
}

/// Noms des tuiles de la rangée des favoris.
List<String> tileNames(WidgetTester tester) => [
  for (final tile in tester.widgetList<VChannelTile>(find.byType(VChannelTile)))
    if (tile.onPressed != null) tile.name,
];

/// Noms des tuiles de la rangée intitulée [title].
List<String> railTileNames(WidgetTester tester, String title) => [
  for (final tile in tester.widgetList<VChannelTile>(
    find.descendant(
      of: find.byWidgetPredicate((w) => w is VRail && w.title == title),
      matching: find.byType(VChannelTile),
    ),
  ))
    if (tile.onPressed != null) tile.name,
];
