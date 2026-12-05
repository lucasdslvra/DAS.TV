import 'dart:io';
import 'dart:typed_data';

/// Contenu texte d'une playlist de `test/fixtures/m3u/`.
String fixture(String name) =>
    File('test/fixtures/m3u/$name').readAsStringSync();

/// Octets bruts d'une playlist de `test/fixtures/m3u/`.
Uint8List fixtureBytes(String name) =>
    File('test/fixtures/m3u/$name').readAsBytesSync();
