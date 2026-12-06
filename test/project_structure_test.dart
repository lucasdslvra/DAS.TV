import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Dépendances autorisées : stack de CLAUDE.md et ADR 0004.
const _allowedDependencies = {
  'flutter',
  'flutter_localizations',
  'intl',
  'media_kit',
  'media_kit_video',
  'media_kit_libs_video',
  'flutter_riverpod',
  'drift',
  'dio',
  'go_router',
  'flutter_secure_storage',
  'xml',
  'wakelock_plus',
  'flutter_svg',
  // ADR 0004
  'material_ui',
  'file_selector',
  'url_launcher',
  'shelf',
  'network_info_plus',
  'qr_flutter',
  // T04 : dossier privé de l'app pour la base (ADR 0009)
  'path_provider',
  // US04 : guide par défaut en Wi-Fi seulement sur téléphone (ADR 0026)
  'connectivity_plus',
};

/// Outils de développement liés à la stack (tests, lints, génération drift).
const _allowedDevDependencies = {
  'flutter_test',
  'integration_test',
  'flutter_lints',
  'build_runner',
  'drift_dev',
};

const _features = [
  'onboarding',
  'sources',
  'channels',
  'player',
  'epg',
  'home',
  'search',
  'vod',
  'settings',
  'tv_pairing',
];

const _coreModules = [
  'design',
  'database',
  'network',
  'security',
  'l10n',
  'utils',
];

/// Lit les noms de paquets d'une section de premier niveau de pubspec.yaml.
Set<String> _pubspecSection(String pubspec, String section) {
  final names = <String>{};
  var inSection = false;
  for (final line in pubspec.split('\n')) {
    if (line.trim().isEmpty || line.trimLeft().startsWith('#')) continue;
    if (!line.startsWith(' ')) {
      inSection = line.trim() == '$section:';
      continue;
    }
    final match = RegExp(r'^  ([a-z0-9_]+):').firstMatch(line);
    if (inSection && match != null) names.add(match.group(1)!);
  }
  return names;
}

void main() {
  test('cible android, ios, windows et linux uniquement', () {
    for (final platform in ['android', 'ios', 'windows', 'linux']) {
      expect(Directory(platform).existsSync(), isTrue, reason: platform);
    }
    for (final platform in ['macos', 'web']) {
      expect(Directory(platform).existsSync(), isFalse, reason: platform);
    }
  });

  group('pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    test('ne déclare que des dépendances de la stack et de l\'ADR 0004', () {
      final dependencies = _pubspecSection(pubspec, 'dependencies');
      expect(dependencies, isNotEmpty);
      expect(dependencies.difference(_allowedDependencies), isEmpty);
      expect(dependencies, isNot(contains('cupertino_icons')));
    });

    test('ne déclare que des outils de développement connus', () {
      final devDependencies = _pubspecSection(pubspec, 'dev_dependencies');
      expect(devDependencies.difference(_allowedDevDependencies), isEmpty);
    });
  });

  test('respecte l\'arborescence de CLAUDE.md, avec test/ en miroir', () {
    final expected = [
      'lib/app',
      for (final module in _coreModules) 'lib/core/$module',
      for (final feature in _features)
        for (final layer in ['domain', 'data', 'presentation'])
          'lib/features/$feature/$layer',
    ];
    final missing = [
      for (final dir in expected) ...[
        if (!Directory(dir).existsSync()) dir,
        if (!Directory(dir.replaceFirst('lib/', 'test/')).existsSync())
          dir.replaceFirst('lib/', 'test/'),
      ],
      if (!Directory('test/fixtures').existsSync()) 'test/fixtures',
    ];
    expect(missing, isEmpty, reason: missing.join('\n'));
  });
}
