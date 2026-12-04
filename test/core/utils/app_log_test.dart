import 'package:dastv/core/database/app_database.dart';
import 'package:dastv/core/network/network_exception.dart';
import 'package:dastv/core/utils/app_log.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final lines = <(LogLevel, String)>[];

  setUp(() {
    lines.clear();
    AppLog.debugSink = (level, line) => lines.add((level, line));
  });
  tearDown(() => AppLog.debugSink = null);

  test('masque les URL du message', () {
    AppLog.info(
      'Import de http://iptv.example.test:8080/get.php'
      '?username=lecteur42&password=Mdp-Secret_9',
    );
    expect(lines.single, (
      LogLevel.info,
      'Import de http://iptv.example.test:8080/…',
    ));
  });

  test('masque l\'erreur, la trace de pile et les secrets connus', () {
    AppLog.error(
      'Échec de la connexion Xtream pour lecteur42',
      error: Exception(
        'GET http://xtream.example.test/live/lecteur42/Mdp-Secret_9/1.ts',
      ),
      stackTrace: StackTrace.fromString(
        '#0 open (http://xtream.example.test/player_api.php?password=x)',
      ),
      secrets: ['lecteur42', 'Mdp-Secret_9'],
    );
    final (level, line) = lines.single;
    expect(level, LogLevel.error);
    expect(line, isNot(contains('lecteur42')));
    expect(line, isNot(contains('Mdp-Secret_9')));
    expect(line, isNot(contains('/live/')));
    expect(line, isNot(contains('player_api')));
    expect(line, contains('http://xtream.example.test/…'));
  });

  test('masque les URL citées par une erreur SQLite', () async {
    // SqliteException.toString() recopie les paramètres de la requête : ici
    // une URL de flux M3U avec identifiants (ADR 0002).
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final source = await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            nom: 'A',
            type: SourceKind.m3u,
            url: 'http://iptv.example.test/get.php?password=Mdp-Secret_9',
          ),
        );
    Future<int> insert() => db
        .into(db.channels)
        .insert(
          ChannelsCompanion.insert(
            sourceId: source,
            streamUrl: 'http://iptv.example.test/lecteur42/Mdp-Secret_9/1.ts',
            nom: 'Canal Nord',
            nomNormalise: 'canal nord',
            position: 0,
          ),
        );
    await insert();
    Object? error;
    try {
      await insert();
    } on Object catch (e) {
      error = e;
    }
    expect(error.toString(), contains('Mdp-Secret_9'));

    AppLog.error('Import interrompu', error: error);

    expect(lines.single.$2, contains('UNIQUE constraint failed'));
    expect(lines.single.$2, isNot(contains('Mdp-Secret_9')));
    expect(lines.single.$2, isNot(contains('lecteur42')));
  });

  test('journalise une NetworkException telle quelle, déjà sans URL', () {
    AppLog.warning(
      'Rafraîchissement échoué',
      error: const NetworkException(
        NetworkErrorKind.badStatus,
        statusCode: 403,
        origin: 'http://iptv.example.test/…',
      ),
    );
    expect(
      lines.single.$2,
      'Rafraîchissement échoué: '
      'NetworkException(badStatus, 403, http://iptv.example.test/…)',
    );
  });
}
