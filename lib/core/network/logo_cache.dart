import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'network_client.dart';

/// Logo indisponible : URL invalide, téléchargement ou décodage en échec.
/// Ne porte pas l'URL (ADR 0002).
final class LogoUnavailable implements Exception {
  const LogoUnavailable();

  @override
  String toString() => 'LogoUnavailable';
}

/// Cache disque des logos de chaîne (spec § Règles d'implémentation :
/// « logos mis en cache disque et chargés paresseusement »).
///
/// Un fichier par URL dans [directory], nommé d'après un hachage FNV-1a de
/// l'URL (l'URL, qui peut porter des identifiants, n'apparaît pas sur le
/// disque). Téléchargement par le [NetworkClient] de l'app, au plus
/// [maxConcurrent] à la fois ; une URL en échec n'est pas redemandée avant
/// le prochain lancement. Vider le cache : Réglages (US15).
class LogoCache {
  LogoCache({
    required this._client,
    required this._directory,
    this.maxConcurrent = 6,
  });

  final NetworkClient _client;
  final Future<Directory> Function() _directory;

  /// Téléchargements simultanés au plus.
  final int maxConcurrent;

  late final Future<Directory> _folder = _directory().then(
    (dir) => dir.create(recursive: true),
  );
  final Set<String> _failed = {};
  final Queue<Completer<void>> _waiting = Queue();
  int _running = 0;

  /// Octets du logo [url], depuis le disque ou le réseau. Lève
  /// [LogoUnavailable].
  Future<Uint8List> load(String url) async {
    final uri = Uri.tryParse(url);
    if (_failed.contains(url) ||
        uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      throw const LogoUnavailable();
    }
    final file = await fileFor(url);
    if (await file.exists()) return file.readAsBytes();

    await _acquire();
    final Uint8List bytes;
    try {
      bytes = await _client.getBytes(uri);
    } on NetworkException {
      _failed.add(url);
      throw const LogoUnavailable();
    } finally {
      _release();
    }
    if (bytes.isEmpty) {
      _failed.add(url);
      throw const LogoUnavailable();
    }
    // Écriture puis renommage : un fichier à moitié écrit n'est jamais lu.
    final partial = File('${file.path}.part');
    await partial.writeAsBytes(bytes);
    await partial.rename(file.path);
    return bytes;
  }

  /// Oublie un logo illisible pour qu'il soit retéléchargé au prochain
  /// lancement, et le marque en échec pour celui-ci.
  Future<void> discard(String url) async {
    _failed.add(url);
    final file = await fileFor(url);
    if (await file.exists()) await file.delete();
  }

  /// Oublie les logos en échec, pour les redemander (cache vidé, US15).
  void forgetFailures() => _failed.clear();

  /// Fichier du cache pour [url].
  @visibleForTesting
  Future<File> fileFor(String url) async {
    final folder = await _folder;
    return File('${folder.path}${Platform.pathSeparator}${fnv1a64(url)}');
  }

  Future<void> _acquire() async {
    if (_running < maxConcurrent) {
      _running++;
      return;
    }
    final turn = Completer<void>();
    _waiting.add(turn);
    await turn.future;
  }

  void _release() {
    if (_waiting.isNotEmpty) {
      _waiting.removeFirst().complete();
    } else {
      _running--;
    }
  }
}

/// Hachage FNV-1a 64 bits de [text], en hexadécimal (16 caractères).
String fnv1a64(String text) {
  var hash = 0xcbf29ce484222325;
  for (final unit in text.codeUnits) {
    hash ^= unit;
    hash *= 0x100000001b3;
  }
  // Entiers signés sur 64 bits : chaque moitié est écrite séparément.
  String half(int value) =>
      (value & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
  return '${half(hash >> 32)}${half(hash)}';
}

/// Logo de chaîne servi par un [LogoCache] : à passer à `VChannelLogo`.
@immutable
class CachedLogoImage extends ImageProvider<CachedLogoImage> {
  const CachedLogoImage(this.url, this.cache);

  final String url;
  final LogoCache cache;

  @override
  Future<CachedLogoImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    CachedLogoImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: _decode(decode), scale: 1);

  Future<ui.Codec> _decode(ImageDecoderCallback decode) async {
    final bytes = await cache.load(url);
    try {
      return await decode(await ui.ImmutableBuffer.fromUint8List(bytes));
    } catch (_) {
      await cache.discard(url);
      throw const LogoUnavailable();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is CachedLogoImage && other.url == url && other.cache == cache;

  @override
  int get hashCode => Object.hash(url, cache);

  @override
  String toString() => 'CachedLogoImage(…)';
}
