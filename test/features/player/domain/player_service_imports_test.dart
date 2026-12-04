import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Tout import de paquet est refusé dans le domaine du lecteur, sauf `meta` :
/// ni Flutter, ni media_kit, ni aucun autre moteur.
final _packageImport = RegExp(
  r'''^\s*(?:import|export)\s+['"](package:[^'"]+|dart:ui[^'"]*)['"]''',
  multiLine: true,
);

void main() {
  test('PlayerService vit dans features/player/domain/ (T03)', () {
    final file = File('lib/features/player/domain/player_service.dart');
    expect(file.existsSync(), isTrue);
    expect(
      file.readAsStringSync(),
      contains('abstract interface class PlayerService'),
    );
  });

  test('le domaine du lecteur n\'importe ni media_kit ni Flutter (T03)', () {
    final files = Directory('lib/features/player/domain')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);
    final violations = [
      for (final file in files)
        for (final match in _packageImport.allMatches(file.readAsStringSync()))
          if (!match.group(1)!.startsWith('package:meta/'))
            '${file.path} : ${match.group(1)}',
    ];
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
