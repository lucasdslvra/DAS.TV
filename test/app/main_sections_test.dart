import 'package:dastv/app/main_shell.dart';
import 'package:dastv/app/router.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sections de la navigation principale selon le catalogue (US06, US07).
void main() {
  test('PC : Films et Séries apparaissent chacun avec leur catalogue', () {
    expect(availableSections(hasMovies: false), [
      MainSection.home,
      MainSection.live,
      MainSection.guide,
    ]);
    expect(availableSections(hasMovies: false, hasSeries: true), [
      MainSection.home,
      MainSection.live,
      MainSection.guide,
      MainSection.series,
    ]);
    expect(
      availableSections(hasMovies: true, hasSeries: true),
      MainSection.values,
    );
  });

  test('PC : la section ouverte reste visible pendant un rafraîchissement', () {
    expect(
      availableSections(hasMovies: false, current: MainSection.series),
      contains(MainSection.series),
    );
  });

  test('mobile : un seul onglet Vidéothèque pour Films et Séries', () {
    expect(availableSections(hasMovies: false, hasSeries: true, mobile: true), [
      MainSection.home,
      MainSection.live,
      MainSection.guide,
      MainSection.movies,
    ]);
    expect(
      availableSections(hasMovies: true, hasSeries: true, mobile: true),
      isNot(contains(MainSection.series)),
    );
  });

  test('chemins des séries', () {
    expect(MainSection.fromPath(AppRoutes.series), MainSection.series);
    expect(AppRoutes.seriesDetail(3), '/series/3');
    expect(AppRoutes.episodePlayer(3, 41), '/series/3/episodes/41/play');
  });
}
