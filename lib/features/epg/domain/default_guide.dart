import 'epg_importer.dart';

/// Guide proposé par défaut (US04, ADR 0026) : un XMLTV public, mis à jour
/// chaque jour, téléchargé seulement après l'accord de l'utilisateur.
const String defaultGuideUrl =
    'https://epgshare01.online/epgshare01/epg_ripper_ALL_SOURCES1.xml.gz';

/// Âge au-delà duquel le guide par défaut est mis à jour.
const Duration defaultGuideMaxAge = Duration(hours: 24);

/// Intervalle entre deux vérifications, app ouverte.
const Duration defaultGuideCheckInterval = Duration(hours: 1);

/// Guide par défaut : réglages et état de la dernière mise à jour, rangés
/// dans la table `settings` (une seule valeur JSON).
///
/// Le guide sert de repli : une chaîne prend d'abord le guide de sa source
/// (RG3 étendu, ADR 0026).
final class DefaultGuideStatus {
  const DefaultGuideStatus({
    this.enabled = false,
    this.url = defaultGuideUrl,
    this.mobileData = false,
    this.offered = false,
    this.etag,
    this.updatedAt,
    this.programmeCount,
    this.failure,
    this.stale = false,
  });

  static const DefaultGuideStatus initial = DefaultGuideStatus();

  /// Accord de l'utilisateur : rien n'est téléchargé sans lui.
  final bool enabled;

  /// Adresse du guide (`.xml` ou `.xml.gz`), modifiable dans Réglages.
  final String url;

  /// Mise à jour permise hors Wi-Fi (Android et iOS).
  final bool mobileData;

  /// Proposition déjà faite après l'ajout d'une source (une seule fois).
  final bool offered;

  /// `ETag` du dernier fichier importé, pour ne pas retélécharger un guide
  /// inchangé.
  final String? etag;

  /// Dernière mise à jour réussie (UTC), fichier inchangé compris.
  final DateTime? updatedAt;

  /// Programmes gardés à la dernière mise à jour réussie.
  final int? programmeCount;

  /// Échec de la dernière tentative ; `null` si elle a réussi.
  final EpgImportFailure? failure;

  /// Chaînes ajoutées depuis le dernier import (nouvelle source, nouvelle
  /// URL) : le prochain import relit le fichier même s'il n'a pas changé.
  final bool stale;

  /// Vrai si une mise à jour est due à [now].
  bool isDue(DateTime now) =>
      enabled &&
      (stale ||
          updatedAt == null ||
          now.toUtc().difference(updatedAt!.toUtc()) >= defaultGuideMaxAge);

  DefaultGuideStatus copyWith({
    bool? enabled,
    String? url,
    bool? mobileData,
    bool? offered,
    String? Function()? etag,
    DateTime? Function()? updatedAt,
    int? Function()? programmeCount,
    EpgImportFailure? Function()? failure,
    bool? stale,
  }) => DefaultGuideStatus(
    enabled: enabled ?? this.enabled,
    url: url ?? this.url,
    mobileData: mobileData ?? this.mobileData,
    offered: offered ?? this.offered,
    etag: etag == null ? this.etag : etag(),
    updatedAt: updatedAt == null ? this.updatedAt : updatedAt(),
    programmeCount: programmeCount == null
        ? this.programmeCount
        : programmeCount(),
    failure: failure == null ? this.failure : failure(),
    stale: stale ?? this.stale,
  );

  @override
  bool operator ==(Object other) =>
      other is DefaultGuideStatus &&
      other.enabled == enabled &&
      other.url == url &&
      other.mobileData == mobileData &&
      other.offered == offered &&
      other.etag == etag &&
      other.updatedAt == updatedAt &&
      other.programmeCount == programmeCount &&
      other.failure == failure &&
      other.stale == stale;

  @override
  int get hashCode => Object.hash(
    enabled,
    url,
    mobileData,
    offered,
    etag,
    updatedAt,
    programmeCount,
    failure,
    stale,
  );

  @override
  String toString() =>
      'DefaultGuideStatus(enabled: $enabled, updatedAt: $updatedAt, '
      'programmes: $programmeCount, failure: ${failure?.name}, '
      'stale: $stale)';
}

/// Lecture et écriture de [DefaultGuideStatus].
abstract interface class DefaultGuideStore {
  /// État enregistré ; [DefaultGuideStatus.initial] s'il est absent ou
  /// illisible.
  Future<DefaultGuideStatus> load();

  Future<void> save(DefaultGuideStatus status);

  /// Pays de l'appareil (code ISO 3166 en minuscules, `fr`), préféré quand
  /// plusieurs chaînes d'un guide portent le même nom (RG3 étendu).
  Future<void> saveCountry(String? country);
}

/// Issue d'un import du guide par défaut.
sealed class DefaultGuideImport {
  const DefaultGuideImport();
}

/// Le serveur répond que le fichier n'a pas changé (304) : rien à relire.
final class DefaultGuideUnchanged extends DefaultGuideImport {
  const DefaultGuideUnchanged();
}

final class DefaultGuideImported extends DefaultGuideImport {
  const DefaultGuideImported({required this.programmes, this.etag});

  /// Programmes gardés : ceux des chaînes qui n'ont pas de guide propre.
  final int programmes;

  /// `ETag` du fichier, pour la mise à jour suivante.
  final String? etag;
}

/// Vrai si la mise à jour du guide par défaut peut se faire maintenant :
/// Wi-Fi ou réseau filaire sur Android et iOS ; toujours sur PC.
typedef UnmeteredNetworkCheck = Future<bool> Function();
