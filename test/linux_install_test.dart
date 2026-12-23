@TestOn('linux')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Script d'installation du tar.gz Linux (`packaging/linux/install.sh`,
/// ADR 0022), lancé pour de vrai dans un dossier personnel temporaire.
void main() {
  late Directory temp;
  late String home;
  late String archive;

  String target() => '$home/.local/opt/dastv';
  File shortcut() => File(
    '$home/.local/share/applications/io.github.lucasdslvra.dastv.desktop',
  );

  void writeApp(String folder, String version) {
    for (final name in ['dastv', 'data/app.txt', 'lib/libapp.txt']) {
      File('$folder/$name')
        ..createSync(recursive: true)
        ..writeAsStringSync(version);
    }
  }

  ProcessResult run(String folder, [List<String> arguments = const []]) =>
      Process.runSync(
        'sh',
        ['$folder/install.sh', ...arguments],
        environment: {
          'HOME': home,
          'PATH': Platform.environment['PATH']!,
          'LANG': 'fr_FR.UTF-8',
        },
        includeParentEnvironment: false,
      );

  void expectSuccess(ProcessResult result) =>
      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');

  setUp(() {
    temp = Directory.systemTemp.createTempSync('dastv-install-');
    home = '${temp.path}/mon dossier';
    archive = '${temp.path}/dastv-9.9.9-linux-x86_64';
    Directory(home).createSync();
    writeApp(archive, 'v1');
    for (final name in ['install.sh', 'dastv.desktop', 'dastv.png']) {
      File('packaging/linux/$name').copySync('$archive/$name');
    }
  });

  tearDown(() => temp.deleteSync(recursive: true));

  test("installe l'app, le logo et le raccourci", () {
    expectSuccess(run(archive));

    expect(File('${target()}/dastv').statSync().modeString(), 'rwxr-xr-x');
    expect(File('${target()}/data/app.txt').readAsStringSync(), 'v1');
    expect(File('${target()}/dastv.png').existsSync(), isTrue);

    final lines = shortcut().readAsLinesSync();
    expect(lines.first, '[Desktop Entry]');
    expect(lines, contains('Exec="${target()}/dastv"'));
    expect(lines, contains('Icon=${target()}/dastv.png'));
    expect(lines, contains('StartupWMClass=io.github.lucasdslvra.dastv'));
    expect(lines.where((line) => line.startsWith('Exec=')), hasLength(1));
    expect(lines.join(), isNot(contains('@VERSION@')));
  });

  test('met à jour sans laisser de fichier de la version précédente', () {
    expectSuccess(run(archive));
    File('${target()}/lib/ancienne.so').createSync();
    writeApp(archive, 'v2');

    expectSuccess(run(archive));

    expect(File('${target()}/dastv').readAsStringSync(), 'v2');
    expect(File('${target()}/lib/ancienne.so').existsSync(), isFalse);
    expect(Directory('$home/.local/opt').listSync(), hasLength(1));
  });

  test("garde un dossier dastv qui ne contient pas l'app", () {
    File('${target()}/dastv.png')
      ..createSync(recursive: true)
      ..writeAsStringSync('à moi');

    expectSuccess(run(archive));

    final backup = Directory('$home/.local/opt')
        .listSync()
        .singleWhere((entry) => entry.path.contains('dastv.backup-'));
    expect(File('${backup.path}/dastv.png').readAsStringSync(), 'à moi');
    expect(File('${target()}/dastv').existsSync(), isTrue);
  });

  test('marche depuis une archive déjà extraite à sa place', () {
    Directory('$home/.local/opt').createSync(recursive: true);
    Directory(archive).renameSync(target());

    expectSuccess(run(target()));

    expect(File('${target()}/dastv').readAsStringSync(), 'v1');
    expect(shortcut().existsSync(), isTrue);
  });

  test("désinstalle l'app et le raccourci, garde les données", () {
    final data = File(
      '$home/.local/share/io.github.lucasdslvra.dastv/dastv.sqlite',
    )..createSync(recursive: true);
    expectSuccess(run(archive));

    expectSuccess(run(target(), ['--uninstall']));

    expect(Directory(target()).existsSync(), isFalse);
    expect(shortcut().existsSync(), isFalse);
    expect(data.existsSync(), isTrue);
  });

  test('archive incomplète : erreur claire, rien de modifié', () {
    expectSuccess(run(archive));
    Directory('$archive/lib').deleteSync(recursive: true);

    final result = run(archive);

    expect(result.exitCode, 1);
    expect(result.stderr, contains("extrayez toute l'archive"));
    expect(File('${target()}/dastv').readAsStringSync(), 'v1');
  });

  test('release.yml met le script, le logo et le raccourci dans le tar.gz', () {
    final workflow = File('.github/workflows/release.yml').readAsStringSync();
    for (final name in ['install.sh', 'dastv.desktop', 'dastv.png']) {
      expect(workflow, contains('packaging/linux/$name'));
    }
    expect(
      File('packaging/linux/install.sh').statSync().modeString(),
      'rwxr-xr-x',
    );
  });
}
