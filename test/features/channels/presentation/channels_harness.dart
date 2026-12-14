import 'dart:async';

import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_channel_row.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/utils/name_normalizer.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/channel_repository.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/channels/presentation/channels_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import '../../player/presentation/live_player_fakes.dart';

/// Chaînes en mémoire, dans l'ordre de la playlist. Recherche et favoris
/// reprennent les règles du dépôt drift (testées à part, en base).
final class FakeChannels implements ChannelRepository {
  FakeChannels(this.channels, this.favorites);

  final List<Channel> channels;
  final FakeFavorites favorites;

  @override
  Stream<List<String?>> watchGroups() {
    final groups = <String?>[];
    for (final channel in channels) {
      if (channel.group != null && !groups.contains(channel.group)) {
        groups.add(channel.group);
      }
    }
    if (channels.any((c) => c.group == null)) groups.add(null);
    return Stream.value(groups);
  }

  @override
  Stream<List<ChannelGroupCount>> watchGroupCounts() => watchGroups().map(
    (groups) => [
      for (final group in groups)
        ChannelGroupCount(
          group,
          channels.where((channel) => channel.group == group).length,
        ),
    ],
  );

  @override
  Stream<List<Channel>> watchChannels(ChannelFilter filter) => switch (filter) {
    AllChannels() => Stream.value(channels),
    GroupChannels(:final group) => Stream.value([
      for (final channel in channels)
        if (channel.group == group) channel,
    ]),
    SearchChannels(isActive: false) => Stream.value(const []),
    SearchChannels(:final query) => Stream.value([
      for (final channel in channels)
        if (normalizeName(channel.name).contains(normalizeName(query))) channel,
    ]),
    FavoriteChannels() => favorites.watchKeys().map(
      (_) => [
        for (final key in favorites.keys)
          ...channels.where((channel) => channel.key == key),
      ],
    ),
  };

  @override
  Stream<int> watchCount() => Stream.value(channels.length);
}

Channel testChannel(int position, String name, String? group, {int? guideId}) =>
    Channel(
      sourceId: 1,
      streamUrl: 'http://stream.example.test/$position.ts',
      name: name,
      position: position,
      group: group,
      guideId: guideId,
    );

/// Playlist fictive des tests d'écran.
final testPlaylist = [
  testChannel(0, 'Canal Nord HD', 'Généralistes'),
  testChannel(1, 'Atlas Info', 'Info'),
  testChannel(2, 'Horizon Sport', 'Sport'),
  testChannel(3, 'Découverte HD', 'Généralistes'),
  testChannel(4, 'Méridien', null),
  testChannel(5, 'Atlas Info Régions', 'Info'),
];

/// Écran Direct monté avec ses doublures.
final class ChannelsScreenHarness {
  final bed = ScreenTestBed();
  int addRequests = 0;

  /// Ouvertures du lecteur plein écran ; le compléter le ferme.
  final List<Completer<void>> playerRoutes = [];

  FakeFavorites get favorites => bed.favorites;

  Future<void> pump(
    WidgetTester tester,
    List<Channel> channels, {
    FormFactor formFactor = FormFactor.mobile,
    double textScale = 1,
    Size? size,
  }) async {
    setSurface(
      tester,
      size ??
          (formFactor == FormFactor.mobile
              ? const Size(390, 844)
              : const Size(1280, 900)),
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
          ChannelsScreen(
            onAddSource: () => addRequests++,
            onOpenPlayer: () {
              final route = Completer<void>();
              playerRoutes.add(route);
              return route.future;
            },
          ),
          formFactor: formFactor,
          textScale: textScale,
          center: false,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }
}

List<String> chipLabels(WidgetTester tester) =>
    tester.widget<VChips>(find.byType(VChips)).labels;

int selectedChip(WidgetTester tester) =>
    tester.widget<VChips>(find.byType(VChips)).selectedIndex;

List<String> rowNames(WidgetTester tester) => [
  for (final row in tester.widgetList<VChannelRow>(find.byType(VChannelRow)))
    row.name,
];

/// Saisit [text] dans le champ de recherche et attend la recherche.
Future<void> typeSearch(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump();
}
