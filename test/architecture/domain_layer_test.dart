import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Paquets interdits dans `features/*/domain/` : le domaine ne dépend ni de
/// Flutter, ni de drift, ni de dio, ni du moteur de lecture.
final _forbiddenImport = RegExp(
  r'''^\s*(?:import|export)\s+['"]'''
  r'''(?:dart:ui|package:(?:flutter|flutter_\w+|material_ui|cupertino_ui|drift|drift_\w+|sqlite3\w*|dio|media_kit\w*)/)''',
  multiLine: true,
);

/// Le domaine ne doit pas non plus pointer vers `data/` ou `presentation/`.
final _forbiddenLayer = RegExp(
  r'''^\s*(?:import|export)\s+['"][^'"]*/(?:data|presentation)/''',
  multiLine: true,
);

/// Renvoie les directives d'import ou d'export interdites dans [source].
List<String> forbiddenDomainImports(String source) => [
  for (final match in _forbiddenImport.allMatches(source)) match.group(0)!,
  for (final match in _forbiddenLayer.allMatches(source)) match.group(0)!,
].map((line) => line.trim()).toList();

void main() {
  group('Détection des imports interdits', () {
    test('signale Flutter, drift, dio et media_kit', () {
      const source = '''
import 'package:flutter/foundation.dart';
import "package:material_ui/material_ui.dart";
import 'package:drift/drift.dart';
import 'package:dio/dio.dart';
export 'package:media_kit/media_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
''';
      expect(forbiddenDomainImports(source), hasLength(7));
    });

    test('signale un import vers data ou presentation', () {
      const source = '''
import '../data/m3u_parser.dart';
import 'package:dastv/features/channels/presentation/list.dart';
''';
      expect(forbiddenDomainImports(source), hasLength(2));
    });

    test('accepte Dart pur et les autres fichiers du domaine', () {
      const source = '''
import 'dart:async';
import 'package:meta/meta.dart';
import 'channel.dart';
import '../../sources/domain/source.dart';
''';
      expect(forbiddenDomainImports(source), isEmpty);
    });
  });

  test('aucun fichier de features/*/domain/ n\'importe un paquet interdit', () {
    final violations = <String>[];
    final features = Directory('lib/features');
    for (final entity in features.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final segments = entity.uri.pathSegments;
      if (!segments.contains('domain')) continue;
      for (final line in forbiddenDomainImports(entity.readAsStringSync())) {
        violations.add('${entity.path} : $line');
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
