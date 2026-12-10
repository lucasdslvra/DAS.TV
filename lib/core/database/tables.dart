import 'package:drift/drift.dart';

/// Index de l'ordre « derniers ajoutés d'abord » des films (US06, schéma
/// v7). SQL figé : aussi créé par la migration `addVodLatestIndex`.
const String vodItemsLatestIndex =
    'CREATE INDEX vod_items_latest ON vod_items (type, ajoute_le DESC, '
    '(CASE WHEN ajoute_le IS NULL THEN 0 ELSE CAST(substr(stream_url, '
    "length(rtrim(stream_url, '0123456789.$_letters')) + 1) AS INTEGER) END) "
    'DESC, source_id, position)';

const String _letters = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';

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

/// Nature d'un contenu à la demande (RG7) : film ou épisode de série.
enum VodKind { movie, episode }

/// Films et épisodes (v1.2, US06), identifiés par source + URL de flux
/// comme les chaînes (RG2).
///
/// `stream_url` est stockée telle quelle pour M3U et sans identifiants pour
/// Xtream (`/movie/{id}.{ext}`, ADR 0002). Remplacés en bloc à chaque
/// rafraîchissement de la source : les détails, favoris et la progression
/// tiennent par la clé stable source + URL (ADR 0027).
///
/// Écarts à la spec (ADR 0027) : `genres` (genres reconnus, `,drame,`),
/// `qualite` (`uhd`, `fhd`, `hd`, `sd`), `sortie_le` (date de sortie),
/// `ajoute_le` (date d'ajout chez le fournisseur) et `position` (ordre du
/// fournisseur). Recherche sur `titre_normalise` (`LIKE`, ADR 0019), sans
/// FTS5.
@DataClassName('VodItemRow')
@TableIndex(
  name: 'vod_items_source_categorie',
  columns: {#sourceId, #categorie},
)
@TableIndex(name: 'vod_items_series', columns: {#seriesId})
// Ordre de « Ajoutés récemment » et « Tous » (`DriftVodRepository`) :
// chaque page se lit dans l'index, sans trier tout le catalogue. L'expression
// doit rester celle de `DriftVodRepository._streamNumber`.
@TableIndex.sql(vodItemsLatestIndex)
class VodItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceId =>
      integer().references(Sources, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => textEnum<VodKind>()();
  TextColumn get streamUrl => text()();
  TextColumn get titre => text()();
  TextColumn get titreNormalise => text()();
  TextColumn get affiche => text().nullable()();
  TextColumn get categorie => text().nullable()();
  IntColumn get annee => integer().nullable()();
  IntColumn get dureeS => integer().nullable()();

  /// Note sur 10.
  RealColumn get note => real().nullable()();

  /// Extension du conteneur (`mkv`, `mp4`…).
  TextColumn get extension => text().nullable()();

  /// Série de l'épisode (`series.id`, US07). Pas de clé étrangère : la
  /// colonne date du schéma v6 ; la série et ses épisodes partent ensemble
  /// à l'import (`DriftPlaylistImporter`).
  IntColumn get seriesId => integer().nullable()();
  IntColumn get saison => integer().nullable()();
  IntColumn get episode => integer().nullable()();

  /// Genres reconnus, entourés de virgules (`,drame,thriller,`).
  TextColumn get genres => text().nullable()();
  TextColumn get qualite => text().nullable()();
  DateTimeColumn get sortieLe => dateTime().nullable()();
  DateTimeColumn get ajouteLe => dateTime().nullable()();
  IntColumn get position => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {sourceId, streamUrl},
  ];
}

/// Détails d'un film ou d'un épisode, chargés à l'ouverture de la fiche
/// (`get_vod_info`, RG10) et gardés 7 jours, sur la clé stable source +
/// URL : ils survivent au rafraîchissement de la source et partent avec
/// elle.
///
/// Écarts à la spec (ADR 0027) : `duree_s`, `annee`, `note`, `fond`
/// (image de fond), `qualite` et `sortie_le`, que le catalogue ne donne pas
/// toujours.
@DataClassName('VodDetailsRow')
class VodDetails extends Table {
  IntColumn get sourceId =>
      integer().references(Sources, #id, onDelete: KeyAction.cascade)();
  TextColumn get streamUrl => text()();
  TextColumn get synopsis => text().nullable()();
  TextColumn get casting => text().nullable()();
  TextColumn get realisateur => text().nullable()();
  TextColumn get genre => text().nullable()();
  TextColumn get bandeAnnonce => text().nullable()();
  IntColumn get dureeS => integer().nullable()();
  IntColumn get annee => integer().nullable()();
  RealColumn get note => real().nullable()();
  TextColumn get fond => text().nullable()();
  TextColumn get qualite => text().nullable()();
  DateTimeColumn get sortieLe => dateTime().nullable()();
  DateTimeColumn get majLe => dateTime()();

  @override
  Set<Column> get primaryKey => {sourceId, streamUrl};
}

/// Séries (US07) : catalogue `get_series` d'un compte Xtream, ou épisodes
/// d'une playlist M3U regroupés par nom (RG8).
///
/// [idFournisseur] est stable d'un rafraîchissement à l'autre :
/// `series_id` Xtream, ou `m3u:` suivi du nom normalisé de la série. Les
/// lignes sont mises à jour en place à chaque import : leur id ne change
/// pas, les épisodes (`vod_items.series_id`) restent rattachés.
///
/// Écarts à la spec (ADR 0028) : `id_xtream`, `titre_normalise`, `fond`,
/// `annee`, `note`, `genres`, `casting`, `ajoute_le` et `position`, comme
/// pour les films.
@DataClassName('SeriesRow')
@TableIndex.sql(seriesLatestIndex)
class Series extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceId =>
      integer().references(Sources, #id, onDelete: KeyAction.cascade)();
  TextColumn get idFournisseur => text()();

  /// `series_id` Xtream : celui de la source Xtream, ou celui trouvé dans
  /// `get_series` pour une playlist M3U générée par un serveur Xtream
  /// (rapprochement par nom). `null` : pas de `get_series_info`.
  TextColumn get idXtream => text().nullable()();
  TextColumn get titre => text()();
  TextColumn get titreNormalise => text()();
  TextColumn get affiche => text().nullable()();
  TextColumn get fond => text().nullable()();
  TextColumn get categorie => text().nullable()();
  TextColumn get synopsis => text().nullable()();
  TextColumn get casting => text().nullable()();
  IntColumn get annee => integer().nullable()();

  /// Note sur 10.
  RealColumn get note => real().nullable()();

  /// Genre tel que le fournisseur l'écrit (« Drame, Aventure »).
  TextColumn get genres => text().nullable()();
  DateTimeColumn get ajouteLe => dateTime().nullable()();
  IntColumn get position => integer()();

  /// Dernier chargement de `get_series_info` (RG10), en UTC ; `null` :
  /// jamais chargé.
  DateTimeColumn get detailsMajLe => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {sourceId, idFournisseur},
  ];
}

/// Index de l'ordre « derniers ajoutés d'abord » des séries (US07, schéma
/// v8). SQL figé : aussi créé par la migration `addSeriesAndProgress`.
const String seriesLatestIndex =
    'CREATE INDEX series_latest ON series '
    '(ajoute_le DESC, source_id, position)';

/// Progression de lecture des films et épisodes (RG9, US07), sur la clé
/// stable source + URL : elle survit au rafraîchissement de la source et
/// part avec elle. Écrite toutes les 10 s et à la sortie du lecteur ; lue
/// par la rangée « Reprendre » et le choix de reprise (US08, ADR 0029).
/// L'index `maj_le` donne l'ordre de la rangée.
@DataClassName('PlaybackProgressRow')
@TableIndex(name: 'playback_progress_maj_le', columns: {#majLe})
class PlaybackProgress extends Table {
  IntColumn get sourceId =>
      integer().references(Sources, #id, onDelete: KeyAction.cascade)();
  TextColumn get streamUrl => text()();
  IntColumn get positionS => integer()();
  IntColumn get dureeS => integer().nullable()();

  /// Vu à plus de 90 % (RG9).
  BoolColumn get vu => boolean().withDefault(const Constant(false))();
  DateTimeColumn get majLe => dateTime()();

  @override
  Set<Column> get primaryKey => {sourceId, streamUrl};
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
