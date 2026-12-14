import 'dart:io';

import 'package:dastv/features/epg/data/xmltv_parser.dart';
import 'package:flutter_test/flutter_test.dart';

Stream<String> _chunks(String text, {int size = 37}) async* {
  // Découpé en petits morceaux : la lecture doit tenir sur un flux.
  for (var i = 0; i < text.length; i += size) {
    yield text.substring(i, i + size > text.length ? text.length : i + size);
  }
}

void main() {
  group('parseXmltvTime (spec § EPG : horaires convertis en UTC)', () {
    test('décalage positif : 20:30 à +01:00 = 19:30 UTC', () {
      expect(
        parseXmltvTime('20261127203000 +0100'),
        DateTime.utc(2026, 11, 27, 19, 30),
      );
    });

    test('décalage négatif, avec ou sans deux-points', () {
      expect(
        parseXmltvTime('20261127203000 -0430'),
        DateTime.utc(2026, 11, 28, 1),
      );
      expect(
        parseXmltvTime('20261127203000 +01:00'),
        DateTime.utc(2026, 11, 27, 19, 30),
      );
    });

    test('sans décalage : UTC ; minutes et secondes facultatives', () {
      expect(
        parseXmltvTime('20261127203000'),
        DateTime.utc(2026, 11, 27, 20, 30),
      );
      expect(
        parseXmltvTime('202611272030'),
        DateTime.utc(2026, 11, 27, 20, 30),
      );
      expect(parseXmltvTime('20261127'), DateTime.utc(2026, 11, 27));
    });

    test('changement de jour et de mois', () {
      expect(
        parseXmltvTime('20261201003000 +0100'),
        DateTime.utc(2026, 11, 30, 23, 30),
      );
    });

    test('illisible : null, sans exception', () {
      for (final value in [null, '', 'pas une date', '2026', '20261327']) {
        expect(parseXmltvTime(value), isNull, reason: '$value');
      }
    });
  });

  group('parseXmltv (lecture élément par élément)', () {
    late String guide;
    setUpAll(() {
      guide = File('test/fixtures/xmltv/guide.xml').readAsStringSync();
    });

    test('chaînes et programmes du guide fictif, horaires en UTC', () async {
      final items = await parseXmltv(_chunks(guide)).toList();
      final channels = items.whereType<XmltvChannel>().toList();
      final programmes = items.whereType<XmltvProgramme>().toList();

      expect(channels.map((c) => c.id), [
        'canalnord.fr',
        'atlas.info',
        'sans.rapport',
        'decouverte.id',
      ]);
      expect(channels.first.name, 'Canal Nord');
      expect(channels.first.logo, 'http://logos.example.test/canalnord.png');
      expect(channels[1].logo, isNull);

      final journal = programmes.first;
      expect(journal.channelId, 'canalnord.fr');
      expect(journal.title, 'Le Journal du Nord');
      expect(journal.description, 'Les nouvelles de la région.');
      expect(journal.category, 'Information');
      expect(journal.image, 'http://images.example.test/journal.jpg');
      expect(journal.start, DateTime.utc(2026, 11, 27, 19));
      expect(journal.stop, DateTime.utc(2026, 11, 27, 20));

      // Entités décodées.
      expect(programmes[1].title, 'Soirée Cinéma & Débat');
      // Horaire illisible : ignoré ; sans fin : une heure.
      expect(
        programmes.map((p) => p.title),
        isNot(contains('Horaire illisible')),
      );
      final open = programmes.firstWhere((p) => p.title == 'Sans fin annoncée');
      expect(open.stop.difference(open.start), const Duration(hours: 1));
    });

    test(
      'fichier tronqué : les éléments complets arrivent, puis une erreur',
      () async {
        final cut = guide.substring(0, guide.indexOf('Soirée Cinéma'));
        final items = <XmltvItem>[];
        Object? error;
        try {
          await for (final item in parseXmltv(_chunks(cut))) {
            items.add(item);
          }
        } on Object catch (e) {
          error = e;
        }
        expect(items.whereType<XmltvChannel>(), hasLength(4));
        expect(items.whereType<XmltvProgramme>().map((p) => p.title), [
          'Le Journal du Nord',
        ]);
        // Selon l'endroit de la coupure, le flux se termine ou lève une
        // XmlException : jamais autre chose.
        expect(error, anyOf(isNull, isA<XmltvFormatException>()));
      },
    );

    test('texte qui n\'est pas du XML : aucun élément', () async {
      final items = <XmltvItem>[];
      try {
        await for (final item in parseXmltv(
          Stream.value('<html><body>Erreur'),
        )) {
          items.add(item);
        }
      } on XmltvFormatException {
        // Accepté : l'appelant le traite comme un guide illisible.
      }
      expect(items, isEmpty);
    });
  });

  group('XmltvScanner (lecteur rapide, ADR 0034)', () {
    Future<List<XmltvItem>> parse(
      String text, {
      XmltvProgrammeFilter? keep,
      int size = 37,
    }) => parseXmltv(_chunks(text, size: size), keepProgramme: keep).toList();

    test('même résultat quelle que soit la taille des morceaux', () async {
      final guide = File('test/fixtures/xmltv/guide.xml').readAsStringSync();
      String describe(List<XmltvItem> items) => [
        for (final item in items)
          switch (item) {
            XmltvChannel(:final id, :final name, :final logo) =>
              'c|$id|$name|$logo',
            XmltvProgramme(:final channelId, :final title, :final start) =>
              'p|$channelId|$title|$start',
          },
      ].join('\n');
      final reference = describe(await parse(guide, size: guide.length));
      for (final size in [1, 2, 3, 7, 64, 1000]) {
        expect(describe(await parse(guide, size: size)), reference);
      }
    });

    test('programme refusé par le filtre : sauté, ni lu ni rendu', () async {
      final asked = <String>[];
      final items = await parse(
        '<tv><programme channel="a" start="20261127200000 +0000">'
        '<title>Gardé</title></programme>'
        // Contenu illisible : jamais analysé, puisque sauté.
        '<programme channel="b" start="20261127200000 +0000">'
        '<title><<<</title></programme></tv>',
        keep: (id, start, stop) {
          asked.add('$id $start $stop');
          return id == 'a';
        },
      );
      expect(items.cast<XmltvProgramme>().map((p) => p.title), ['Gardé']);
      // Le filtre reçoit les horaires en UTC, fin complétée d'une heure.
      expect(asked, [
        'a 2026-11-27 20:00:00.000Z 2026-11-27 21:00:00.000Z',
        'b 2026-11-27 20:00:00.000Z 2026-11-27 21:00:00.000Z',
      ]);
    });

    test('filtre consulté au fil du parcours : voit la chaîne qui précède', () {
      final kept = <String>{};
      final scanner = XmltvScanner(
        keepProgramme: (id, start, stop) => kept.contains(id),
      );
      final titles = <String>[];
      for (final item in scanner.add(
        '<tv><channel id="x"><display-name>X</display-name></channel>'
        '<programme channel="x" start="20261127200000">'
        '<title>Après la chaîne</title></programme></tv>',
      )) {
        if (item is XmltvChannel) kept.add(item.id);
        if (item is XmltvProgramme) titles.add(item.title);
      }
      scanner.close();
      expect(titles, ['Après la chaîne']);
    });

    test(
      'CDATA, entités numériques, guillemets simples, commentaires',
      () async {
        final items = await parse(
          "<?xml version='1.0'?><!-- en-tête --><tv>"
          "<channel id='canal&#46;nord'><!-- note -->"
          '<display-name>Canal &#x4E;ord &eacute;</display-name></channel>'
          '<programme channel="canal.nord" start="20261127200000 +0100">'
          '<title><![CDATA[Questions & <Réponses>]]></title>'
          '<desc>Ligne <b>grasse</b> &lt;fin&gt;</desc></programme></tv>',
        );
        final channel = items.first as XmltvChannel;
        expect(channel.id, 'canal.nord');
        // Entité inconnue de XML : laissée telle quelle.
        expect(channel.name, 'Canal Nord &eacute;');
        final programme = items.last as XmltvProgramme;
        expect(programme.title, 'Questions & <Réponses>');
        expect(programme.description, 'Ligne grasse <fin>');
      },
    );

    test('enfants directs seulement : l\'icône de la classification est '
        'ignorée', () async {
      final items = await parse(
        '<tv><programme channel="a" start="20261127200000">'
        '<title>Film</title>'
        '<rating system="CSA"><value>-12</value>'
        '<icon src="http://images.example.test/csa.png"/></rating>'
        '<credits><actor><title>Pas le titre</title></actor></credits>'
        '</programme>'
        '<programme channel="a" start="20261127210000">'
        '<title>Avec image</title>'
        '<rating><icon src="http://images.example.test/csa.png"/></rating>'
        '<icon src="http://images.example.test/film.jpg" /></programme></tv>',
      );
      final programmes = items.cast<XmltvProgramme>();
      expect(programmes.first.title, 'Film');
      expect(programmes.first.image, isNull);
      expect(programmes.last.image, 'http://images.example.test/film.jpg');
    });

    test('chaîne sans contenu et préfixe d\'espace de noms', () async {
      final items = await parse(
        '<x:tv><x:channel id="vide"/>'
        '<x:programme channel="vide" start="20261127200000">'
        '<x:title>Préfixé</x:title></x:programme></x:tv>',
      );
      expect((items.first as XmltvChannel).name, isNull);
      expect((items.last as XmltvProgramme).title, 'Préfixé');
    });

    test('racine non refermée : erreur après les éléments lus', () {
      final scanner = XmltvScanner();
      expect(
        scanner.add('<tv><channel id="a"></channel>').toList(),
        hasLength(1),
      );
      expect(scanner.close, throwsA(isA<XmltvFormatException>()));
      expect(scanner.elements, 1);
    });
  });
}
