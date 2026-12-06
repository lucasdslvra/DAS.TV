import 'dart:io';

import 'package:dastv/features/epg/data/xmltv_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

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
        expect(error, anyOf(isNull, isA<XmlException>()));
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
      } on XmlException {
        // Accepté : l'appelant le traite comme un guide illisible.
      }
      expect(items, isEmpty);
    });
  });
}
