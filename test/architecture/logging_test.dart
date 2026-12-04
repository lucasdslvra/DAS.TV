import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Écritures de journal qui contourneraient le masqueur (ADR 0002).
final _rawLogging = <String, RegExp>{
  'print': RegExp(r'(?<![\w.])print\('),
  'debugPrint': RegExp(r'\bdebugPrint\('),
  'dart:developer': RegExp(r'''['"]dart:developer['"]'''),
  'LogInterceptor': RegExp(r'\bLogInterceptor\b'),
  'stdout / stderr': RegExp(r'\bstd(out|err)\.write'),
};

void main() {
  test('tout journal passe par AppLog et son masqueur (T04)', () {
    final violations = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.uri.path;
      if (path.endsWith('.g.dart') ||
          path.contains('/l10n/generated/') ||
          path.endsWith('lib/core/utils/app_log.dart')) {
        continue;
      }
      final source = entity.readAsStringSync();
      for (final MapEntry(key: name, value: pattern) in _rawLogging.entries) {
        if (pattern.hasMatch(source)) violations.add('$path : $name');
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('dio n\'est importé que dans core/network/ (T04)', () {
    final violations = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.uri.path;
      if (path.contains('lib/core/network/')) continue;
      if (RegExp(r'''['"]package:dio/''').hasMatch(entity.readAsStringSync())) {
        violations.add(path);
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
