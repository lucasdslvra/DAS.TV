import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/stream_locator.dart';
import 'package:dastv/features/player/domain/player_service.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import 'live_player_fakes.dart';
import 'live_player_harness.dart';

/// Source 2 : Xtream sans identifiants dans le coffre. Les autres : URL
/// reconstruite (ici, un préfixe de test).
final class _FakeLocator implements StreamLocator {
  @override
  Future<LocatedStream> locate(ChannelKey key) async {
    if (key.sourceId == 2) {
      throw const StreamLocateException(StreamLocateFailure.credentialsMissing);
    }
    return LocatedStream(
      Uri.parse(
        'http://fournisseur.example.test/reconstruite/'
        '${Uri.parse(key.streamUrl).pathSegments.last.split('.').first}',
      ),
    );
  }
}

/// US05 : une chaîne Xtream dont les identifiants ont disparu du coffre
/// affiche un échec clair, sans « Réessayer » ni plantage ; l'URL passée au
/// lecteur est celle du [StreamLocator].
void main() {
  setUpAll(loadInter);

  final channels = [
    testChannel(0, 'Canal Nord', sourceId: 2),
    testChannel(1, 'Atlas Info'),
  ];

  testWidgets('identifiants manquants : message, pas de « Réessayer », '
      'zapping possible', (tester) async {
    final bed = ScreenTestBed(locator: _FakeLocator());
    final container = await pumpLivePlayer(tester, bed, channels: channels);
    await tester.pump();

    final playback = container.read(livePlayerProvider).playback;
    expect(playback.status, PlaybackStatus.failed);
    expect(playback.failure?.kind, PlayerFailureKind.credentialsMissing);
    expect(bed.service.opens, isEmpty);
    expect(
      find.text(
        'Les identifiants de cette source ne sont plus sur cet appareil. '
        'Saisissez-les de nouveau dans Réglages › Sources.',
      ),
      findsOneWidget,
    );
    expect(find.text('Réessayer'), findsNothing);
    expect(tester.takeException(), isNull);

    // La chaîne suivante se lit, avec l'URL reconstruite.
    await container.read(livePlayerProvider.notifier).next();
    await tester.pump();
    expect(
      bed.service.opens.single.url.toString(),
      'http://fournisseur.example.test/reconstruite/1',
    );
    expect(
      container.read(livePlayerProvider).playback.status,
      PlaybackStatus.opening,
    );
  });
}
