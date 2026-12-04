import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'source_credentials.dart';

export 'source_credentials.dart';

/// Échec d'accès au coffre du système (trousseau verrouillé, service
/// libsecret absent…). Ne contient jamais de valeur stockée ni le message
/// d'origine, qui pourrait en citer une.
final class VaultException implements Exception {
  const VaultException(this.operation);

  /// `read`, `write` ou `delete`.
  final String operation;

  @override
  String toString() => 'VaultException($operation)';
}

/// Coffre des identifiants Xtream, par source (RG6) : Keychain (iOS),
/// Keystore (Android), Credential Manager (Windows), libsecret (Linux).
class SecureVault {
  SecureVault([FlutterSecureStorage? storage])
    : _storage = storage ?? defaultStorage;

  /// Stockage du système, sans sauvegarde hors de l'appareil : sur iOS,
  /// l'élément du trousseau ne suit ni iCloud ni une restauration sur un
  /// autre appareil ; sur Android, la sauvegarde de l'app est désactivée
  /// dans le manifeste.
  static const defaultStorage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  final FlutterSecureStorage _storage;

  static String _key(int sourceId) => 'source.$sourceId.credentials';

  /// Identifiants de la source, ou `null` s'il n'y en a pas (ou plus).
  Future<SourceCredentials?> read(int sourceId) async {
    final String? raw;
    try {
      raw = await _storage.read(key: _key(sourceId));
    } on Object {
      throw const VaultException('read');
    }
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return SourceCredentials(
        username: json['username'] as String,
        password: json['password'] as String,
      );
    } on Object {
      // Valeur illisible : traitée comme absente, l'utilisateur les ressaisit.
      return null;
    }
  }

  /// Enregistre (ou remplace) les identifiants de la source.
  Future<void> write(int sourceId, SourceCredentials credentials) async {
    final raw = jsonEncode({
      'username': credentials.username,
      'password': credentials.password,
    });
    try {
      await _storage.write(key: _key(sourceId), value: raw);
    } on Object {
      throw const VaultException('write');
    }
  }

  /// Supprime les identifiants de la source ; sans effet s'il n'y en a pas.
  Future<void> delete(int sourceId) async {
    try {
      await _storage.delete(key: _key(sourceId));
    } on Object {
      throw const VaultException('delete');
    }
  }
}
