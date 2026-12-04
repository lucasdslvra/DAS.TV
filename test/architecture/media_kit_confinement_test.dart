import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _mediaKitImport = RegExp(
  r'''^\s*(?:import|export)\s+['"]package:media_kit\w*/''',
  multiLine: true,
);

void main() {
  test('media_kit n\'apparaît que dans features/player/data/ (T03)', () {
    final violations = <String>[];
    var found = 0;
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.uri.path;
      if (!_mediaKitImport.hasMatch(entity.readAsStringSync())) continue;
      found++;
      if (!path.contains('lib/features/player/data/')) violations.add(path);
    }
    expect(found, greaterThan(0), reason: 'implémentation media_kit absente');
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
