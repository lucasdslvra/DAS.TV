import 'dart:async';
import 'dart:typed_data';

import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/playlist_loader.dart';
import 'package:dastv/features/sources/domain/source_repository.dart';

final class FakeSourceRepository implements SourceRepository {
  FakeSourceRepository([Iterable<String> names = const []])
    : names = {for (final name in names) name.toLowerCase()};

  final Set<String> names;

  @override
  Future<bool> isNameTaken(String name) async =>
      names.contains(name.toLowerCase());

  @override
  Future<String> availableName(String base) async {
    if (!await isNameTaken(base)) return base;
    for (var n = 2; ; n++) {
      if (!await isNameTaken('$base ($n)')) return '$base ($n)';
    }
  }

  final _changes = StreamController<bool>.broadcast();

  /// Remplace les sources et prévient `watchHasSources` (import, suppression
  /// de la dernière source).
  void replaceAll(Iterable<String> next) {
    names
      ..clear()
      ..addAll(next.map((name) => name.toLowerCase()));
    _changes.add(names.isNotEmpty);
  }

  @override
  Stream<bool> watchHasSources() async* {
    yield names.isNotEmpty;
    yield* _changes.stream;
  }

  /// Toutes les sources de la doublure sont actives.
  @override
  Stream<int> watchActiveCount() async* {
    yield names.length;
    yield* _changes.stream.map((_) => names.length);
  }
}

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
}

PickedPlaylistFile pickedFile(String name, {bool unreadable = false}) =>
    PickedPlaylistFile(
      name: name,
      readBytes: () async => unreadable
          ? throw const PlaylistImportException(
              PlaylistImportFailure.unreadableFile,
            )
          : Uint8List.fromList('#EXTM3U\n'.codeUnits),
    );
