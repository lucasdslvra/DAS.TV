import 'dart:io';

import 'package:dastv/core/network/image_cache_budget.dart';
import 'package:flutter_test/flutter_test.dart';

/// Cache des images plafonné (RG11) : éviction des images lues le moins
/// récemment, logos et affiches ensemble.
void main() {
  late Directory temp;
  late Directory logos;
  late Directory posters;
  late int limit;
  late DateTime now;
  late ImageCacheBudget budget;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('dastv-budget-test');
    logos = Directory('${temp.path}/logos')..createSync();
    posters = Directory('${temp.path}/posters')..createSync();
    limit = 1000;
    now = DateTime(2026, 12, 8, 12);
    budget = ImageCacheBudget(
      directories: () async => [logos, posters],
      maxBytes: () => limit,
      clock: () => now,
    );
  });
  tearDown(() => temp.deleteSync(recursive: true));

  /// Image de [bytes] octets, modifiée il y a [age].
  File image(Directory dir, String name, int bytes, Duration age) {
    final file = File('${dir.path}/$name')
      ..writeAsBytesSync(List.filled(bytes, 1));
    file.setLastModifiedSync(now.subtract(age));
    return file;
  }

  List<String> names() => [
    for (final dir in [logos, posters])
      for (final entity in dir.listSync()) entity.uri.pathSegments.last,
  ]..sort();

  test('sous la limite : rien n\'est supprimé', () async {
    image(logos, 'a', 300, const Duration(days: 3));
    image(posters, 'b', 300, const Duration(days: 2));
    await budget.added(300);
    expect(names(), ['a', 'b']);
  });

  test('au-delà : les plus anciennes partent jusqu\'à 90 % de la limite, '
      'logos et affiches ensemble', () async {
    image(logos, 'ancien-logo', 400, const Duration(days: 10));
    image(posters, 'ancienne-affiche', 300, const Duration(days: 5));
    image(posters, 'recente', 300, const Duration(days: 1));
    image(logos, 'nouvelle', 200, Duration.zero);
    // 1 200 octets pour 1 000 : il faut descendre à 900.
    await budget.added(200);
    expect(names(), ['ancienne-affiche', 'nouvelle', 'recente']);
  });

  test('une image relue passe en tête (une fois par jour)', () async {
    final old = image(logos, 'relue', 400, const Duration(days: 10));
    image(posters, 'autre', 400, const Duration(days: 5));
    await budget.touch(old);
    expect(old.lastModifiedSync(), now);
    image(posters, 'nouvelle', 300, Duration.zero);
    await budget.added(300);
    expect(names(), ['nouvelle', 'relue']);
  });

  test('limite abaissée dans les Réglages : appliquée tout de suite', () async {
    image(logos, 'a', 300, const Duration(days: 3));
    image(posters, 'b', 300, const Duration(days: 2));
    await budget.added(0);
    expect(names(), ['a', 'b']);
    limit = 400;
    await budget.enforce();
    expect(names(), ['b']);
  });

  test('écritures en cours (.part) ni comptées ni supprimées', () async {
    image(posters, 'x.part', 5000, const Duration(days: 20));
    image(posters, 'b', 300, const Duration(days: 2));
    await budget.added(300);
    expect(names(), ['b', 'x.part']);
  });
}
