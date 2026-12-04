/// Noms de chaînes fictifs de la charte (`docs/design/CHARTE.md`).
const List<String> fakeChannelNames = [
  'Canal Nord',
  'Atlas Info',
  'Découverte HD',
  'Horizon Sport',
];

/// Groupes fictifs, avec accents pour exercer la normalisation.
const List<String> fakeGroups = [
  'Généralistes',
  'Info',
  'Sport',
  'Jeunesse',
  'Documentaires',
  'Musique',
  'Régions',
  'Découverte',
];

/// Génère une playlist M3U de [count] entrées fictives (T07 : mesure de
/// l'import de 10 000 entrées ; tests).
///
/// Noms « Canal Nord 1 », « Atlas Info 2 »… et URL sous le domaine réservé
/// `example.test` (RFC 2606) : aucun nom, logo ni fournisseur réel. Une
/// entrée sur 50 porte des en-têtes `#EXTVLCOPT`, une sur 10 un
/// `catchup-days`, pour s'approcher d'une playlist réelle.
String generateFakePlaylist(int count) {
  final buffer = StringBuffer(
    '#EXTM3U url-tvg="http://epg.example.test/guide.xml"\n',
  );
  for (var i = 1; i <= count; i++) {
    final name = '${fakeChannelNames[i % fakeChannelNames.length]} $i';
    final group = fakeGroups[i % fakeGroups.length];
    buffer
      ..write('#EXTINF:-1 tvg-id="chaine$i.example" tvg-name="$name" ')
      ..write('tvg-logo="http://logos.example.test/$i.png" ')
      ..write('group-title="$group"')
      ..write(i % 10 == 0 ? ' catchup="default" catchup-days="7"' : '')
      ..write(',$name\n');
    if (i % 50 == 0) {
      buffer
        ..write('#EXTVLCOPT:http-user-agent=Lecteur-Test/1.0\n')
        ..write('#EXTVLCOPT:http-referrer=http://portail.example.test/\n');
    }
    buffer.write('http://stream.example.test:8080/live/user/pass/$i.ts\n');
  }
  return buffer.toString();
}
