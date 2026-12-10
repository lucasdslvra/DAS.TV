import 'dart:async';
import 'dart:io';

import '../utils/app_log.dart';

/// Limite du cache disque des images, partagée par les logos et les
/// affiches (RG11 : 500 Mo par défaut, réglable dans Réglages › Stockage).
///
/// La place occupée est mesurée au premier ajout, puis suivie à chaque
/// image écrite. Au-delà de la limite, les images lues le moins récemment
/// sont supprimées jusqu'à [targetRatio] de la limite (LRU : la date de
/// modification d'un fichier est avancée quand il est relu, au plus une
/// fois par [touchInterval]).
class ImageCacheBudget {
  ImageCacheBudget({
    required this._directories,
    required this._maxBytes,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Future<List<Directory>> Function() _directories;
  final int Function() _maxBytes;
  final DateTime Function() _clock;

  /// Part de la limite visée après une éviction.
  static const double targetRatio = 0.9;

  /// Une image relue n'avance sa date qu'une fois par jour : pas d'écriture
  /// disque à chaque affichage.
  static const Duration touchInterval = Duration(days: 1);

  int? _size;
  Future<void> _running = Future.value();

  /// Limite courante, en octets.
  int get limit => _maxBytes();

  /// Note [bytes] écrits, puis libère de la place si la limite est
  /// dépassée.
  Future<void> added(int bytes) => _serial(() async {
    final size = _size ??= await _measure();
    _size = size + bytes;
    await _evictIfNeeded();
  });

  /// Une image a été relue : elle passe en tête du LRU.
  Future<void> touch(File file) async {
    try {
      final now = _clock();
      final modified = await file.lastModified();
      if (now.difference(modified) >= touchInterval) {
        await file.setLastModified(now);
      }
    } on FileSystemException {
      // Supprimée entre-temps : rien à faire.
    }
  }

  /// Applique la limite tout de suite (limite abaissée dans les Réglages).
  Future<void> enforce() => _serial(() async {
    _size = await _measure();
    await _evictIfNeeded();
  });

  /// Le cache a été vidé : la place sera mesurée de nouveau.
  void reset() => _size = null;

  Future<void> _serial(Future<void> Function() task) {
    final next = _running.then((_) => task()).catchError((Object error) {
      AppLog.warning('Cache des images : limite non appliquée', error: error);
    });
    _running = next;
    return next;
  }

  Future<void> _evictIfNeeded() async {
    final limit = this.limit;
    final size = _size ?? 0;
    if (size <= limit) return;
    final files = <(File, DateTime, int)>[];
    for (final file in await _files()) {
      try {
        final stat = await file.stat();
        files.add((file, stat.modified, stat.size));
      } on FileSystemException {
        // Supprimé entre-temps.
      }
    }
    files.sort((a, b) => a.$2.compareTo(b.$2));
    var remaining = files.fold<int>(0, (sum, f) => sum + f.$3);
    final target = (limit * targetRatio).floor();
    var removed = 0;
    for (final (file, _, length) in files) {
      if (remaining <= target) break;
      try {
        await file.delete();
        remaining -= length;
        removed++;
      } on FileSystemException {
        // Fichier ouvert (Windows) : on passe au suivant.
      }
    }
    _size = remaining;
    if (removed > 0) {
      AppLog.info('Cache des images : $removed images supprimées (limite)');
    }
  }

  Future<int> _measure() async {
    var total = 0;
    for (final file in await _files()) {
      try {
        total += await file.length();
      } on FileSystemException {
        // Supprimé entre-temps.
      }
    }
    return total;
  }

  Future<List<File>> _files() async {
    final files = <File>[];
    for (final directory in await _directories()) {
      if (!await directory.exists()) continue;
      await for (final entity in directory.list(followLinks: false)) {
        // Les `.part` sont des écritures en cours.
        if (entity is File && !entity.path.endsWith('.part')) {
          files.add(entity);
        }
      }
    }
    return files;
  }
}
