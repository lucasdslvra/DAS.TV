import 'package:dastv/core/security/secure_vault.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

const _credentials = SourceCredentials(
  username: 'lecteur',
  password: 'motdepasse-secret',
);

/// Stockage qui échoue avec un message citant le secret, comme pourrait le
/// faire une erreur de plateforme.
class _FailingStorage extends FlutterSecureStorage {
  const _FailingStorage();

  Never _fail() => throw PlatformException(
    code: 'failure',
    message: 'cannot store motdepasse-secret',
  );

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _fail();

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _fail();

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _fail();
}

void main() {
  late SecureVault vault;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    vault = SecureVault();
  });

  test('écrit, relit et supprime les identifiants d\'une source', () async {
    expect(await vault.read(1), isNull);

    await vault.write(1, _credentials);
    expect(await vault.read(1), _credentials);

    await vault.delete(1);
    expect(await vault.read(1), isNull);
  });

  test('remplace les identifiants existants', () async {
    await vault.write(1, _credentials);
    const updated = SourceCredentials(username: 'lecteur', password: 'neuf');
    await vault.write(1, updated);
    expect(await vault.read(1), updated);
  });

  test('isole les sources entre elles', () async {
    const other = SourceCredentials(username: 'autre', password: 'autre-mdp');
    await vault.write(1, _credentials);
    await vault.write(2, other);

    await vault.delete(1);

    expect(await vault.read(1), isNull);
    expect(await vault.read(2), other);
  });

  test('supprimer des identifiants absents ne lève rien', () async {
    await vault.delete(99);
  });

  test('une valeur illisible est traitée comme absente', () async {
    FlutterSecureStorage.setMockInitialValues({
      'source.1.credentials': 'pas du json',
    });
    expect(await SecureVault().read(1), isNull);
  });

  test('stocke sous une clé par source, hors de toute base', () async {
    await vault.write(7, _credentials);
    final all = await const FlutterSecureStorage().readAll();
    expect(all.keys, ['source.7.credentials']);
  });

  test('toString ne montre ni l\'identifiant ni le mot de passe', () {
    final text = '$_credentials';
    expect(text, isNot(contains('lecteur')));
    expect(text, isNot(contains('motdepasse-secret')));
  });

  test('les erreurs du système ne citent aucun secret', () async {
    final failing = SecureVault(const _FailingStorage());
    for (final operation in <Future<void> Function()>[
      () => failing.read(1),
      () => failing.write(1, _credentials),
      () => failing.delete(1),
    ]) {
      await expectLater(
        operation(),
        throwsA(
          isA<VaultException>().having(
            (e) => e.toString(),
            'toString',
            isNot(contains('motdepasse-secret')),
          ),
        ),
      );
    }
  });
}
