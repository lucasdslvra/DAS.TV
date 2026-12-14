import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'image_cache_budget.dart';
import 'network_client.dart';

/// Image indisponible : URL invalide, téléchargement ou décodage en échec.
/// Ne porte pas l'URL (ADR 0002).
final class ImageUnavailable implements Exception {
  const ImageUnavailable();

  @override
  String toString() => 'ImageUnavailable';
}

/// Cache disque d'images : logos de chaîne (spec § Règles
/// d'implémentation : « logos mis en cache disque et chargés
/// paresseusement ») et affiches des films (RG11), un dossier chacun.
///
/// Un fichier par URL dans [directory], nommé d'après un hachage FNV-1a de
/// l'URL (l'URL, qui peut porter des identifiants, n'apparaît pas sur le
/// disque). Téléchargement par le [NetworkClient] de l'app, au plus
/// [maxConcurrent] à la fois par serveur (un serveur lent ne retient pas
/// les images des autres), la plus récente demande d'abord. Une image
/// refusée par son serveur (erreur HTTP, réponse vide) n'est pas redemandée
/// avant le prochain lancement. Un serveur qui ne répond pas
/// [hostDownAfter] fois de suite est mis de côté pendant [hostDownFor] : ses
/// images échouent aussitôt, le titre s'affiche à la place. Vider le
/// cache : Réglages (US15). [budget] plafonne la place prise par tous les
/// dossiers d'images (US06).
class ImageDiskCache {
  ImageDiskCache({
    required this._client,
    required this._directory,
    this.maxConcurrent = 4,
    this.hostLimits = const {},
    this.budget,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Échecs de connexion de suite avant de mettre un serveur de côté.
  static const int hostDownAfter = 3;

  /// Durée pendant laquelle un serveur muet n'est plus interrogé.
  static const Duration hostDownFor = Duration(minutes: 10);

  /// Téléchargements prioritaires permis au-delà de la limite d'un
  /// serveur : l'image de la fiche ouverte ne patiente pas derrière les
  /// affiches de la grille quittée.
  static const int priorityExtra = 2;

  final DateTime Function() _clock;

  final NetworkClient _client;
  final Future<Directory> Function() _directory;

  /// Limite partagée du cache des images ; `null` : sans limite.
  final ImageCacheBudget? budget;

  /// Téléchargements simultanés au plus, par serveur (hôte et port). Bas :
  /// les serveurs d'images des fournisseurs IPTV bloquent souvent une
  /// adresse qui ouvre trop de connexions à la fois.
  final int maxConcurrent;

  /// Limites propres à certains hôtes (un CDN comme TMDB en supporte plus).
  final Map<String, int> hostLimits;

  late final Future<Directory> _folder = _directory().then(
    (dir) => dir.create(recursive: true),
  );
  final Set<String> _failed = {};
  final Map<String, _HostQueue> _hosts = {};

  /// Octets de l'image [url], depuis le disque ou le réseau. Lève
  /// [ImageUnavailable].
  ///
  /// [priority] : l'image passe avant celles en attente, et peut ouvrir
  /// jusqu'à [priorityExtra] connexions de plus que la limite du serveur
  /// (image de la fiche qu'on vient d'ouvrir).
  Future<Uint8List> load(String url, {bool priority = false}) async {
    final uri = Uri.tryParse(url);
    if (_failed.contains(url) ||
        uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      throw const ImageUnavailable();
    }
    final file = await fileFor(url);
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      unawaited(budget?.touch(file));
      return bytes;
    }

    final host = _hosts.putIfAbsent(uri.authority, _HostQueue.new);
    if (host.isDown(_clock())) throw const ImageUnavailable();
    final limit = hostLimits[uri.host] ?? maxConcurrent;
    await host.acquire(limit, priority: priority);
    final Uint8List bytes;
    try {
      // Mis de côté pendant l'attente : la file se vide sans appel.
      if (host.isDown(_clock())) throw const ImageUnavailable();
      bytes = await _client.getBytes(uri);
      host.answered();
    } on NetworkException catch (error) {
      if (error.kind == NetworkErrorKind.timeout ||
          error.kind == NetworkErrorKind.connection) {
        // Serveur muet : l'image sera redemandée quand il reviendra.
        host.silent(_clock());
      } else {
        host.answered();
        _failed.add(url);
      }
      throw const ImageUnavailable();
    } finally {
      host.release(limit);
    }
    if (bytes.isEmpty) {
      _failed.add(url);
      throw const ImageUnavailable();
    }
    // Écriture puis renommage : un fichier à moitié écrit n'est jamais lu.
    final partial = File('${file.path}.part');
    await partial.writeAsBytes(bytes);
    await partial.rename(file.path);
    unawaited(budget?.added(bytes.length));
    return bytes;
  }

  /// Oublie une image illisible pour qu'elle soit retéléchargée au prochain
  /// lancement, et la marque en échec pour celui-ci.
  Future<void> discard(String url) async {
    _failed.add(url);
    final file = await fileFor(url);
    if (await file.exists()) await file.delete();
  }

  /// Oublie les images et les serveurs en échec, pour les redemander
  /// (cache vidé, US15).
  void forgetFailures() {
    _failed.clear();
    for (final host in _hosts.values) {
      host.answered();
    }
  }

  /// Fichier du cache pour [url].
  @visibleForTesting
  Future<File> fileFor(String url) async {
    final folder = await _folder;
    return File('${folder.path}${Platform.pathSeparator}${fnv1a64(url)}');
  }
}

/// Téléchargements d'un serveur : en cours, et en attente.
final class _HostQueue {
  final Queue<Completer<void>> _waiting = Queue();
  final Queue<Completer<void>> _priority = Queue();
  int _running = 0;
  int _silences = 0;
  DateTime? _downUntil;

