import 'dart:async';

import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_channel_row.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/channel_repository.dart';
import 'package:dastv/features/channels/presentation/channels_providers.dart';
import 'package:dastv/features/channels/presentation/channels_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';

/// Chaînes en mémoire, dans l'ordre de la playlist.
final class _FakeChannels implements ChannelRepository {
  _FakeChannels(this.channels);

  final List<Channel> channels;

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
  Stream<List<Channel>> watchChannels(ChannelFilter filter) => Stream.value([
    for (final channel in channels)
      if (filter is AllChannels ||
          (filter is GroupChannels && filter.group == channel.group))
        channel,
  ]);

  @override
  Stream<int> watchCount() => Stream.value(channels.length);
}

Channel _channel(int position, String name, String? group) => Channel(
  sourceId: 1,
  streamUrl: 'http://stream.example.test/$position.ts',
  name: name,
  position: position,
  group: group,
);

final _playlist = [
  _channel(0, 'Canal Nord HD', 'Généralistes'),
  _channel(1, 'Atlas Info', 'Info'),
  _channel(2, 'Horizon Sport', 'Sport'),
  _channel(3, 'Découverte HD', 'Généralistes'),
  _channel(4, 'Méridien', null),
  _channel(5, 'Atlas Info Régions', 'Info'),
];

String _n(int value) => NumberFormat.decimalPattern('fr').format(value);

void main() {
  setUpAll(loadInter);

  late int addRequests;
  setUp(() => addRequests = 0);

  Future<void> pumpScreen(
    WidgetTester tester,
    List<Channel> channels, {
    FormFactor formFactor = FormFactor.mobile,
    double textScale = 1,
  }) async {
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1280, 900),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          channelRepositoryProvider.overrideWithValue(_FakeChannels(channels)),
          channelLogoImageProvider.overrideWithValue((_) => null),
        ],
        child: verreHarness(
          ChannelsScreen(onAddSource: () => addRequests++),
          formFactor: formFactor,
          textScale: textScale,
          center: false,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  List<String> chipLabels(WidgetTester tester) =>
      tester.widget<VChips>(find.byType(VChips)).labels;

  List<String> rowNames(WidgetTester tester) => [
    for (final row in tester.widgetList<VChannelRow>(find.byType(VChannelRow)))
      row.name,
  ];

  group('Chaînes groupées par group-title (US01)', () {
    testWidgets('« Toutes » puis les groupes, « Sans groupe » en dernier', (
      tester,
    ) async {
      await pumpScreen(tester, _playlist);
      expect(chipLabels(tester), [
        'Toutes',
        'Généralistes',
        'Info',
        'Sport',
        'Sans groupe',
      ]);
      expect(rowNames(tester), [for (final c in _playlist) c.name]);
    });

    testWidgets('un chip affiche les chaînes de son groupe', (tester) async {
      await pumpScreen(tester, _playlist);
      await tester.tap(find.text('Info'));
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), ['Atlas Info', 'Atlas Info Régions']);

      await tester.ensureVisible(find.text('Sans groupe'));
      await tester.tap(find.text('Sans groupe'));
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), ['Méridien']);

      await tester.ensureVisible(find.text('Toutes'));
      await tester.tap(find.text('Toutes'));
      await tester.pump();
      await tester.pump();
      expect(rowNames(tester), hasLength(6));
    });

    testWidgets('10 000 chaînes : rendu paresseux', (tester) async {
      await pumpScreen(tester, [
        for (var i = 0; i < 10000; i++)
          _channel(i, 'Canal Nord $i', 'Groupe ${i % 8}'),
      ]);
      final rendered = find.byType(VChannelRow).evaluate().length;
      expect(rendered, lessThan(40));
      await tester.fling(find.byType(ListView), const Offset(0, -20000), 5000);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(VChannelRow).evaluate().length, lessThan(40));
    });
  });

  group('Mise en page (maquettes PC-05 et MO-05)', () {
    testWidgets('mobile : grand titre, ajout de source', (tester) async {
      await pumpScreen(tester, _playlist);
      expect(find.text('Direct'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Ajouter une source'));
      expect(addRequests, 1);
      expect(
        tester.widget<VChannelRow>(find.byType(VChannelRow).first).card,
        isFalse,
      );
    });

    testWidgets('PC : nombre de chaînes, lignes en carte', (tester) async {
      await pumpScreen(tester, [
        for (var i = 0; i < 1284; i++) _channel(i, 'Canal Nord $i', 'Info'),
      ], formFactor: FormFactor.desktop);
      expect(find.text('${_n(1284)} chaînes'), findsOneWidget);
      expect(
        tester.widget<VChannelRow>(find.byType(VChannelRow).first).card,
        isTrue,
      );
    });

    testWidgets('aucune chaîne : message et ajout de source', (tester) async {
      await pumpScreen(tester, const []);
      expect(find.text('Aucune chaîne pour l\'instant.'), findsOneWidget);
      await tester.tap(find.text('Ajouter une source'));
      expect(addRequests, 1);
    });

    for (final formFactor in [FormFactor.mobile, FormFactor.desktop]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          _playlist,
          formFactor: formFactor,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
