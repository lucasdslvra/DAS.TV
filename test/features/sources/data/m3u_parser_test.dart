import 'package:dastv/features/sources/data/m3u_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Parseur M3U minimal (T07)', () {
    test('lit les attributs, le nom et l\'URL', () {
      final entries = parseM3u('''
#EXTM3U url-tvg="http://epg.example.test/guide.xml"
#EXTINF:-1 tvg-id="canalnord.example" tvg-name="Canal Nord" tvg-logo="http://logos.example.test/cn.png" group-title="Généralistes" catchup-days="3",Canal Nord HD
http://stream.example.test/live/1.ts
''');
      expect(entries, hasLength(1));
      final entry = entries.single;
      expect(entry.name, 'Canal Nord HD');
      expect(entry.url, 'http://stream.example.test/live/1.ts');
      expect(entry.tvgId, 'canalnord.example');
      expect(entry.logo, 'http://logos.example.test/cn.png');
      expect(entry.group, 'Généralistes');
      expect(entry.catchupDays, 3);
      expect(entry.userAgent, isNull);
      expect(entry.referer, isNull);
    });

    test('virgule dans un attribut : le titre suit la première virgule hors '
        'guillemets', () {
      final entries = parseM3u(
        '#EXTINF:-1 group-title="Info, régions",Atlas Info, édition Nord\n'
        'http://stream.example.test/2.ts\n',
      );
      expect(entries.single.group, 'Info, régions');
      expect(entries.single.name, 'Atlas Info, édition Nord');
    });

    test('#EXTGRP à défaut de group-title, #EXTVLCOPT par flux', () {
      final entries = parseM3u('''
#EXTM3U
#EXTINF:-1,Horizon Sport
#EXTGRP:Sport
#EXTVLCOPT:http-user-agent=Lecteur-Test/1.0
#EXTVLCOPT:http-referrer=http://portail.example.test/
http://stream.example.test/3.ts
#EXTINF:-1 group-title="Docs",Découverte HD
#EXTGRP:Ignoré
http://stream.example.test/4.ts
''');
      expect(entries[0].group, 'Sport');
      expect(entries[0].userAgent, 'Lecteur-Test/1.0');
      expect(entries[0].referer, 'http://portail.example.test/');
      expect(entries[1].group, 'Docs');
      expect(entries[1].userAgent, isNull, reason: 'en-têtes propres au flux');
    });

    test('BOM UTF-8 et fins de ligne CRLF', () {
      final entries = parseM3u(
        '\uFEFF#EXTM3U\r\n#EXTINF:-1,Canal Nord\r\nhttp://stream.example.test/5.ts\r\n',
      );
      expect(entries.single.name, 'Canal Nord');
      expect(entries.single.url, 'http://stream.example.test/5.ts');
    });

    test(
      'ignore une URL sans #EXTINF ; nom absent : tvg-name, jamais l\'URL',
      () {
        final entries = parseM3u('''
#EXTM3U
http://stream.example.test/orpheline.ts
#EXTINF:-1 tvg-name="Atlas Info",
http://stream.example.test/user/pass/6.ts
#EXTINF:-1,
http://stream.example.test/user/pass/7.ts
''');
        expect(entries, hasLength(2));
        expect(entries[0].name, 'Atlas Info');
        expect(entries[1].name, isEmpty);
      },
    );
  });
}
