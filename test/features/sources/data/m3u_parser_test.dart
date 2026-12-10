import 'package:dastv/features/sources/data/m3u_parser.dart';
import 'package:dastv/features/sources/domain/m3u_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

import 'm3u_fixtures.dart';

void main() {
  group('Parseur M3U (US01)', () {
    test('playlist valide : attributs, groupes, en-tête url-tvg', () {
      final playlist = parseM3u(fixture('valide.m3u'));

      expect(playlist.isM3u, isTrue);
      expect(playlist.ignoredCount, 0);
      expect(
        playlist.epgUrl,
        'http://epg.example.test/guide.xml',
        reason: 'première URL de la liste',
      );
      expect(playlist.entries.map((e) => e.name), [
        'Canal Nord HD',
        'Atlas Info',
        'Horizon Sport',
        'Découverte HD',
        'Méridien',
        'Atlas Info Régions',
      ]);
      expect(playlist.entries.map((e) => e.group), [
        'Généralistes',
        'Info',
        'Sport',
        'Généralistes',
        null,
        'Info',
      ]);
      final first = playlist.entries.first;
      expect(first.url, 'http://stream.example.test:8080/live/user/pass/1.ts');
      expect(first.tvgId, 'canalnord.example');
      expect(first.logo, 'http://logos.example.test/cn.png');
      expect(first.catchupDays, 3);
      expect(first.kind, PlaylistEntryKind.live);
    });

    test('#EXTVLCOPT : en-têtes propres au flux', () {
      final entries = parseM3u(fixture('valide.m3u')).entries;
      expect(entries[2].userAgent, 'Lecteur-Test/1.0');
      expect(entries[2].referer, 'http://portail.example.test/');
      expect(entries[3].userAgent, isNull, reason: 'pas hérités');
      expect(entries[3].referer, isNull);
    });

    test('#EXTGRP à défaut de group-title, ignoré sinon ; http-referer', () {
      final entries = parseM3u('''
#EXTM3U
#EXTINF:-1,Horizon Sport
#EXTGRP:Sport
#EXTVLCOPT:http-referer=http://portail.example.test/
http://stream.example.test/3.ts
#EXTINF:-1 group-title="Docs",Découverte HD
#EXTGRP:Ignoré
http://stream.example.test/4.ts
''').entries;
      expect(entries[0].group, 'Sport');
      expect(entries[0].referer, 'http://portail.example.test/');
      expect(entries[1].group, 'Docs');
    });

    test('virgule dans un attribut : le titre suit la première virgule hors '
        'guillemets', () {
      final entries = parseM3u(
        '#EXTM3U\n'
        '#EXTINF:-1 group-title="Info, régions",Atlas Info, édition Nord\n'
        'http://stream.example.test/2.ts\n',
      ).entries;
      expect(entries.single.group, 'Info, régions');
      expect(entries.single.name, 'Atlas Info, édition Nord');
    });

    test('BOM UTF-8 et fins de ligne CRLF', () {
      final raw = fixtureBytes('bom_crlf.m3u');
      expect(raw.take(3), [0xEF, 0xBB, 0xBF], reason: 'fixture avec BOM');
      final playlist = parseM3u(fixture('bom_crlf.m3u'));
      expect(playlist.isM3u, isTrue);
      expect(playlist.entries.map((e) => e.name), [
        'Atlas Info',
        'Horizon Sport',
      ]);
      expect(playlist.entries.first.url, 'http://stream.example.test/1.ts');
    });

    test('guillemets manquants ou non fermés', () {
      final playlist = parseM3u(fixture('guillemets_manquants.m3u'));
      expect(playlist.epgUrl, 'http://epg.example.test/guide.xml');
      final [canal, atlas, horizon] = playlist.entries;

      expect(canal.name, 'Canal Nord');
      expect(canal.tvgId, 'canalnord.example');
      expect(canal.group, 'Généralistes');
      expect(canal.logo, 'http://logos.example.test/cn.png?taille=2');

      expect(atlas.name, 'Atlas Info', reason: 'guillemet jamais refermé');
      expect(atlas.tvgId, 'atlas.example', reason: 'apostrophes');
      expect(atlas.group, 'Info');

      expect(horizon.name, 'Horizon Sport');
      expect(horizon.url, 'http://stream.example.test/3.ts');
    });

    test('entrée sans URL valide : ignorée et comptée ; nom de secours '
        'tvg-id, jamais l\'URL', () {
      final playlist = parseM3u(fixture('entree_sans_url.m3u'));
      expect(playlist.ignoredCount, 3);
      expect(playlist.entries.map((e) => e.url), [
        'http://stream.example.test/1.ts',
        'http://stream.example.test/2.ts',
        'http://stream.example.test/user/pass/3.ts',
      ]);
      expect(playlist.entries[0].name, 'Canal Nord');
      expect(playlist.entries[1].name, 'kids.example');
      expect(playlist.entries[2].name, isEmpty);
    });

    test('une URL sans #EXTINF est ignorée sans être comptée', () {
      final playlist = parseM3u(
        '#EXTM3U\nhttp://stream.example.test/orpheline.ts\n',
      );
      expect(playlist.entries, isEmpty);
      expect(playlist.ignoredCount, 0);
    });

    test('contenu non M3U : page HTML, texte, vide', () {
      expect(parseM3u(fixture('page.html')).isM3u, isFalse);
      expect(parseM3u('Bonjour').isM3u, isFalse);
      expect(parseM3u('').isM3u, isFalse);
    });

    test('playlist sans en-tête : reconnue par un #EXTINF en tête', () {
      final playlist = parseM3u(fixture('sans_entete.m3u'));
      expect(playlist.isM3u, isTrue);
      expect(playlist.entries.single.name, 'Atlas Info');

      final late = StringBuffer();
      for (var i = 0; i < headerlessProbeLines; i++) {
        late.writeln('ligne $i');
      }
      late.writeln('#EXTINF:-1,Atlas Info\nhttp://stream.example.test/1.ts');
      expect(parseM3u(late.toString()).isM3u, isFalse);
    });

    test('#EXTM3U ailleurs qu\'en tête ne suffit pas', () {
      final playlist = parseM3u('<html>\n#EXTM3U\n</html>');
      expect(playlist.isM3u, isFalse);
    });

    test('classe chaque entrée selon RG7', () {
      final kinds = parseM3u(fixture('mixte.m3u')).entries.map((e) => e.kind);
      expect(kinds.where((k) => k == PlaylistEntryKind.live), hasLength(3));
      expect(kinds.where((k) => k.isVod), hasLength(6));
    });

    test('lit la durée de #EXTINF quand elle est positive', () {
      final entries = parseM3u(
        '#EXTM3U\n'
        '#EXTINF:6240 group-title="VOD",Le Dernier Phare\n'
        'http://stream.example.test/a.mkv\n'
        '#EXTINF:-1,Atlas Info\n'
        'http://stream.example.test/1.ts\n',
      ).entries;
      expect(entries.first.durationSeconds, 6240);
      expect(entries.last.durationSeconds, isNull);
    });
  });
}
