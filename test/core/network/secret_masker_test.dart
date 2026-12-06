import 'package:dastv/core/network/secret_masker.dart';
import 'package:flutter_test/flutter_test.dart';

const _user = 'lecteur42';
const _pass = 'Mdp-Secret_9';

/// Aucune trace des identifiants, du chemin ni des paramètres.
void _expectClean(String masked) {
  expect(masked, isNot(contains(_user)));
  expect(masked, isNot(contains(_pass)));
  expect(masked, isNot(contains('/live/')));
  expect(masked, isNot(contains('.ts')));
}

void main() {
  group('maskUrl', () {
    test('ne garde que schéma, hôte et port', () {
      expect(
        maskUrl(Uri.parse('http://iptv.example.test:8080/a/b.m3u?x=1#f')),
        'http://iptv.example.test:8080/…',
      );
      expect(
        maskUrl(Uri.parse('https://iptv.example.test/get.php')),
        'https://iptv.example.test/…',
      );
    });

    test('retire les identifiants de l\'autorité', () {
      final masked = maskUrl(
        Uri.parse('http://$_user:$_pass@iptv.example.test:25461/playlist.m3u'),
      );
      expect(masked, 'http://iptv.example.test:25461/…');
    });

    test('garde les crochets d\'un hôte IPv6', () {
      expect(
        maskUrl(Uri.parse('http://[2001:db8::1]:8000/live/a/b/1.ts')),
        'http://[2001:db8::1]:8000/…',
      );
    });

    test('omet le port par défaut du schéma', () {
      expect(
        maskUrl(Uri.parse('https://iptv.example.test:443/a')),
        'https://iptv.example.test/…',
      );
    });

    test('sans hôte', () {
      expect(maskUrl(Uri.parse('/live/$_user/$_pass/1.ts')), '…://…');
    });
  });

  group('maskSecrets, URL M3U', () {
    test('identifiants dans les paramètres', () {
      final masked = maskSecrets(
        'Téléchargement échoué : http://iptv.example.test:8080/get.php'
        '?username=$_user&password=$_pass&type=m3u_plus&output=ts',
      );
      expect(masked, 'Téléchargement échoué : http://iptv.example.test:8080/…');
      _expectClean(masked);
    });

    test('identifiants dans le chemin', () {
      final masked = maskSecrets(
        'GET https://cdn.example.test/$_user/$_pass/playlist.m3u8 → 403',
      );
      expect(masked, 'GET https://cdn.example.test/… → 403');
      _expectClean(masked);
    });

    test(
      'identifiants dans l\'autorité, même avec un @ dans le mot de passe',
      () {
        final masked = maskSecrets(
          'open http://$_user:p@ss@iptv.example.test/list.m3u failed',
        );
        expect(masked, isNot(contains(_user)));
        expect(masked, isNot(contains('p@ss')));
        expect(masked, isNot(contains('list.m3u')));
      },
    );

    test('jeton dans un fragment ou entre guillemets', () {
      final masked = maskSecrets(
        'url="http://h.example.test/x.m3u?token=abc123", '
        "next='http://h.example.test/y#token=def456'",
      );
      expect(masked, isNot(contains('abc123')));
      expect(masked, isNot(contains('def456')));
      expect(masked, contains('url="http://h.example.test/…"'));
    });
  });

  group('maskSecrets, URL Xtream', () {
    const server = 'http://xtream.example.test:25461';

    for (final path in [
      '/live/$_user/$_pass/1234.ts',
      '/live/$_user/$_pass/1234.m3u8',
      '/movie/$_user/$_pass/5678.mkv',
      '/series/$_user/$_pass/9012.mp4',
      '/timeshift/$_user/$_pass/60/2026-12-04:20-00/1234.ts',
      '/player_api.php?username=$_user&password=$_pass',
      '/player_api.php?username=$_user&password=$_pass&action=get_live_streams',
      '/player_api.php?username=$_user&password=$_pass'
          '&action=get_short_epg&stream_id=1234',
      '/xmltv.php?username=$_user&password=$_pass',
    ]) {
      test(path.split('/')[1].split('?').first, () {
        final masked = maskSecrets('Erreur sur $server$path.');
        expect(masked, 'Erreur sur $server/….');
        _expectClean(masked);
      });
    }
  });

  group('maskSecrets, hors URL', () {
    test('paramètres sensibles écrits sans URL', () {
      final masked = maskSecrets(
        'requête refusée : username=$_user&password=$_pass&action=x',
      );
      expect(masked, 'requête refusée : username=***&password=***&action=x');
    });

    test('identifiants connus, où qu\'ils soient', () {
      final masked = maskSecrets(
        '{"user_info":{"username":"$_user","password":"$_pass"}}',
        secrets: [_user, _pass, ''],
      );
      expect(masked, '{"user_info":{"username":"***","password":"***"}}');
    });

    test('plusieurs URL dans un même texte, port par défaut omis', () {
      final masked = maskSecrets(
        'a http://h1.example.test/$_user b https://h2.example.test:8443/$_pass c',
      );
      expect(
        masked,
        'a http://h1.example.test/… b https://h2.example.test:8443/… c',
      );
    });

    test('conserve la ponctuation qui suit une URL', () {
      expect(
        maskSecrets('(voir http://h.example.test/$_user/$_pass.m3u).'),
        '(voir http://h.example.test/…).',
      );
      expect(
        maskSecrets('[http://h.example.test:81/a?password=$_pass], suite'),
        '[http://h.example.test:81/…], suite',
      );
    });

    test('conserve les chemins de fichiers locaux', () {
      const trace = '#0 main (file:///home/dev/dastv/lib/main.dart:9:3)';
      expect(maskSecrets(trace), trace);
    });

    test('laisse intact un texte sans secret', () {
      const text = 'Connexion refusée (errno = 111), port 8080';
      expect(maskSecrets(text), text);
    });
  });

  group('maskSecrets, textes longs', () {
    test('temps linéaire : 200 000 caractères sans URL en moins d\'1 s', () {
      final watch = Stopwatch()..start();
      for (final text in [
        'Bad state: ${'x' * 200000}',
        'a.b+c-' * 40000,
        'http://h.example.test/${'.' * 100000}x',
      ]) {
        maskSecrets(text);
      }
      expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
    });

    test('URL collée à une longue suite de lettres : masquée quand même', () {
      final masked = maskSecrets(
        '${'x' * 50000}http://jdupont:s3cr3t@fournisseur.example.test/1.ts',
      );
      expect(masked, isNot(contains('s3cr3t')));
      expect(masked, isNot(contains('jdupont')));
    });

    test('ponctuation finale gardée hors de l\'URL', () {
      expect(
        maskSecrets('voir http://h.example.test/live/u/p/1.ts?!). Fin'),
        'voir http://h.example.test/…?!). Fin',
      );
    });
  });
}
