import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dastv/features/epg/domain/epg_importer.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_loader.dart';
import 'package:dastv/features/sources/domain/source.dart';
import 'package:dastv/features/sources/domain/source_repository.dart';
import 'package:dastv/features/sources/domain/xtream_account.dart';
import 'package:dastv/features/sources/domain/xtream_importer.dart';

/// Sources en mémoire. Construite avec des noms : sources M3U actives,
/// sans chaîne ; avec [FakeSourceRepository.withSources] : sources données.
final class FakeSourceRepository implements SourceRepository {
  FakeSourceRepository([Iterable<String> names = const []])
    : sources = [
        for (final (index, name) in names.indexed) fakeSource(index + 1, name),
      ];

  FakeSourceRepository.withSources(Iterable<Source> sources)
    : sources = [...sources];

  final List<Source> sources;

  /// Appels reçus, dans l'ordre : `active 1 false`, `update 2`, `delete 3`.
  final List<String> calls = [];

  @override
  Future<bool> isNameTaken(String name) async =>
      sources.any((s) => s.name.toLowerCase() == name.toLowerCase());

  @override
  Future<String> availableName(String base) async {
    if (!await isNameTaken(base)) return base;
    for (var n = 2; ; n++) {
      if (!await isNameTaken('$base ($n)')) return '$base ($n)';
    }
  }

  final _changes = StreamController<void>.broadcast();

  void _changed() => _changes.add(null);

  /// Remplace les sources et prévient les flux (import, suppression de la
  /// dernière source).
  void replaceAll(Iterable<String> next) {
    sources
      ..clear()
      ..addAll([for (final (i, name) in next.indexed) fakeSource(i + 1, name)]);
    _changed();
  }

  /// Remplace une source (rafraîchissement simulé) et prévient les flux.
  void put(Source source) {
    final index = sources.indexWhere((s) => s.id == source.id);
    if (index < 0) {
      sources.add(source);
    } else {
      sources[index] = source;
    }
    _changed();
  }

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Stream<bool> watchHasSources() => _watch(() => sources.isNotEmpty);

  @override
  Stream<int> watchActiveCount() =>
      _watch(() => sources.where((s) => s.active).length);

  @override
  Stream<List<Source>> watchSources() => _watch(() => [...sources]);

  @override
  Future<Source?> find(int id) async =>
      sources.where((s) => s.id == id).firstOrNull;

  @override
  Future<void> setActive(int id, {required bool active}) async {
    calls.add('active $id $active');
    final source = await find(id);
    if (source != null) put(copySource(source, active: active));
  }

  /// Identifiants Xtream du coffre simulé, par source.
  final Map<int, String> usernames = {};

  /// Derniers changements d'identifiants reçus par [update].
  final List<SourceEdit> edits = [];

  @override
  Future<String?> xtreamUsername(int id) async => usernames[id];

  @override
  Future<void> update(int id, SourceEdit edit) async {
    calls.add('update $id');
    edits.add(edit);
    if (sources.any(
      (s) => s.id != id && s.name.toLowerCase() == edit.name.toLowerCase(),
    )) {
      throw const SourceNameTakenException();
    }
    final source = await find(id);
    if (source == null) return;
    put(
      Source(
        id: id,
        name: edit.name,
        type: source.type,
        url: edit.url,
        epgUrl: edit.epgUrl,
        userAgent: edit.userAgent,
        referer: edit.referer,
        updatedAt: source.updatedAt,
        active: source.active,
        channelCount: source.channelCount,
        accountStatus: source.accountStatus,
        expiresAt: source.expiresAt,
        maxConnections: source.maxConnections,
      ),
    );
  }

  @override
  Future<void> delete(int id) async {
    calls.add('delete $id');
    sources.removeWhere((s) => s.id == id);
    _changed();
  }
}

/// Source M3U de test, active, en ligne, mise à jour à l'instant (pas de
/// rafraîchissement au lancement) sauf [updatedAt] ou [neverUpdated].
Source fakeSource(
  int id,
  String name, {
  String? url,
  bool active = true,
  int channelCount = 0,
  DateTime? updatedAt,
  bool neverUpdated = false,
  SourceType type = SourceType.m3u,
  XtreamAccountStatus? accountStatus,
  DateTime? expiresAt,
  int? maxConnections,
  bool hasGuide = false,
  bool usesDefaultGuide = false,
  String? epgUrl,
}) => Source(
  id: id,
  name: name,
  type: type,
  url:
      url ??
      (type == SourceType.xtream
          ? 'http://fournisseur.example.test:8080'
          : 'http://playlist.example.test/$id.m3u'),
  active: active,
  channelCount: channelCount,
  hasGuide: hasGuide,
  usesDefaultGuide: usesDefaultGuide,
  epgUrl: epgUrl,
  updatedAt: neverUpdated ? null : (updatedAt ?? DateTime.now().toUtc()),
  accountStatus: accountStatus,
  expiresAt: expiresAt,
  maxConnections: maxConnections,
);

/// Copie de [source] avec quelques champs changés.
Source copySource(
  Source source, {
  bool? active,
  int? channelCount,
  DateTime? updatedAt,
  String? url,
}) => Source(
  id: source.id,
  name: source.name,
  type: source.type,
  url: url ?? source.url,
  epgUrl: source.epgUrl,
  userAgent: source.userAgent,
  referer: source.referer,
  updatedAt: updatedAt ?? source.updatedAt,
  active: active ?? source.active,
  channelCount: channelCount ?? source.channelCount,
  hasGuide: source.hasGuide,
  usesDefaultGuide: source.usesDefaultGuide,
  accountStatus: source.accountStatus,
  expiresAt: source.expiresAt,
  maxConnections: source.maxConnections,
);

