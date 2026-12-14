import 'dart:async';

import 'package:dastv/app/app.dart';
import 'package:dastv/app/router.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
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

/// Libellé d'accessibilité de l'élément focalisé (le `Semantics` le plus
/// proche au-dessus de lui).
String? focusedLabel() {
  final context = focusedLeaf()?.context;
  if (context == null) return null;
  String? label;
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is Semantics && (widget.properties.label ?? '').isNotEmpty) {
      label = widget.properties.label;
      return false;
    }
    return true;
  });
  return label;
}

/// Envoie une touche de la télécommande et laisse passer les animations.
Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Touche Retour de la télécommande.
Future<void> pressBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// L'app entière, sur une TV 1080p annoncée à 960 × 540 dp (T09), avec le
/// vrai routeur et des dépôts en mémoire.
final class TvAppHarness {
  TvAppHarness({List<Channel>? channels}) : channels = channels ?? testPlaylist;

  final bed = ScreenTestBed();
  final settings = SettingsTestBed();
  final List<Channel> channels;
  late GoRouter router;

  /// Chemin de l'écran du dessus, routes empilées comprises.
  String get location {
    final matches = router.routerDelegate.currentConfiguration;
    final last = matches.last;
    return last is ImperativeRouteMatch
        ? last.matches.uri.toString()
        : matches.uri.toString();
  }

  Future<void> pump(
    WidgetTester tester, {
    String location = AppRoutes.home,
    List<String> sources = const ['Maison'],
    FakeSourceRepository? sourceRepository,
    List<Override> overrides = const [],
  }) async {
    setSurface(tester, const Size(960, 540));
    router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      withProviders(
        DastvApp(locale: const Locale('fr'), router: router, isTv: true),
        sources: sourceRepository ?? FakeSourceRepository(sources),
        overrides: [
          ...bed.overrides,
          ...settings.overrides,
          channelRepositoryProvider.overrideWithValue(
            FakeChannels(channels, bed.favorites),
          ),
          ...overrides,
        ],
      ),
    );
    await tester.pumpAndSettle();
    if (location != AppRoutes.home) await go(tester, location);
  }

  /// Ouvre [location] par-dessus l'écran courant, comme un lien.
  Future<void> go(WidgetTester tester, String location) async {
    unawaited(router.push(location));
    await tester.pumpAndSettle();
  }
}
