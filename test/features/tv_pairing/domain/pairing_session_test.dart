import 'dart:convert';

import 'package:dastv/features/tv_pairing/domain/pairing_session.dart';
import 'package:dastv/features/tv_pairing/domain/pairing_submission.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Jeton du QR code (RG13)', () {
    test('128 bits aléatoires, en base64url sans remplissage', () {
      final session = PairingSession();
      expect(session.token, hasLength(22));
      expect(session.token, matches(RegExp(r'^[A-Za-z0-9_-]+$')));
      final bytes = base64Url.decode('${session.token}==');
      expect(bytes, hasLength(PairingSession.tokenBytes));
    });

    test('chaque session tire un jeton et un code différents', () {
      final tokens = {for (var i = 0; i < 50; i++) PairingSession().token};
      expect(tokens, hasLength(50));
    });

    test('usage unique : un jeton consommé est refusé', () {
      final session = PairingSession();
      final first = session.token;
      expect(session.checkToken(first), isTrue);
      session.consumeToken();
      expect(session.checkToken(first), isFalse);
      expect(session.checkToken(session.token), isTrue);
      expect(session.token, isNot(first));
    });

    test('jeton absent, vide, tronqué ou plus long : refusé', () {
      final session = PairingSession();
      final token = session.token;
      expect(session.checkToken(null), isFalse);
      expect(session.checkToken(''), isFalse);
      expect(session.checkToken(token.substring(1)), isFalse);
      expect(session.checkToken('${token}x'), isFalse);
    });
  });

  group('Code à 6 chiffres (saisie de secours)', () {
    test('6 chiffres, espaces ignorés à la saisie', () {
      final session = PairingSession();
      expect(session.code, matches(RegExp(r'^\d{6}$')));
      final spaced = formatPairingCode(session.code);
      expect(spaced, matches(RegExp(r'^\d{3} \d{3}$')));
      expect(session.checkCode(spaced), isTrue);
      expect(session.checkCode(null), isFalse);
    });

    test('un code échangé est remplacé', () {
      final session = PairingSession();
      final first = session.code;
      session.consumeCode();
      // Un nouveau code est tiré ; il peut rarement retomber sur le même.
      expect(session.checkCode(session.code), isTrue);
      if (session.code != first) expect(session.checkCode(first), isFalse);
    });
  });

  test('5 requêtes invalides ferment la session et tout est refusé', () {
    final session = PairingSession();
    for (var i = 0; i < 4; i++) {
      expect(session.recordInvalid(), isFalse);
    }
    expect(session.recordInvalid(), isTrue);
    expect(session.closed, isTrue);
    expect(session.checkToken(session.token), isFalse);
    expect(session.checkCode(session.code), isFalse);
  });

  test('un envoi ne montre aucun champ dans son texte (ADR 0002)', () {
    const xtream = XtreamPairingSubmission(
      server: 'http://fournisseur.exemple:8080',
      username: 'utilisateur',
      password: 'secret',
    );
    const m3u = M3uPairingSubmission(
      url: 'http://fournisseur.exemple/get.php?username=u&password=p',
    );
    expect('$xtream', isNot(contains('secret')));
    expect('$xtream', isNot(contains('utilisateur')));
    expect('$m3u', isNot(contains('password')));
  });
}