final class FakeDownload implements PlaylistDownload {
  final Completer<Uint8List> completer = Completer();
  bool cancelled = false;

  @override
  Future<Uint8List> get bytes => completer.future;

  @override
  void cancel() {
    cancelled = true;
    if (!completer.isCompleted) {
      completer.completeError(
        const PlaylistImportException(PlaylistImportFailure.cancelled),
      );
    }
  }
}

final class FakeLoader implements PlaylistLoader {
  final List<(Uri, String?, String?)> requests = [];
  FakeDownload? last;
  DownloadProgressListener? onProgress;

  @override
  PlaylistDownload download(
    Uri url, {
    String? userAgent,
    String? referer,
    DownloadProgressListener? onProgress,
  }) {
    requests.add((url, userAgent, referer));
    this.onProgress = onProgress;
    return last = FakeDownload();
  }
}

final class FakeImporter implements PlaylistImporter {
  final List<M3uSourceDraft> drafts = [];
  String? untitledName;
  ImportProgressListener? onProgress;
  Completer<ImportReport>? pending;

  @override
  Future<ImportReport> importNewSource({
    required M3uSourceDraft draft,
    required Uint8List bytes,
    required String untitledName,
    ImportProgressListener? onProgress,
  }) {
    drafts.add(draft);
    this.untitledName = untitledName;
    this.onProgress = onProgress;
    return (pending = Completer()).future;
  }

  /// Rafraîchissements demandés : (id de la source, URL nouvelle).
  final List<(int, String?)> refreshes = [];

  @override
  Future<ImportReport> refreshSource({
    required int sourceId,
    required Uint8List bytes,
    required String untitledName,
    String? url,
    ImportProgressListener? onProgress,
  }) {
    refreshes.add((sourceId, url));
    this.untitledName = untitledName;
    this.onProgress = onProgress;
    return (pending = Completer()).future;
  }
}

PickedPlaylistFile pickedFile(
  String name, {
  bool unreadable = false,
  String content = '#EXTM3U\n',
}) => PickedPlaylistFile(
  name: name,
  readBytes: () async => unreadable
      ? throw const PlaylistImportException(
          PlaylistImportFailure.unreadableFile,
        )
      : Uint8List.fromList(utf8.encode(content)),
);

/// Connexions Xtream simulées : chaque appel attend que le test termine
/// [pending].
final class FakeXtreamImporter implements XtreamImporter {
  final List<XtreamSourceDraft> drafts = [];
  final List<int> refreshes = [];
  XtreamProgressListener? onProgress;
  ImportCancellation? cancellation;
  Completer<ImportReport>? pending;

  @override
  Future<ImportReport> importNewSource({
    required XtreamSourceDraft draft,
    required String untitledName,
    XtreamProgressListener? onProgress,
    ImportCancellation? cancellation,
  }) {
    drafts.add(draft);
    return _wait(onProgress, cancellation);
  }

  @override
  Future<ImportReport> refreshSource({
    required int sourceId,
    required String untitledName,
    XtreamProgressListener? onProgress,
    ImportCancellation? cancellation,
  }) {
    refreshes.add(sourceId);
    return _wait(onProgress, cancellation);
  }

  Future<ImportReport> _wait(
    XtreamProgressListener? onProgress,
    ImportCancellation? cancellation,
  ) {
    this.onProgress = onProgress;
    this.cancellation = cancellation;
    final completer = pending = Completer();
    cancellation?.onCancel(() {
      if (!completer.isCompleted) {
        completer.completeError(
          const PlaylistImportException(PlaylistImportFailure.cancelled),
        );
      }
    });
    return completer.future;
  }
}

/// Imports de guide local simulés (US04) : chaque appel attend que le test
/// termine [pending].
final class FakeEpgImporter implements EpgImporter {
  /// Imports de fichier demandés : (id de la source, chemin).
  final List<(int, String)> files = [];
  EpgProgressListener? onProgress;
  Completer<int>? pending;

  @override
  Future<int> importForSource({
    required int sourceId,
    required Uri url,
    String? userAgent,
    String? referer,
    Iterable<String> secrets = const [],
    Future<void>? cancelled,
    EpgProgressListener? onProgress,
  }) => throw UnimplementedError('guide par URL : importeur des sources');

  @override
  Future<int> importFileForSource({
    required int sourceId,
    required String path,
    EpgProgressListener? onProgress,
  }) {
    files.add((sourceId, path));
    this.onProgress = onProgress;
    return (pending = Completer()).future;
  }

  /// Imports du guide par défaut demandés : (URL, ETag envoyé).
  final List<(Uri, String?)> defaults = [];
  Future<void>? defaultCancelled;
  Completer<DefaultGuideImport>? pendingDefault;
  var clears = 0;
  var temporaryCleanups = 0;

  @override
  Future<DefaultGuideImport> importDefaultGuide({
    required Uri url,
    String? etag,
    Future<void>? cancelled,
    EpgProgressListener? onProgress,
  }) {
    defaults.add((url, etag));
    defaultCancelled = cancelled;
    this.onProgress = onProgress;
    return (pendingDefault = Completer()).future;
  }

  @override
  Future<void> clearDefaultGuide() async => clears++;

  @override
  Future<void> deleteTemporaryFiles() async => temporaryCleanups++;
}

/// Guide choisi sur l'appareil, pour les tests d'écran.
const pickedGuide = PickedGuideFile(
  name: 'guide-maison.xml',
  path: '/tmp/dastv-test/guide-maison.xml',
);
