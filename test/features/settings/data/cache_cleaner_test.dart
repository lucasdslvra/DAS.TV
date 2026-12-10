import 'dart:io';

import 'package:dastv/features/settings/data/directory_image_cache.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/design/verre_harness.dart';
import '../presentation/settings_harness.dart';

void main() {
  setUpAll(loadInter);

  group('Vider le cache des images (US15)', () {
    late Directory root;
    late Directory logos;
    late Directory posters;
    late File database;
    var cleared = 0;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('dastv_cache_');
      addTearDown(() => root.delete(recursive: true));
      logos = await Directory('${root.path}/cache/logos')
          .create(recursive: true);
      posters = Directory('${root.path}/cache/posters');
      // La base et le coffre vivent ailleurs : jamais touchés.
      database = File('${root.path}/support/dastv.sqlite');
      await database.create(recursive: true);
      await database.writeAsBytes(List.filled(4096, 1));
      await File('${logos.path}/a1').writeAsBytes(List.filled(1000, 0));
      await File('${logos.path}/b2').writeAsBytes(List.filled(2000, 0));
      await File('${logos.path}/c3.part').writeAsBytes(List.filled(500, 0));
      cleared = 0;
    });

    DirectoryImageCache cache() => DirectoryImageCache(
      directories: () async => [logos, posters],
      onCleared: () => cleared++,
    );

    test(
      'taille : somme des fichiers en cache, dossier absent compris',
      () async {
        expect(await cache().size(), 3500);
      },
    );

    test(
      'supprime les images, rend la place libérée, garde le dossier',
      () async {
        final store = cache();
        expect(await store.clear(), 3500);
        expect(await store.size(), 0);
        expect(await logos.exists(), isTrue);
        expect(logos.listSync(), isEmpty);
        expect(cleared, 1);
      },
    );

    test('sources, favoris et historique (base) intacts', () async {
      await cache().clear();
      expect(await database.length(), 4096);
    });

    testWidgets('écran : « Vider le cache » affiche la place libérée', (
      tester,
    ) async {
      final h = SettingsAppHarness();
      await h.pump(tester);
      expect(find.text('Cache des images'), findsOneWidget);
      // Taille sur la limite (RG11, PC-14).
      expect(find.text('312 Mo sur 500 Mo'), findsOneWidget);
      await tester.tap(find.text('Vider le cache'));
      await tester.pump();
      await tester.pump();
      expect(find.text('312 Mo libérés'), findsOneWidget);
      expect(h.settings.cache.clears, 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('0 Ko sur 500 Mo'), findsOneWidget);
    });

    testWidgets('mobile : la taille figure sur la ligne « Vider le cache »', (
      tester,
    ) async {
      final h = SettingsAppHarness();
      await h.pump(tester, size: settingsPhone);
      await tester.scrollUntilVisible(find.text('Vider le cache'), 200);
      expect(find.text('312 Mo'), findsOneWidget);
      expect(find.text('Cache des images'), findsNothing);
    });
  });
}
