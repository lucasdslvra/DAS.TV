import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_options_panel.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import 'live_player_fakes.dart';
import 'live_player_harness.dart';

/// Deux pistes audio et deux pistes de sous-titres, comme un flux réel.
const _tracks = MediaTracks(
  audio: [
    MediaTrack(id: '1', kind: MediaTrackKind.audio, language: 'fre'),
    MediaTrack(
      id: '2',
      kind: MediaTrackKind.audio,
      language: 'eng',
      title: 'VO',
    ),
  ],
  subtitles: [
    MediaTrack(id: '3', kind: MediaTrackKind.subtitle, language: 'fra'),
    MediaTrack(
      id: '4',
      kind: MediaTrackKind.subtitle,
      language: 'fra',
      title: 'Sourds et malentendants',
    ),
  ],
  selectedAudioId: '1',
);

void main() {
  setUpAll(loadInter);

  Future<ScreenTestBed> openPanel(
    WidgetTester tester, {
    FormFactor formFactor = FormFactor.mobile,
    MediaTracks tracks = _tracks,
  }) async {
    final bed = ScreenTestBed();
    await pumpLivePlayer(tester, bed, formFactor: formFactor);
    bed.service.emitStatus(PlaybackStatus.playing);
    bed.service.emitTracks(tracks);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Audio et sous-titres'));
    await tester.pump();
    return bed;
  }

  group('Pistes audio et sous-titres sélectionnables (US02)', () {
    testWidgets('le bouton CC ouvre les deux panneaux', (tester) async {
      await openPanel(tester);
      expect(find.byType(VOptionsPanel), findsNWidgets(2));
      expect(find.text('Audio'), findsOneWidget);
      expect(find.text('Sous-titres'), findsOneWidget);
      expect(find.text('Français'), findsNWidgets(2));
      expect(find.text('Anglais (VO)'), findsOneWidget);
      expect(find.text('Désactivés'), findsOneWidget);
      expect(find.text('Français (Sourds et malentendants)'), findsOneWidget);
    });

    testWidgets('choisir une piste audio la demande au lecteur', (
      tester,
    ) async {
      final bed = await openPanel(tester);
      await tester.tap(find.text('Anglais (VO)'));
      await tester.pump();
      expect(bed.service.audioSelections, ['2']);
    });

    testWidgets('choisir des sous-titres, puis les désactiver', (tester) async {
      final bed = await openPanel(tester);
      await tester.tap(find.text('Français (Sourds et malentendants)'));
      await tester.pump();
      bed.service.emitTracks(
        MediaTracks(
          audio: _tracks.audio,
          subtitles: _tracks.subtitles,
          selectedAudioId: '1',
          selectedSubtitleId: '4',
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Désactivés'));
      await tester.pump();
      expect(bed.service.subtitleSelections, ['4', null]);
    });

    testWidgets('la piste choisie est cochée', (tester) async {
      await openPanel(tester);
      final panels = tester
          .widgetList<VOptionsPanel>(find.byType(VOptionsPanel))
          .toList();
      expect(panels[0].selectedIndex, 0);
      // Sous-titres désactivés : première option.
      expect(panels[1].selectedIndex, 0);
    });

    testWidgets('flux sans choix de piste : panneau sans plantage', (
      tester,
    ) async {
      await openPanel(tester, tracks: MediaTracks.empty);
      expect(find.text('Piste unique'), findsOneWidget);
      expect(find.text('Désactivés'), findsOneWidget);
    });

    testWidgets('pistes sans langue : titre, sinon « Piste n »', (
      tester,
    ) async {
      await openPanel(
        tester,
        tracks: const MediaTracks(
          audio: [
            MediaTrack(id: '1', kind: MediaTrackKind.audio),
            MediaTrack(
              id: '2',
              kind: MediaTrackKind.audio,
              title: 'Audiodescription',
            ),
            MediaTrack(id: '3', kind: MediaTrackKind.audio, language: 'qaa'),
          ],
        ),
      );
      expect(find.text('Piste 1'), findsOneWidget);
      expect(find.text('Audiodescription'), findsOneWidget);
      expect(find.text('QAA'), findsOneWidget);
    });

    testWidgets('PC : panneaux à droite, texte à 200 % sans débordement', (
      tester,
    ) async {
      final bed = ScreenTestBed();
      await pumpLivePlayer(
        tester,
        bed,
        formFactor: FormFactor.desktop,
        textScale: 2,
      );
      bed.service.emitTracks(_tracks);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Audio et sous-titres'));
      await tester.pump();
      expect(find.byType(VOptionsPanel), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Échap ferme le panneau avant le lecteur', (tester) async {
      var closes = 0;
      final bed = ScreenTestBed();
      await pumpLivePlayer(tester, bed, onClose: () => closes++);
      await tester.tap(find.bySemanticsLabel('Audio et sous-titres'));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.byType(VOptionsPanel), findsNothing);
      expect(closes, 0);
    });
  });
}
