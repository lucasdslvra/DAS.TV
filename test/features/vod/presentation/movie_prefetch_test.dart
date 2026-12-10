import 'package:dastv/features/vod/domain/vod_repository.dart';
import 'package:dastv/features/vod/presentation/vod_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../vod_fakes.dart';

final class _CountingDetails implements VodDetailsRepository {
  final List<int> asked = [];

  @override
  Future<MovieDetails?> details(Movie movie) async {
    asked.add(movie.id);
    return null;
  }
}

/// Préchargement des détails au survol, au focus et à l'appui (US06).
void main() {
  const delay = Duration(milliseconds: 40);
  late _CountingDetails details;
  late MovieDetailsPrefetcher prefetcher;

  setUp(() {
    details = _CountingDetails();
    prefetcher = MovieDetailsPrefetcher(details, delay: delay);
  });
  tearDown(() => prefetcher.dispose());

  Future<void> wait() => Future<void>.delayed(delay * 2);

  test('survol : après le délai, seulement le dernier film survolé', () async {
    prefetcher
      ..hint(testMovie(1, 'Aube', fromXtream: true))
      ..hint(testMovie(2, 'Brume', fromXtream: true));
    expect(details.asked, isEmpty);
    await wait();
    expect(details.asked, [2]);
  });

  test('appui : aussitôt', () {
    prefetcher.hint(testMovie(3, 'Cendre', fromXtream: true), now: true);
    expect(details.asked, [3]);
  });

  test('film sans get_vod_info : rien', () async {
    prefetcher.hint(testMovie(4, 'Dune'), now: true);
    prefetcher.hint(testMovie(5, 'Écume'));
    await wait();
    expect(details.asked, isEmpty);
  });
}
