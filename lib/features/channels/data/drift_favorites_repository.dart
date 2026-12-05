import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/channel.dart';
import '../domain/favorites_repository.dart';

/// Favoris dans drift, sur la clé stable source + URL de flux.
final class DriftFavoritesRepository implements FavoritesRepository {
  DriftFavoritesRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<Set<ChannelKey>> watchKeys() => _db
      .select(_db.favorites)
      .watch()
      .map(
        (rows) => {
          for (final row in rows) ChannelKey(row.sourceId, row.streamUrl),
        },
      );

  @override
  Future<void> add(ChannelKey key, {required DateTime at}) => _db
      .into(_db.favorites)
      .insert(
        FavoritesCompanion.insert(
          sourceId: key.sourceId,
          streamUrl: key.streamUrl,
          ajouteLe: at.toUtc(),
        ),
        // Déjà favori : garder la date du premier ajout (ordre de l'onglet).
        mode: InsertMode.insertOrIgnore,
      );

  @override
  Future<void> remove(ChannelKey key) =>
      (_db.delete(_db.favorites)..where(
            (f) =>
                f.sourceId.equals(key.sourceId) &
                f.streamUrl.equals(key.streamUrl),
          ))
          .go();
}
