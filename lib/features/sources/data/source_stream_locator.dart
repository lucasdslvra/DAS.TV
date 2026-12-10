import '../../../core/database/app_database.dart';
import '../../../core/security/secure_vault.dart';
import '../../../core/utils/app_log.dart';
import '../../channels/domain/channel.dart';
import '../../channels/domain/stream_locator.dart';
import '../domain/xtream_server.dart';
import 'xtream_api.dart';

/// URL de lecture selon la source de la chaîne ou du film (US05, US06,
/// ADR 0002).
///
/// Une URL absolue (M3U) est lue telle quelle. Une URL relative
/// (`/live/{id}.ts`, `/movie/{id}.mkv`, Xtream) est reconstruite au moment de la lecture :
/// serveur de la source + identifiants du coffre. Rien n'est gardé en
/// mémoire : un mot de passe changé vaut dès la chaîne suivante.
final class SourceStreamLocator implements StreamLocator {
  SourceStreamLocator(this._db, this._vault);

  final AppDatabase _db;
  final SecureVault _vault;

  @override
  Future<LocatedStream> locate(ChannelKey key) async {
    final direct = Uri.tryParse(key.streamUrl);
    if (direct != null && direct.hasScheme) return LocatedStream(direct);

    final source = await (_db.select(
      _db.sources,
    )..where((s) => s.id.equals(key.sourceId))).getSingleOrNull();
    final server = source == null || source.type != SourceKind.xtream
        ? null
        : normalizeXtreamServer(source.url);
    if (server == null) {
      throw const StreamLocateException(StreamLocateFailure.unsupported);
    }
    final SourceCredentials? credentials;
    try {
      credentials = await _vault.read(key.sourceId);
    } on VaultException catch (error) {
      AppLog.warning('Lecture : coffre inaccessible', error: error);
      throw const StreamLocateException(StreamLocateFailure.credentialsMissing);
    }
    if (credentials == null) {
      throw const StreamLocateException(StreamLocateFailure.credentialsMissing);
    }
    final url = xtreamStreamUrl(server, credentials, key.streamUrl);
    if (url == null) {
      throw const StreamLocateException(StreamLocateFailure.unsupported);
    }
    return LocatedStream(
      url,
      secrets: [credentials.password, credentials.username],
    );
  }
}
