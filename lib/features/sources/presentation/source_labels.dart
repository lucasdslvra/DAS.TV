import 'package:intl/intl.dart';

import '../../../core/design/widgets/v_badge.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/playlist_importer.dart';
import '../domain/refresh_policy.dart';
import '../domain/source.dart';
import '../domain/xtream_account.dart';

/// Icône d'une source (PC-03) : lien pour une playlist en ligne, fichier
/// pour un fichier local, serveur pour Xtream.
VIcons sourceIcon(Source source) => switch (source.type) {
  SourceType.xtream => VIcons.server,
  SourceType.m3u => source.isLocalFile ? VIcons.file : VIcons.link,
};

/// « M3U · 1 284 chaînes ».
String sourceSummary(AppLocalizations l10n, Source source) => [
  switch (source.type) {
    SourceType.m3u => l10n.sourceTypeM3u,
    SourceType.xtream => l10n.sourceTypeXtream,
  },
  l10n.sourceChannelCount(source.channelCount),
].join(' · ');

/// « Mise à jour il y a 3 h ».
String sourceUpdatedLabel(AppLocalizations l10n, Source source, DateTime now) {
  final updatedAt = source.updatedAt;
  if (updatedAt == null) return l10n.sourceNeverUpdated;
  final age = now.toUtc().difference(updatedAt.toUtc());
  if (age.inMinutes < 1) return l10n.sourceUpdatedJustNow;
  if (age.inHours < 1) return l10n.sourceUpdatedMinutes(age.inMinutes);
  if (age.inDays < 1) return l10n.sourceUpdatedHours(age.inHours);
  return l10n.sourceUpdatedDays(age.inDays);
}

/// Vrai si la source a été mise à jour dans les dernières 24 h : badge
/// « À jour ».
bool isSourceUpToDate(Source source, DateTime now) {
  final updatedAt = source.updatedAt;
  return updatedAt != null &&
      now.toUtc().difference(updatedAt.toUtc()) <= startupRefreshAge;
}

/// Ce qui s'est passé, en quelques mots, pour le badge d'erreur d'une
/// source. Jamais le texte d'une exception (ADR 0002).
String sourceErrorLabel(AppLocalizations l10n, PlaylistImportException error) {
  final code = error.statusCode ?? 0;
  return switch (error.failure) {
    PlaylistImportFailure.unreachable ||
    PlaylistImportFailure.cancelled => l10n.sourceErrorUnreachable,
    PlaylistImportFailure.accessDenied => l10n.sourceErrorAccessDenied(code),
    PlaylistImportFailure.notFound => l10n.sourceErrorNotFound(code),
    PlaylistImportFailure.serverError => l10n.sourceErrorServer(code),
    PlaylistImportFailure.badCertificate => l10n.sourceErrorBadCertificate,
    PlaylistImportFailure.unreadableFile => l10n.sourceErrorUnreadableFile,
    PlaylistImportFailure.notM3u => l10n.sourceErrorNotM3u,
    PlaylistImportFailure.empty => l10n.sourceErrorEmpty,
    PlaylistImportFailure.onlyVod => l10n.sourceErrorOnlyVod,
    PlaylistImportFailure.rejected => l10n.sourceErrorRejected,
    PlaylistImportFailure.notXtream => l10n.sourceErrorNotXtream,
    PlaylistImportFailure.credentialsMissing =>
      l10n.sourceErrorCredentialsMissing,
    PlaylistImportFailure.vault => l10n.sourceErrorVault,
    PlaylistImportFailure.nameTaken ||
    PlaylistImportFailure.sourceMissing ||
    PlaylistImportFailure.storage => l10n.sourceErrorStorage,
  };
}

/// Date courte de la fiche : « 2 déc. », avec l'année si ce n'est pas
/// l'année en cours (« 2 déc. 2027 »), en heure locale.
String shortDate(DateTime date, DateTime now, String locale) {
  final local = date.toLocal();
  return local.year == now.toLocal().year
      ? DateFormat.MMMd(locale).format(local)
      : DateFormat.yMMMd(locale).format(local);
}

/// Méta propres au compte Xtream (PC-03) : « 2 connexions max », et la
/// date d'expiration si elle est à plus de 7 jours (« Expire le 12 mars
/// 2027 »). Plus près, elle passe en badge ([xtreamAccountBadge]).
List<String> xtreamAccountMeta(
  AppLocalizations l10n,
  Source source,
  DateTime now,
  String locale,
) {
  if (!source.isXtream) return const [];
  final max = source.maxConnections;
  final expiresAt = source.expiresAt;
  final expiry = accountExpiry(
    expiresAt: expiresAt,
    status: source.accountStatus,
    now: now,
  );
  return [
    if (max != null && max > 0) l10n.sourceMaxConnections(max),
    if (expiry == AccountExpiry.later && expiresAt != null)
      l10n.sourceExpiresOn(shortDate(expiresAt, now, locale)),
  ];
}

/// Badge du compte Xtream, ou `null` : `warning` à moins de 7 jours de
/// l'expiration (« Expire le 2 déc. »), `danger` une fois expiré ou
/// suspendu par le fournisseur (fiche Carte source).
({String label, VBadgeTone tone})? xtreamAccountBadge(
  AppLocalizations l10n,
  Source source,
  DateTime now,
  String locale,
) {
  if (!source.isXtream) return null;
  final status = source.accountStatus;
  if (status == XtreamAccountStatus.banned ||
      status == XtreamAccountStatus.disabled) {
    return (label: l10n.sourceAccountSuspended, tone: VBadgeTone.danger);
  }
  final expiresAt = source.expiresAt;
  return switch (accountExpiry(
    expiresAt: expiresAt,
    status: status,
    now: now,
  )) {
    AccountExpiry.soon => (
      label: l10n.sourceExpiresOn(shortDate(expiresAt!, now, locale)),
      tone: VBadgeTone.warning,
    ),
    AccountExpiry.expired => (
      label: expiresAt == null
          ? l10n.sourceAccountExpired
          : l10n.sourceExpiredOn(shortDate(expiresAt, now, locale)),
      tone: VBadgeTone.danger,
    ),
    AccountExpiry.none || AccountExpiry.later => null,
  };
}