  bool isDown(DateTime now) {
    final until = _downUntil;
    return until != null && now.isBefore(until);
  }

  /// Le serveur a répondu (image ou erreur HTTP).
  void answered() {
    _silences = 0;
    _downUntil = null;
  }

  /// Ni connexion ni réponse dans les délais.
  void silent(DateTime now) {
    _silences++;
    if (_silences >= ImageDiskCache.hostDownAfter) {
      _downUntil = now.add(ImageDiskCache.hostDownFor);
    }
  }

  Future<void> acquire(int max, {bool priority = false}) async {
    final limit = priority ? max + ImageDiskCache.priorityExtra : max;
    if (_running < limit) {
      _running++;
      return;
    }
    final turn = Completer<void>();
    (priority ? _priority : _waiting).add(turn);
    await turn.future;
  }

  /// Les demandes prioritaires passent d'abord, dans l'ordre. Puis la
  /// dernière demande ordinaire : après un défilement rapide, les images à
  /// l'écran ne font pas la queue derrière celles déjà sorties de l'écran
  /// (qui seront tout de même téléchargées, pour le retour). Une demande
  /// ordinaire n'est servie que sous la limite [max].
  void release(int max) {
    if (_priority.isNotEmpty) {
      _priority.removeFirst().complete();
    } else if (_waiting.isNotEmpty && _running <= max) {
      _waiting.removeLast().complete();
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

/// Image servie par un [ImageDiskCache] : logo à passer à `VChannelLogo`,
/// affiche à passer à `VPoster`.
@immutable
///
/// [priority] : téléchargée avant les autres (image d'une fiche, voir
/// [ImageDiskCache.load]) ; n'entre pas dans l'égalité, la même image
/// n'est jamais demandée deux fois.
class CachedDiskImage extends ImageProvider<CachedDiskImage> {
  const CachedDiskImage(this.url, this.cache, {this.priority = false});

  final String url;
  final ImageDiskCache cache;
  final bool priority;

  @override
  Future<CachedDiskImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    CachedDiskImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: _decode(decode), scale: 1);

  Future<ui.Codec> _decode(ImageDecoderCallback decode) async {
    final bytes = await cache.load(url, priority: priority);
    try {
      return await decode(await ui.ImmutableBuffer.fromUint8List(bytes));
    } catch (_) {
      await cache.discard(url);
      throw const ImageUnavailable();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is CachedDiskImage && other.url == url && other.cache == cache;

  @override
  int get hashCode => Object.hash(url, cache);

  @override
  String toString() => 'CachedDiskImage(…)';
}
