// Coffre sécurisé (T04) : aller-retour réel dans le coffre du système, sur
// appareil, émulateur, simulateur ou poste de bureau.
//
//   flutter test integration_test/secure_vault_test.dart -d <appareil>
//
// Keychain (iOS), Keystore (Android), Credential Manager (Windows), libsecret
// (Linux, session avec un trousseau déverrouillé).
import 'package:dastv/core/security/secure_vault.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Identifiant de source réservé au test, hors de toute base.
const _sourceId = 999999;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final vault = SecureVault();

  setUp(() => vault.delete(_sourceId));
  tearDown(() => vault.delete(_sourceId));

  testWidgets('écrit, relit, remplace et supprime des identifiants', (
    tester,
  ) async {
    const first = SourceCredentials(username: 'essai', password: 'mdp-1');
    const second = SourceCredentials(username: 'essai', password: 'mdp-2');

    expect(await vault.read(_sourceId), isNull);

    await vault.write(_sourceId, first);
    expect(await vault.read(_sourceId), first);

    await vault.write(_sourceId, second);
    expect(await vault.read(_sourceId), second);

    await vault.delete(_sourceId);
    expect(await vault.read(_sourceId), isNull);
  });
}
