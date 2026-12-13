import 'dart:async';

import 'package:dastv/app/app.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/layout/v_tv_viewport.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/channels/presentation/channels_screen.dart';
import 'package:dastv/features/home/presentation/home_screen.dart';
import 'package:dastv/features/search/presentation/search_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/verre_harness.dart';
import '../features/channels/presentation/channels_harness.dart';
import '../features/player/presentation/live_player_fakes.dart';
import '../features/settings/presentation/settings_fakes.dart';
import '../features/sources/presentation/sources_fakes.dart';
import 'app_harness.dart';

/// Élément focalisé : jamais une portée vide.
FocusNode? focusedLeaf() {
  final primary = FocusManager.instance.primaryFocus;
  return primary is FocusScopeNode ? null : primary;
}

void main() {
  setUpAll(loadInter);

  late ScreenTestBed bed;
  late SettingsTestBed settings;
  late GoRouter router;

  setUp(() {
    bed = ScreenTestBed();
    settings = SettingsTestBed();
  });

  /// App TV sur un écran 1080p annoncé à 960 × 540 dp.
  Future<void> pumpTv(
    WidgetTester tester, {
    ThemeMode? themeMode,
    List<String> sources = const ['Maison'],
  }) async {
    setSurface(tester, const Size(960, 540));
    router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      withProviders(
        DastvApp(
          locale: const Locale('fr'),
          router: router,
          themeMode: themeMode,
          isTv: true,
        ),
        sources: FakeSourceRepository(sources),
        overrides: [
          ...bed.overrides,
          ...settings.overrides,
          channelRepositoryProvider.overrideWithValue(
            FakeChannels(testPlaylist, bed.favorites),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  group('App sur TV (T09)', () {
    testWidgets('format TV, surface 1920 × 1080, thème sombre seul', (
      tester,
    ) async {
      await pumpTv(tester, themeMode: ThemeMode.light);
      final context = tester.element(find.byType(HomeScreen));
      expect(FormFactor.of(context), FormFactor.tv);
      expect(MediaQuery.sizeOf(context), VTvViewport.canvas);
      expect(Theme.of(context).brightness, Brightness.dark);
    });

    testWidgets('un élément est focalisé dès l\'ouverture', (tester) async {
      await pumpTv(tester);
      expect(focusedLeaf(), isNotNull);
    });

    testWidgets('la croix déplace le focus, OK active l\'élément', (
      tester,
    ) async {
      await pumpTv(tester);
      final first = focusedLeaf();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(focusedLeaf(), isNot(same(first)));
      expect(focusedLeaf(), isNotNull);

      // Onglet Direct de la pilule, puis OK.
      final direct = find.text('Direct');
      Focus.of(tester.element(direct)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(find.byType(ChannelsScreen), findsOneWidget);
      expect(focusedLeaf(), isNotNull);
    });

    testWidgets('Retour : d\'un onglet à l\'Accueil, puis quitte l\'app', (
      tester,
    ) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpTv(tester);
      router.go(AppRoutes.live);
      await tester.pumpAndSettle();
      expect(find.byType(ChannelsScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(calls, isNot(contains('SystemNavigator.pop')));

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(calls, contains('SystemNavigator.pop'));
    });

    testWidgets('Retour ferme un dialogue, puis l\'écran ; le focus revient', (
      tester,
    ) async {
      await pumpTv(tester);
      unawaited(router.push(AppRoutes.search));
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      final context = tester.element(find.byType(SearchScreen));
      unawaited(
        showDialog<void>(
          context: context,
          builder: (_) => const AlertDialog(content: Text('Dialogue')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Dialogue'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Dialogue'), findsNothing);
      expect(find.byType(SearchScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(focusedLeaf(), isNotNull);
    });
  });
}
