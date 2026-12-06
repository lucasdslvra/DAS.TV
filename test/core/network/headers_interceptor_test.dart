import 'package:dastv/core/network/network_client.dart';
import 'package:dastv/core/network/network_provider.dart';
import 'package:dastv/core/utils/app_version.dart';
import 'package:dastv/features/settings/presentation/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/player/presentation/live_player_fakes.dart';
import 'local_server.dart';

const _defaults = SourceHeaders(
  userAgent: 'dastv/test',
  referer: 'http://defaut.example.test/',
);

void main() {
  late LocalServer server;

  setUp(() async {
    server = await LocalServer.start((request) async {
      request.response.write('#EXTM3U');
      await request.response.close();
    });
  });
  tearDown(() => server.close());

  Future<(String?, String?)> send({
    SourceHeaders defaults = _defaults,
    SourceHeaders? source,
  }) async {
    final client = NetworkClient(defaultHeaders: () => defaults);
    addTearDown(client.close);
    await client.getText(server.url(), headers: source);
    final headers = server.requests.last;
    return (headers.value('user-agent'), headers.value('referer'));
  }

  test('applique le User-Agent et le Referer de la source', () async {
    expect(
      await send(
        source: const SourceHeaders(
          userAgent: 'Lecteur/2.0',
          referer: 'http://portail.example.test/',
        ),
      ),
      ('Lecteur/2.0', 'http://portail.example.test/'),
    );
  });

  test(
    'se replie sur les valeurs par défaut sans en-têtes de source',
    () async {
      expect(await send(), ('dastv/test', 'http://defaut.example.test/'));
    },
  );

  test('se replie en-tête par en-tête, valeurs vides comprises', () async {
    expect(await send(source: const SourceHeaders(userAgent: 'Lecteur/2.0')), (
      'Lecteur/2.0',
      'http://defaut.example.test/',
    ));
    expect(
      await send(
        source: const SourceHeaders(
          userAgent: '  ',
          referer: 'http://portail.example.test/',
        ),
      ),
      ('dastv/test', 'http://portail.example.test/'),
    );
  });

  test('n\'envoie pas de Referer quand aucun n\'est défini', () async {
    expect(await send(defaults: const SourceHeaders(userAgent: 'dastv/test')), (
      'dastv/test',
      null,
    ));
  });

  test('lit les valeurs par défaut à chaque requête', () async {
    var defaults = _defaults;
    final client = NetworkClient(defaultHeaders: () => defaults);
    addTearDown(client.close);
    await client.getText(server.url());
    defaults = const SourceHeaders(userAgent: 'dastv/autre');
    await client.getText(server.url());
    expect(server.requests.map((h) => h.value('user-agent')), [
      'dastv/test',
      'dastv/autre',
    ]);
  });

  test(
    'par défaut, User-Agent « dastv/<version> » et pas de Referer',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(networkClientProvider).getText(server.url());
      final headers = server.requests.single;
      expect(headers.value('user-agent'), 'dastv/$appVersion');
      expect(headers.value('referer'), isNull);
    },
  );

  test('les en-têtes de la chaîne priment sur ceux de la source', () {
    const source = SourceHeaders(userAgent: 'Source/1', referer: 'http://s/');
    expect(
      source.overriddenBy(const SourceHeaders(userAgent: 'Chaine/1')),
      const SourceHeaders(userAgent: 'Chaine/1', referer: 'http://s/'),
    );
    expect(source.overriddenBy(null), source);
    expect(
      source.overriddenBy(const SourceHeaders(userAgent: '', referer: ' ')),
      source,
    );
  });

  group('Réglages › User-Agent et Referer par défaut (US15)', () {
    late FakeSettings settings;
    late ProviderContainer container;

    setUp(() {
      settings = FakeSettings();
      container = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          defaultHeadersFromSettings,
        ],
      );
      addTearDown(container.dispose);
    });

    Future<(String?, String?)> fetch({SourceHeaders? source}) async {
      await container
          .read(networkClientProvider)
          .getText(server.url(), headers: source);
      final headers = server.requests.last;
      return (headers.value('user-agent'), headers.value('referer'));
    }

    test(
      'dastv/<version> et aucun Referer tant que rien n\'est réglé',
      () async {
        expect(await fetch(), ('dastv/$appVersion', null));
      },
    );

    test('sans les valeurs des réglages : seuls les en-têtes passés '
        '(requête anonyme vers GitHub, US17)', () async {
      await container
          .read(settingsControllerProvider.notifier)
          .setHeaders(
            userAgent: 'Lecteur/2.0',
            referer: 'http://portail.example.test/',
          );
      final client = container.read(networkClientProvider);
      await client.getText(
        server.url(),
        headers: const SourceHeaders(userAgent: 'dastv/test'),
        useDefaultHeaders: false,
      );
      var headers = server.requests.last;
      expect(headers.value('user-agent'), 'dastv/test');
      expect(headers.value('referer'), isNull);
      // La requête suivante retrouve les valeurs des réglages.
      expect(await fetch(), ('Lecteur/2.0', 'http://portail.example.test/'));
      await client.getBytes(server.url(), useDefaultHeaders: false);
      headers = server.requests.last;
      expect(headers.value('referer'), isNull);
      expect(headers.value('user-agent'), isNot('Lecteur/2.0'));
    });

    test('valeurs réglées appliquées à toute source qui n\'en définit pas, '
        'dès la requête suivante', () async {
      await container
          .read(settingsControllerProvider.notifier)
          .setHeaders(
            userAgent: 'Lecteur/2.0',
            referer: 'http://portail.example.test/',
          );
      expect(await fetch(), ('Lecteur/2.0', 'http://portail.example.test/'));
      // La source garde ses propres en-têtes, en-tête par en-tête.
      expect(await fetch(source: const SourceHeaders(userAgent: 'Source/1')), (
        'Source/1',
        'http://portail.example.test/',
      ));
    });

    test('champ vidé : retour au défaut', () async {
      final controller = container.read(settingsControllerProvider.notifier);
      await controller.setHeaders(
        userAgent: 'Lecteur/2.0',
        referer: 'http://r/',
      );
      await controller.setHeaders(userAgent: '', referer: ' ');
      expect(await fetch(), ('dastv/$appVersion', null));
    });
  });
}
