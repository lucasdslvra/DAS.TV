import 'package:drift/drift.dart';

/// Type de source (RG1).
enum SourceKind { m3u, xtream }

/// Sources : playlists M3U et comptes Xtream (RG1).
///
/// Le nom est unique sans tenir compte de la casse. Pour une source Xtream,
/// [url] est l'adresse du serveur, sans identifiants : ceux-ci sont dans le
/// coffre (RG6, ADR 0002).
@DataClassName('SourceRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX sources_nom_unique ON sources (nom COLLATE NOCASE)',
)
class Sources extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nom => text()();
  TextColumn get type => textEnum<SourceKind>()();
  TextColumn get url => text()();
  TextColumn get epgUrl => text().nullable()();
  TextColumn get userAgent => text().nullable()();
  TextColumn get referer => text().nullable()();

  /// Dernier rafraîchissement réussi (RG4), en UTC.
  DateTimeColumn get majLe => dateTime().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  /// Compte Xtream (US05), relu à chaque rafraîchissement : statut
  /// (`active`, `expired`, `banned`, `disabled`, `other`), date
  /// d'expiration en UTC et nombre de connexions simultanées. `null` pour
  /// une M3U, ou si le serveur ne les donne pas.
  TextColumn get statutCompte => text().nullable()();
  DateTimeColumn get expireLe => dateTime().nullable()();
  IntColumn get connexionsMax => integer().nullable()();
}

/// Chaînes live, identifiées par source + URL de flux (RG2).
///
/// `stream_url` est stockée telle quelle pour M3U et sans identifiants pour
/// Xtream (ADR 0002). `user_agent` et `referer` viennent de `#EXTVLCOPT`.
/// Recherche sur `nom_normalise` (ADR 0016, 0019).
///
/// Guide (US04) : `cle_epg` est la clé RG3 du nom (`epgNameKey`) ;
/// `epg_channel_id` désigne la chaîne du guide rapprochée, recalculée après
/// chaque import de la playlist ou du guide de la source (ADR 0025). Pas de
/// clé étrangère : le guide est remplacé en bloc, et le rapprochement suit
/// dans la même transaction.
@DataClassName('ChannelRow')
@TableIndex(name: 'channels_tvg_id', columns: {#tvgId})
class Channels extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceId =>
      integer().references(Sources, #id, onDelete: KeyAction.cascade)();
  TextColumn get streamUrl => text()();
  TextColumn get nom => text()();
  TextColumn get nomNormalise => text()();
  TextColumn get tvgId => text().nullable()();
  TextColumn get logo => text().nullable()();
  TextColumn get groupe => text().nullable()();
  IntColumn get position => integer()();
  IntColumn get catchupJours => integer().nullable()();
  TextColumn get userAgent => text().nullable()();
  TextColumn get referer => text().nullable()();
  TextColumn get cleEpg => text().nullable()();
  IntColumn get epgChannelId => integer().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {sourceId, streamUrl},
  ];
}

/// Favoris, sur la clé stable source + URL de flux : ils survivent au
/// rafraîchissement de la source (RG4) et disparaissent avec elle.
@DataClassName('FavoriteRow')
@TableIndex(name: 'favorites_ajoute_le', columns: {#ajouteLe})
class Favorites extends Table {
  IntColumn get sourceId =>
      integer().references(Sources, #id, onDelete: KeyAction.cascade)();
  TextColumn get streamUrl => text()();
  DateTimeColumn get ajouteLe => dateTime()();

  @override
  Set<Column> get primaryKey => {sourceId, streamUrl};
}

/// Historique de lecture : une ligne par chaîne (sans doublon, US02), sur la
/// même clé stable que les favoris.
@DataClassName('HistoryRow')
@TableIndex(name: 'history_vu_le', columns: {#vuLe})
class History extends Table {
  IntColumn get sourceId =>
      integer().references(Sources, #id, onDelete: KeyAction.cascade)();
  TextColumn get streamUrl => text()();
  DateTimeColumn get vuLe => dateTime()();

  @override
  Set<Column> get primaryKey => {sourceId, streamUrl};
}

/// Chaînes d'un guide XMLTV (US05, ADR 0024).
///
/// [sourceId] désigne la source dont vient le guide (`xmltv.php` Xtream,
/// URL du guide saisie) ; `NULL` est réservé à l'EPG public du pipeline
/// (US04). Un même `tvg-id` peut ainsi exister une fois par source : le
/// guide de la source passe avant l'EPG public. Supprimé avec sa source.
@DataClassName('EpgChannelRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX epg_channels_source_tvg '
  'ON epg_channels (ifnull(source_id, 0), tvg_id)',
)
@TableIndex(name: 'epg_channels_source_cle', columns: {#sourceId, #cle})
class EpgChannels extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceId => integer().nullable().references(
    Sources,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// Attribut `id` de `<channel>`, rapproché de `channels.tvg_id`.
  TextColumn get tvgId => text()();
  TextColumn get nom => text().nullable()();
  TextColumn get logo => text().nullable()();

  /// Clé RG3 de [nom] (`epgNameKey`, US04), rapprochée de
  /// `channels.cle_epg` quand le `tvg-id` ne suffit pas.
  TextColumn get cle => text().nullable()();
}

/// Programmes d'une chaîne de guide, horaires en UTC. Seuls la veille, le
/// jour et les 2 jours suivants sont gardés (RG5).
@DataClassName('ProgrammeRow')
@TableIndex(
  name: 'programmes_chaine_debut',
  columns: {#epgChannelId, #debutUtc},
)
class Programmes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get epgChannelId =>
      integer().references(EpgChannels, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get debutUtc => dateTime()();
  DateTimeColumn get finUtc => dateTime()();
  TextColumn get titre => text()();
  TextColumn get description => text().nullable()();
  TextColumn get categorie => text().nullable()();
  TextColumn get image => text().nullable()();

  /// [titre] passé par `normalizeName`, pour la recherche (US04).
  TextColumn get titreNormalise => text().nullable()();
}

/// Réglages : une valeur JSON par clé (ADR 0003). Aucun secret ici.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get cle => text()();
  TextColumn get valeur => text()();
  DateTimeColumn get majLe => dateTime()();

  @override
  Set<Column> get primaryKey => {cle};
}
