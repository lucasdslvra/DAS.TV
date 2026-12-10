import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/security/secure_vault.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/channels/domain/stream_locator.dart';
import 'package:dastv/features/sources/data/source_stream_locator.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// US05, ADR 0002 : l'URL d'une chaîne Xtream est reconstruite à la lecture
/// avec le serveur de la source et les identifiants du coffre.
void main() {
  late AppDatabase db;
  late SecureVault vault;
  late SourceStreamLocator locator;
  late int xtream;
  late int m3u;

  Channel channel(int sourceId, String url) => Channel(
    sourceId: sourceId,
    streamUrl: url,
    name: 'Canal Nord',
    position: 0,
  );

  Future<int> addSource(String name, SourceKind kind, String url) => db
      .into(db.sources)
      .insert(SourcesCompanion.insert(nom: name, type: kind, url: url));

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    vault = SecureVault();
    locator = SourceStreamLocator(db, vault);
    xtream = await addSource(
      'Fournisseur',
      SourceKind.xtream,
      'http://fournisseur.example.test:8080/base',
    );
    m3u = await addSource(
      'Maison',
      SourceKind.m3u,
      'http://playlist.example.test/maison.m3u',
    );
    await vault.write(
      xtream,
      const SourceCredentials(username: 'lecteur42', password: 'Mdp-Secret_9'),
    );
  });
  tearDown(() => db.close());

  test('URL absolue (M3U) : lue telle quelle, sans secret', () async {
    final located = await locator.locate(
      channel(m3u, 'http://stream.example.test/live/1.ts').key,
    );
    expect(located.url.toString(), 'http://stream.example.test/live/1.ts');
    expect(located.secrets, isEmpty);
  });

  test(
    'URL Xtream : serveur, chemin de base et identifiants du coffre',
    () async {
      final located = await locator.locate(
        channel(xtream, '/live/1001.ts').key,
      );
      expect(
        located.url.toString(),
        'http://fournisseur.example.test:8080/base/live/lecteur42/Mdp-Secret_9/1001.ts',
      );
      expect(located.secrets, ['Mdp-Secret_9', 'lecteur42']);
      expect('$located', isNot(contains('Mdp-Secret_9')));
    },
  );

  test(
    'mot de passe changé : pris en compte dès la lecture suivante',
    () async {
      await vault.write(
        xtream,
        const SourceCredentials(username: 'lecteur42', password: 'Autre-Mdp_3'),
      );
      final located = await locator.locate(
        channel(xtream, '/live/1001.m3u8').key,
      );
      expect(located.url.path, '/base/live/lecteur42/Autre-Mdp_3/1001.m3u8');
    },
  );

  test('identifiants absents du coffre : credentialsMissing', () async {
    await vault.delete(xtream);
    await expectLater(
      locator.locate(channel(xtream, '/live/1001.ts').key),
      throwsA(
        isA<StreamLocateException>().having(
          (e) => e.failure,
          'failure',
          StreamLocateFailure.credentialsMissing,
        ),
      ),
    );
  });

  test('URL relative hors Xtream, ou chemin incomplet : unsupported', () async {
    for (final (sourceId, url) in [(m3u, '/live/1.ts'), (xtream, '1001.ts')]) {
      await expectLater(
        locator.locate(channel(sourceId, url).key),
        throwsA(
          isA<StreamLocateException>().having(
            (e) => e.failure,
            'failure',
            StreamLocateFailure.unsupported,
          ),
        ),
        reason: url,
      );
    }
  });
}
