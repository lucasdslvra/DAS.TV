// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'DAStv';

  @override
  String get welcomeTitle => 'Bienvenue sur DAStv';

  @override
  String get welcomeText =>
      'Ajoutez la playlist ou le compte fourni par votre opérateur pour retrouver vos chaînes et le guide des programmes.';

  @override
  String get welcomeNoContent => 'DAStv ne fournit aucun contenu.';

  @override
  String get welcomeChoiceM3u => 'Playlist M3U';

  @override
  String get welcomeChoiceM3uText =>
      'Collez l\'URL de votre playlist .m3u ou .m3u8.';

  @override
  String get welcomeChoiceFile => 'Fichier local';

  @override
  String get welcomeChoiceFileText =>
      'Importez un fichier .m3u enregistré sur cet ordinateur.';

  @override
  String get welcomePasteUrl => 'Coller une URL M3U';

  @override
  String get welcomeImportFile => 'Importer un fichier .m3u';

  @override
  String get navMain => 'Navigation principale';

  @override
  String get navHome => 'Accueil';

  @override
  String get navLive => 'Direct';

  @override
  String get navGuide => 'Guide';

  @override
  String get navMovies => 'Films';

  @override
  String get navSeries => 'Séries';

  @override
  String get navLibrary => 'Vidéothèque';

  @override
  String get actionSearch => 'Rechercher';

  @override
  String get actionSettings => 'Réglages';

  @override
  String get actionAddFavorite => 'Ajouter aux favoris';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionClosePlayer => 'Fermer le lecteur';

  @override
  String get bootOpenGallery => 'Galerie de composants';

  @override
  String get galleryTitle => 'Galerie Verre';

  @override
  String get galleryThemeDark => 'Sombre';

  @override
  String get galleryThemeLight => 'Clair';

  @override
  String get galleryTextLarge => 'Texte 200 %';

  @override
  String get galleryFormAuto => 'Auto';

  @override
  String get galleryFormMobile => 'Mobile';

  @override
  String get galleryFormDesktop => 'PC';

  @override
  String get galleryFormTv => 'TV';

  @override
  String get gallerySectionColors => 'Couleurs';

  @override
  String get gallerySectionTypography => 'Typographie';

  @override
  String get gallerySectionButton => 'Bouton';

  @override
  String get gallerySectionIconButton => 'Bouton icône';

  @override
  String get gallerySectionNavPill => 'Navigation PC';

  @override
  String get gallerySectionTabBar => 'Barre d\'onglets';

  @override
  String get gallerySectionIcons => 'Icônes';

  @override
  String get galleryVariants => 'Variantes';

  @override
  String get gallerySizes => 'Tailles';

  @override
  String get galleryStates => 'États';

  @override
  String get galleryStateFocused => 'Focalisé';

  @override
  String get galleryStateDisabled => 'Désactivé';

  @override
  String get gallerySampleWatch => 'Regarder';

  @override
  String get gallerySampleFromStart => 'Depuis le début';

  @override
  String get gallerySampleCancel => 'Annuler';

  @override
  String get gallerySampleDeleteSource => 'Supprimer la source';

  @override
  String get gallerySampleUseXtream => 'Utiliser un compte Xtream';

  @override
  String get gallerySampleAddSource => 'Ajouter une source';

  @override
  String get gallerySampleTypography =>
      'Une équipe de guides prépare l\'ascension.';

  @override
  String get bootOpenPlayer => 'Prototype de lecture';

  @override
  String get playerProtoTitle => 'Prototype de lecture';

  @override
  String get playerProtoStreamHttps => 'HLS en HTTPS';

  @override
  String get playerProtoStreamHttp => 'HLS en HTTP en clair';

  @override
  String get playerProtoPlay => 'Lecture';

  @override
  String get playerProtoStop => 'Arrêt';

  @override
  String get playerProtoForward => 'Avancer de 30 s';

  @override
  String playerProtoStatus(String status) {
    return 'État : $status';
  }

  @override
  String playerProtoPosition(String position) {
    return 'Position : $position';
  }

  @override
  String get playerStatusIdle => 'arrêté';

  @override
  String get playerStatusOpening => 'ouverture';

  @override
  String get playerStatusBuffering => 'mise en mémoire tampon';

  @override
  String get playerStatusPlaying => 'lecture';

  @override
  String get playerStatusPaused => 'pause';

  @override
  String playerStatusReconnecting(int attempt, int total) {
    return 'reconnexion, tentative $attempt sur $total';
  }

  @override
  String get playerStatusEnded => 'terminé';

  @override
  String get playerStatusFailed => 'échec';

  @override
  String get playerFailureNetwork =>
      'Connexion perdue. Vérifiez votre réseau ou réessayez.';

  @override
  String get playerFailureUnsupported =>
      'Ce format de flux n\'est pas pris en charge.';

  @override
  String get playerFailureUnknown => 'La lecture a échoué.';

  @override
  String get bootOpenImport => 'Prototype d\'import';

  @override
  String get importProtoTitle => 'Prototype d\'import';

  @override
  String get importProtoHint =>
      'Importe une playlist générée de noms fictifs dans une base temporaire, supprimée après l\'essai. Mesurez les images par seconde dans DevTools, en mode profile.';

  @override
  String importProtoRun(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Importer $countString entrées';
  }

  @override
  String importProtoProgress(int inserted, int total) {
    final intl.NumberFormat insertedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String insertedString = insertedNumberFormat.format(inserted);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$insertedString chaînes insérées sur $totalString';
  }

  @override
  String importProtoCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString chaînes importées';
  }

  @override
  String importProtoParse(int ms) {
    final intl.NumberFormat msNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String msString = msNumberFormat.format(ms);

    return 'Parsing dans un isolate : $msString ms';
  }

  @override
  String importProtoInsert(int ms) {
    final intl.NumberFormat msNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String msString = msNumberFormat.format(ms);

    return 'Insertion par lots de 500 : $msString ms';
  }

  @override
  String importProtoTotal(int ms) {
    final intl.NumberFormat msNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String msString = msNumberFormat.format(ms);

    return 'Total : $msString ms';
  }

  @override
  String get importProtoFailed =>
      'L\'import a échoué. Le détail est dans le journal de l\'app.';

  @override
  String get actionAddSource => 'Ajouter une source';

  @override
  String get actionBack => 'Retour';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get addSourceTitle => 'Ajouter une source';

  @override
  String get addSourceMobileTitle => 'Nouvelle source';

  @override
  String get addSourceSubmit => 'Ajouter';

  @override
  String get addSourceHeading => 'Votre source';

  @override
  String get addSourceIntro => 'Votre playlist reste sur cet appareil.';

  @override
  String get addSourceType => 'Type de source';

  @override
  String get addSourceTypeM3u => 'Playlist M3U';

  @override
  String get addSourceTypeFile => 'Fichier local';

  @override
  String get addSourceName => 'Nom de la source';

  @override
  String get addSourceNameHint =>
      'Doit être unique. Visible dans la liste des sources.';

  @override
  String get addSourceUrl => 'URL de la playlist';

  @override
  String get addSourceFile => 'Fichier de la playlist';

  @override
  String get addSourceChooseFile => 'Choisir un fichier';

  @override
  String get addSourceChangeFile => 'Changer de fichier';

  @override
  String get addSourceNoFile => 'Fichier .m3u ou .m3u8';

  @override
  String get addSourceEpg => 'Guide des programmes (facultatif)';

  @override
  String get addSourceEpgPlaceholder => 'Détecté depuis la playlist';

  @override
  String get addSourceEpgHint =>
      'L\'URL url-tvg de la playlist est proposée automatiquement.';

  @override
  String get addSourceAdvanced => 'Options avancées';

  @override
  String get addSourceAdvancedDetail => 'User-Agent, Referer';

  @override
  String get addSourceUserAgent => 'User-Agent';

  @override
  String get addSourceReferer => 'Referer';

  @override
  String get addSourceHeadersHint =>
      'Envoyés au fournisseur pour la playlist et ses chaînes. Laissez vide pour utiliser les réglages.';

  @override
  String get importProgressLabel => 'Import de la playlist';

  @override
  String get importDownloading => 'Téléchargement de la playlist…';

  @override
  String importDownloaded(String size) {
    return '$size Mo reçus';
  }

  @override
  String get importReading => 'Lecture du fichier…';

  @override
  String get importAnalysing => 'Analyse de la playlist…';

  @override
  String get importSaving => 'Enregistrement des chaînes…';

  @override
  String importInserting(int inserted, int total) {
    final intl.NumberFormat insertedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String insertedString = insertedNumberFormat.format(inserted);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$insertedString chaînes sur $totalString';
  }

  @override
  String importDoneChannels(String name, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString chaînes importées',
      one: '1 chaîne importée',
    );
    return '$name : $_temp0';
  }

  @override
  String importDoneSkipped(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entrées ignorées',
      one: '1 entrée ignorée',
    );
    return '$_temp0';
  }

  @override
  String channelUntitled(String n) {
    return 'Chaîne $n';
  }

  @override
  String get errorUrlInvalid =>
      'Saisissez une adresse qui commence par http:// ou https://.';

  @override
  String get errorFileMissing => 'Choisissez un fichier .m3u ou .m3u8.';

  @override
  String get errorNameTaken =>
      'Ce nom est déjà utilisé. Choisissez-en un autre.';

  @override
  String get errorUnreachable =>
      'Impossible de joindre le serveur. Vérifiez l\'URL ou réessayez.';

  @override
  String errorAccessDenied(int code) {
    return 'Le serveur refuse l\'accès à la playlist (code $code). Vérifiez l\'URL fournie par votre opérateur.';
  }

  @override
  String errorNotFound(int code) {
    return 'Playlist introuvable (code $code). Vérifiez l\'URL fournie par votre opérateur.';
  }

  @override
  String errorServer(int code) {
    return 'Le serveur a répondu par une erreur (code $code). Réessayez plus tard.';
  }

  @override
  String get errorBadCertificate =>
      'Le certificat du serveur est refusé. Vérifiez l\'adresse.';

  @override
  String get errorUnreadableFile =>
      'Impossible de lire ce fichier. Choisissez-en un autre.';

  @override
  String get errorNotM3uUrl =>
      'Ce fichier n\'est pas une playlist M3U (pas d\'en-tête #EXTM3U). Vérifiez l\'URL fournie par votre opérateur.';

  @override
  String get errorNotM3uFile =>
      'Ce fichier n\'est pas une playlist M3U (pas d\'en-tête #EXTM3U). Vérifiez le fichier choisi.';

  @override
  String get errorEmpty => 'Cette playlist ne contient aucune chaîne.';

  @override
  String get errorStorage => 'L\'import a échoué. Réessayez.';

  @override
  String channelsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString chaînes',
      one: '1 chaîne',
      zero: 'Aucune chaîne',
    );
    return '$_temp0';
  }

  @override
  String get channelsAll => 'Toutes';

  @override
  String get channelsUngrouped => 'Sans groupe';

  @override
  String get channelsGroups => 'Groupes de chaînes';

  @override
  String get channelsEmpty => 'Aucune chaîne pour l\'instant.';

  @override
  String get gallerySectionChips => 'Chips et contrôle segmenté';

  @override
  String get gallerySectionField => 'Champ';

  @override
  String get gallerySectionProgress => 'Progression';

  @override
  String get gallerySectionToast => 'Toast';

  @override
  String get gallerySectionChannelLogo => 'Logo de chaîne';

  @override
  String get gallerySectionChannelRow => 'Ligne de chaîne';

  @override
  String get gallerySectionMobileHeader => 'En-tête mobile';

  @override
  String get gallerySampleProgram => 'Journal du soir';

  @override
  String get gallerySampleSource => 'Maison';

  @override
  String get actionPlay => 'Lecture';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get actionFullscreen => 'Plein écran';

  @override
  String get actionExitFullscreen => 'Quitter le plein écran';

  @override
  String get actionMute => 'Couper le son';

  @override
  String get actionUnmute => 'Rétablir le son';

  @override
  String get playerAudioAndSubtitles => 'Audio et sous-titres';

  @override
  String get playerChannelsTitle => 'Chaînes';

  @override
  String get playerTvListHint => 'OK : regarder · → : fermer la liste';

  @override
  String get playerTvSeekHint => '← → : ±10 s · maintenir pour aller plus vite';

  @override
  String get playerAudio => 'Audio';

  @override
  String get playerSubtitles => 'Sous-titres';

  @override
  String get playerSubtitlesOff => 'Désactivés';

  @override
  String get playerNoAudioTracks => 'Piste unique';

  @override
  String get playerLive => 'Direct';

  @override
  String get playerLiveBadge => 'En direct';

  @override
  String get playerPreviousChannel => 'Chaîne précédente';

  @override
  String get playerNextChannel => 'Chaîne suivante';

  @override
  String get livePreviewEmpty => 'Choisissez une chaîne pour la regarder ici.';

  @override
  String playerReconnecting(int attempt, int total) {
    return 'Flux interrompu · reconnexion ($attempt/$total)';
  }

  @override
  String playerTrackNumber(int number) {
    return 'Piste $number';
  }

  @override
  String playerLanguageName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'fr': 'Français',
      'en': 'Anglais',
      'de': 'Allemand',
      'es': 'Espagnol',
      'it': 'Italien',
      'pt': 'Portugais',
      'nl': 'Néerlandais',
      'ar': 'Arabe',
      'tr': 'Turc',
      'pl': 'Polonais',
      'ru': 'Russe',
      'ja': 'Japonais',
      'zh': 'Chinois',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get gallerySectionBadge => 'Badges';

  @override
  String get gallerySectionOptionsPanel => 'Panneau d\'options';

  @override
  String get gallerySectionPlayerControls => 'Commandes du lecteur';

  @override
  String get gallerySampleNew => 'Nouveau';

  @override
  String get gallerySampleUpToDate => 'À jour';

  @override
  String get gallerySampleExpires => 'Expire dans 5 j';

  @override
  String get gallerySampleError => 'Erreur';

  @override
  String get channelsSearch => 'Rechercher une chaîne';

  @override
  String get actionClearSearch => 'Effacer la recherche';

  @override
  String get channelsFavorites => 'Favoris';

  @override
  String get actionRemoveFavorite => 'Retirer des favoris';

  @override
  String get channelsNoResultsTitle => 'Aucun résultat';

  @override
  String channelsNoResultsText(String query) {
    return 'Aucune chaîne ne correspond à « $query ».';
  }

  @override
  String get channelsFavoritesEmptyTitle => 'Pas encore de favoris';

  @override
  String get channelsFavoritesEmptyText =>
      'Touchez le cœur pendant la lecture d\'une chaîne : elle apparaîtra ici.';

  @override
  String channelsSearchResults(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString résultats',
      one: '1 résultat',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String get searchChannelsSection => 'Chaînes';

  @override
  String get gallerySectionSearch => 'Recherche';

  @override
  String get gallerySectionEmptyState => 'État vide';

  @override
  String get gallerySampleNoContent =>
      'Cette application ne fournit aucun contenu.';

  @override
  String get homeFavorites => 'Chaînes favorites';

  @override
  String get homeRecent => 'Récemment regardées';

  @override
  String get homeSeeAll => 'Tout voir';

  @override
  String get homeWatch => 'Regarder';

  @override
  String homeWatchChannel(String name) {
    return 'Regarder $name';
  }

  @override
  String get homeEmptyTitle => 'Votre accueil est encore vide';

  @override
  String get homeEmptyText =>
      'Regardez une chaîne ou ajoutez-la à vos favoris : elle apparaîtra ici.';

  @override
  String get homeShowChannels => 'Voir les chaînes';

  @override
  String get railPrevious => 'Voir les précédents';

  @override
  String get railNext => 'Voir les suivants';

  @override
  String get railSeeMore => 'Voir plus';

  @override
  String get homeRecentMovies => 'Films ajoutés récemment';

  @override
  String get homeRecentSeries => 'Séries ajoutées récemment';

  @override
  String get devTools => 'Outils de développement';

  @override
  String get gallerySectionHero => 'Hero';

  @override
  String get gallerySectionFeatureCard => 'Carte vedette';

  @override
  String get gallerySectionSourceCard => 'Cartes source';

  @override
  String get gallerySectionRail => 'Rangée et tuiles de chaîne';

  @override
  String get gallerySampleGroup => 'Généralistes';

  @override
  String get sourcesTitle => 'Sources';

  @override
  String get sourcesNote =>
      'Les sources se rafraîchissent au lancement si leur dernière mise à jour date de plus de 24 h. Vos favoris et votre progression sont conservés.';

  @override
  String get sourcesSwipeHint =>
      'Balayez une source vers la gauche pour la rafraîchir, la modifier ou la supprimer.';

  @override
  String get sourceTypeM3u => 'M3U';

  @override
  String get sourceTypeXtream => 'Xtream';

  @override
  String sourceChannelCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString chaînes',
      one: '1 chaîne',
      zero: 'aucune chaîne',
    );
    return '$_temp0';
  }

  @override
  String get sourceUpdatedJustNow => 'Mise à jour à l\'instant';

  @override
  String sourceUpdatedMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Mise à jour il y a $countString min';
  }

  @override
  String sourceUpdatedHours(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Mise à jour il y a $countString h';
  }

  @override
  String sourceUpdatedDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mise à jour il y a $countString jours',
      one: 'Mise à jour il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get sourceNeverUpdated => 'Jamais mise à jour';

  @override
  String get sourceStatusUpToDate => 'À jour';

  @override
  String get sourceStatusDisabled => 'Désactivée';

  @override
  String get sourceStatusUpdating => 'Mise à jour…';

  @override
  String sourceActiveLabel(String name) {
    return 'Source $name active';
  }

  @override
  String sourceRefreshLabel(String name) {
    return 'Rafraîchir $name';
  }

  @override
  String sourceOptionsLabel(String name) {
    return 'Options de $name';
  }

  @override
  String get sourceActionRefresh => 'Rafraîchir';

  @override
  String get sourceActionEdit => 'Modifier';

  @override
  String get sourceActionDelete => 'Supprimer';

  @override
  String get sourceRefreshNow => 'Rafraîchir maintenant';

  @override
  String get sourceActiveRow => 'Source active';

  @override
  String get sourceEditRow => 'Modifier la source';

  @override
  String get sourceDeleteRow => 'Supprimer la source';

  @override
  String get sourceErrorUnreachable => 'Impossible de joindre le serveur';

  @override
  String sourceErrorAccessDenied(int code) {
    return 'Accès refusé ($code)';
  }

  @override
  String sourceErrorNotFound(int code) {
    return 'Playlist introuvable ($code)';
  }

  @override
  String sourceErrorServer(int code) {
    return 'Erreur du serveur ($code)';
  }

  @override
  String get sourceErrorBadCertificate => 'Certificat refusé';

  @override
  String get sourceErrorUnreadableFile => 'Fichier illisible';

  @override
  String get sourceErrorNotM3u => 'Pas une playlist M3U';

  @override
  String get sourceErrorEmpty => 'Aucune chaîne';

  @override
  String get sourceErrorStorage => 'Échec de la mise à jour';

  @override
  String sourceDeleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String sourceDeleteText(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ses $countString chaînes, ses favoris et son historique seront effacés de cet appareil.',
      one: 'Sa chaîne, ses favoris et son historique seront effacés de cet appareil.',
      zero: 'Ses favoris et son historique seront effacés de cet appareil.',
    );
    return '$_temp0';
  }

  @override
  String get sourceDeleteConfirm => 'Supprimer la source';

  @override
  String sourceDeleted(String name) {
    return '« $name » supprimée';
  }

  @override
  String get editSourceTitle => 'Modifier la source';

  @override
  String get editSourceSave => 'Enregistrer';

  @override
  String get editSourceFileHint =>
      'Rafraîchissez la source pour choisir un autre fichier.';

  @override
  String editSourceSaved(String name) {
    return '« $name » enregistrée';
  }

  @override
  String get gallerySectionToggle => 'Interrupteur';

  @override
  String get gallerySectionDialog => 'Dialogue et feuille';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsGroupContent => 'Contenu';

  @override
  String get settingsGroupPlayback => 'Lecture';

  @override
  String get settingsGroupDisplay => 'Affichage';

  @override
  String get settingsGroupStorage => 'Stockage';

  @override
  String get settingsGroupPrivacy => 'Confidentialité';

  @override
  String get settingsGroupStoragePrivacy => 'Stockage et confidentialité';

  @override
  String get settingsGroupAbout => 'À propos';

  @override
  String get settingsSourcesSubtitle => 'Playlists M3U et comptes Xtream';

  @override
  String settingsSourcesActive(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString actives',
      one: '1 active',
      zero: 'aucune active',
    );
    return '$_temp0';
  }

  @override
  String get settingsBuffer => 'Mémoire tampon';

  @override
  String settingsBufferValue(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString s';
  }

  @override
  String get settingsBufferText =>
      'Plus de mémoire tampon : moins de coupures, mais une reprise plus lente après une coupure. S\'applique à la lecture suivante.';

  @override
  String get settingsUserAgent => 'User-Agent par défaut';

  @override
  String get settingsUserAgentSubtitle =>
      'Utilisé si la source n\'en définit pas';

  @override
  String get settingsReferer => 'Referer par défaut';

  @override
  String get settingsRefererNone => 'Aucun';

  @override
  String get settingsHeaders => 'En-têtes HTTP par défaut';

  @override
  String get settingsHeadersText =>
      'Envoyés pour toute source et chaîne qui n\'en définit pas.';

  @override
  String get settingsUserAgentField => 'User-Agent';

  @override
  String settingsUserAgentHint(String value) {
    return 'Vide : $value';
  }

  @override
  String get settingsRefererField => 'Referer';

  @override
  String get settingsRefererPlaceholder => 'Aucun';

  @override
  String get settingsRefererHint => 'Vide : aucun Referer';

  @override
  String get settingsAudioLanguage => 'Langue audio préférée';

  @override
  String get settingsAudioLanguageApp => 'Langue de l\'app';

  @override
  String get settingsAudioLanguageText =>
      'Piste choisie au démarrage de la lecture, si le flux la propose.';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Système';

  @override
  String get settingsImageCache => 'Cache des images';

  @override
  String get settingsClearCache => 'Vider le cache';

  @override
  String settingsCacheCleared(String size) {
    return '$size libérés';
  }

  @override
  String get settingsCacheClearFailed =>
      'Impossible de vider le cache. Réessayez.';

  @override
  String settingsSizeMb(String value) {
    return '$value Mo';
  }

  @override
  String settingsSizeKb(String value) {
    return '$value Ko';
  }

  @override
  String get settingsCrashReports => 'Rapports de plantage';

  @override
  String get settingsCrashReportsSubtitle =>
      'Désactivés par défaut. Gardés sur cet appareil, rien n\'est envoyé.';

  @override
  String get settingsCrashReportsView => 'Voir les rapports';

  @override
  String settingsCrashReportsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString rapports',
      one: '1 rapport',
      zero: 'aucun',
    );
    return '$_temp0';
  }

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Licences open source';

  @override
  String get settingsNoContent => 'DAStv ne fournit aucun contenu.';

  @override
  String settingsNoContentWithVersion(String version) {
    return 'DAStv $version · ne fournit aucun contenu.';
  }

  @override
  String get crashReportsTitle => 'Rapports de plantage';

  @override
  String get crashReportsEmptyTitle => 'Aucun rapport';

  @override
  String get crashReportsEmptyText =>
      'Si l\'app plante, le rapport apparaîtra ici. Il reste sur cet appareil.';

  @override
  String get crashReportsNote =>
      'Les 5 derniers rapports restent sur cet appareil, adresses et identifiants masqués. Rien n\'est envoyé sans vous.';

  @override
  String get crashReportTitle => 'Rapport de plantage';

  @override
  String get crashReportGitHub => 'Signaler sur GitHub';

  @override
  String get crashReportCopy => 'Copier';

  @override
  String get crashReportCopied => 'Rapport copié';

  @override
  String get crashReportClose => 'Fermer';

  @override
  String get crashReportOpenFailed =>
      'Impossible d\'ouvrir le navigateur. Copiez le rapport à la place.';

  @override
  String get gallerySectionSettingsGroup => 'Groupe de réglages';

  @override
  String get settingsCheckUpdate => 'Rechercher une mise à jour';

  @override
  String get settingsCheckingUpdate => 'Recherche…';

  @override
  String get updateAvailableTitle => 'Nouvelle version disponible';

  @override
  String updateAvailableText(String latest, String current) {
    return 'DAStv $latest est disponible. Vous utilisez la $current.';
  }

  @override
  String get updateOpenRelease => 'Voir la nouvelle version';

  @override
  String get updateLater => 'Plus tard';

  @override
  String updateUpToDate(String version) {
    return 'DAStv est à jour (version $version).';
  }

  @override
  String get updateCheckFailed =>
      'Impossible de vérifier les mises à jour. Vérifiez la connexion.';

  @override
  String get updateOpenFailed => 'Impossible d\'ouvrir le navigateur.';

  @override
  String get devUpdateTrial => 'Essai de mise à jour (prereleases)';

  @override
  String get welcomeChoiceXtream => 'Compte Xtream Codes';

  @override
  String get welcomeChoiceXtreamText =>
      'Serveur, identifiant et mot de passe de votre fournisseur.';

  @override
  String get addSourceTypeXtream => 'Xtream Codes';

  @override
  String get addSourceTypeM3uShort => 'M3U';

  @override
  String get addSourceTypeXtreamShort => 'Xtream';

  @override
  String get addSourceTypeFileShort => 'Fichier';

  @override
  String get addSourceXtreamIntro =>
      'Les identifiants restent sur cet appareil, dans le coffre sécurisé du système.';

  @override
  String get addSourceXtreamIntroMobile =>
      'Les identifiants restent sur ce téléphone, dans le trousseau sécurisé.';

  @override
  String get addSourceServer => 'Serveur';

  @override
  String get addSourceUsername => 'Identifiant';

  @override
  String get addSourcePassword => 'Mot de passe';

  @override
  String get addSourceXtreamEpgPlaceholder =>
      'Utiliser le guide du fournisseur (xmltv.php)';

  @override
  String get addSourceXtreamEpgHint =>
      'Laissez vide pour utiliser le guide fourni par le serveur.';

  @override
  String get addSourceConnect => 'Se connecter';

  @override
  String get importConnecting => 'Connexion au serveur…';

  @override
  String get importDownloadingChannels => 'Téléchargement des chaînes…';

  @override
  String get importGuide => 'Téléchargement du guide des programmes…';

  @override
  String importDoneGuide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmes',
      one: '1 programme',
      zero: 'aucun programme',
    );
    return 'guide : $_temp0';
  }

  @override
  String get importDoneGuideFailed => 'guide indisponible';

  @override
  String get errorServerInvalid =>
      'Saisissez l\'adresse du serveur, par exemple http://fournisseur.exemple:8080.';

  @override
  String get errorUsernameMissing =>
      'Saisissez l\'identifiant fourni par votre opérateur.';

  @override
  String get errorPasswordMissing =>
      'Saisissez le mot de passe fourni par votre opérateur.';

  @override
  String get errorXtreamRejected =>
      'Identifiant ou mot de passe refusé par le serveur.';

  @override
  String get errorNotXtream =>
      'Ce serveur ne répond pas comme un serveur Xtream Codes. Vérifiez l\'adresse fournie par votre opérateur.';

  @override
  String get errorXtreamEmpty => 'Ce compte ne contient aucune chaîne.';

  @override
  String get errorCredentialsMissing =>
      'Les identifiants de cette source ne sont plus sur cet appareil. Saisissez-les de nouveau.';

  @override
  String get errorVault =>
      'Impossible d\'utiliser le coffre sécurisé du système. Déverrouillez-le, puis réessayez.';

  @override
  String get sourceErrorRejected => 'Identifiants refusés';

  @override
  String get sourceErrorNotXtream => 'Réponse inattendue du serveur';

  @override
  String get sourceErrorCredentialsMissing => 'Identifiants manquants';

  @override
  String get sourceErrorVault => 'Coffre inaccessible';

  @override
  String sourceMaxConnections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count connexions max',
      one: '1 connexion max',
    );
    return '$_temp0';
  }

  @override
  String sourceExpiresOn(String date) {
    return 'Expire le $date';
  }

  @override
  String sourceExpiredOn(String date) {
    return 'Expiré le $date';
  }

  @override
  String get sourceAccountExpired => 'Compte expiré';

  @override
  String get sourceAccountSuspended => 'Compte suspendu';

  @override
  String get editSourcePasswordKeep => 'Inchangé';

  @override
  String get editSourcePasswordHint =>
      'Laissez vide pour garder le mot de passe actuel.';

  @override
  String get playerFailureCredentialsMissing =>
      'Les identifiants de cette source ne sont plus sur cet appareil. Saisissez-les de nouveau dans Réglages › Sources.';

  @override
  String programmeMinutes(int count) {
    return '$count min';
  }

  @override
  String programmeHours(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String programmeRemainingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min restantes',
      one: '1 min restante',
    );
    return '$_temp0';
  }

  @override
  String programmeRemainingHours(int hours, String minutes) {
    return '$hours h $minutes restantes';
  }

  @override
  String programmeNextOn(String channel) {
    return 'Ensuite sur $channel';
  }

  @override
  String programmeNext(String time, String title) {
    return 'Ensuite $time · $title';
  }

  @override
  String get guideTitle => 'Guide des programmes';

  @override
  String get guideNow => 'Maintenant';

  @override
  String get guideYesterday => 'Hier';

  @override
  String get guideToday => 'Aujourd\'hui';

  @override
  String get guideTomorrow => 'Demain';

  @override
  String get guideDay => 'Jour';

  @override
  String get guideNoInformation => 'Aucune information de programme';

  @override
  String get guideNoInformationShort => 'Aucune information';

  @override
  String get guideWatch => 'Regarder';

  @override
  String get guideEmptyTitle => 'Aucun guide des programmes';

  @override
  String get guideEmptyText =>
      'Vos sources ne fournissent pas encore de guide. Ajoutez l\'adresse d\'un guide XMLTV dans Réglages › Sources.';

  @override
  String get guideManageSources => 'Gérer les sources';

  @override
  String guideCellSemantics(String title, String channel, String range) {
    return '$title, $channel, $range';
  }

  @override
  String get searchProgrammesSection => 'Programmes';

  @override
  String get searchFilterAll => 'Tout';

  @override
  String get searchFilterChannels => 'Chaînes';

  @override
  String get searchFilterProgrammes => 'Programmes';

  @override
  String get sourceGuideProvider => 'Guide : fournisseur';

  @override
  String get searchLiveBadge => 'Direct';

  @override
  String programmeUntil(String time) {
    return 'jusqu\'à $time';
  }

  @override
  String searchProgrammeSemantics(String title, String channel, String when) {
    return '$title, $channel, $when';
  }

  @override
  String get gallerySectionEpg => 'Guide des programmes';

  @override
  String get gallerySampleProgramNext => 'Le grand débat';

  @override
  String get gallerySampleProgramDoc => 'Les Sommets du monde';

  @override
  String get gallerySampleProgramDesc =>
      'Au Népal, une équipe de guides prépare l\'ascension la plus tardive de la saison.';

  @override
  String get sourceStatusUpdatingGuide => 'Mise à jour du guide…';

  @override
  String get addSourceGuideChooseFile => 'Choisir un fichier…';

  @override
  String get addSourceGuideRemoveFile => 'Retirer';

  @override
  String get addSourceGuideFileHint =>
      'Ce guide ne se met pas à jour tout seul : choisissez de nouveau le fichier pour le rafraîchir.';

  @override
  String get importGuideFile => 'Lecture du guide des programmes…';

  @override
  String get sourceGuideLocal => 'Guide : fichier local';

  @override
  String get sourceGuideUnreadable => 'Guide illisible';

  @override
  String get settingsGuide => 'Guide des programmes';

  @override
  String get settingsGuideOn => 'Par défaut';

  @override
  String get settingsGuideOff => 'Sources seules';

  @override
  String get defaultGuideTitle => 'Guide par défaut';

  @override
  String get defaultGuideText =>
      'Un guide public, mis à jour chaque jour, pour les chaînes dont la source n\'a pas de guide. Il vient d\'epgshare01, un service tiers qui reçoit l\'adresse IP de l\'appareil à chaque mise à jour.';

  @override
  String get defaultGuideToggleSubtitle =>
      'Environ 200 Mo par jour, app ouverte';

  @override
  String get defaultGuideUrl => 'Adresse du guide';

  @override
  String get defaultGuideUrlHint =>
      'Fichier XMLTV, .xml ou .xml.gz. Laissez vide pour reprendre l\'adresse proposée.';

  @override
  String get defaultGuideMobileData => 'Autoriser les données mobiles';

  @override
  String get defaultGuideMobileDataSubtitle =>
      'Sinon, la mise à jour attend le Wi-Fi';

  @override
  String get defaultGuideUpdateNow => 'Mettre à jour maintenant';

  @override
  String defaultGuideUpdating(String percent) {
    return 'Mise à jour… $percent';
  }

  @override
  String get defaultGuideUpdatingUnknown => 'Mise à jour…';

  @override
  String get defaultGuideWaitingWifi => 'En attente du Wi-Fi';

  @override
  String get defaultGuideFailed => 'Dernière mise à jour en échec';

  @override
  String get defaultGuideNever => 'Pas encore mis à jour';

  @override
  String defaultGuideProgrammes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString programmes',
      one: '1 programme',
      zero: 'aucun programme',
    );
    return '$_temp0';
  }

  @override
  String get defaultGuideOfferTitle => 'Ajouter le guide par défaut ?';

  @override
  String get defaultGuideOfferText =>
      'Un guide public, mis à jour chaque jour, pour les chaînes dont la source n\'a pas de guide : environ 200 Mo par jour, en Wi-Fi. Il vient d\'epgshare01, un service tiers. Modifiable dans Réglages.';

  @override
  String get defaultGuideOfferAccept => 'Activer';

  @override
  String get defaultGuideOfferLater => 'Plus tard';

  @override
  String get guideEnableDefault => 'Activer le guide par défaut';

  @override
  String get sourceGuideDefault => 'Guide : par défaut';

  @override
  String get actionClose => 'Fermer';

  @override
  String get defaultGuideFailedDownload => 'Échec : guide injoignable';

  @override
  String get defaultGuideFailedInvalid =>
      'Échec : ce n\'est pas un guide XMLTV';

  @override
  String get defaultGuideFailedStorage => 'Échec : enregistrement impossible';

  @override
  String importDoneMovies(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString films',
      one: '1 film',
    );
    return '$_temp0';
  }

  @override
  String get moviesSearch => 'Rechercher un film';

  @override
  String get moviesRecent => 'Ajoutés récemment';

  @override
  String get moviesAll => 'Tous';

  @override
  String get moviesFavorites => 'Favoris';

  @override
  String get moviesUncategorized => 'Sans catégorie';

  @override
  String get moviesCategories => 'Catégories de films';

  @override
  String get moviesGenre => 'Genre';

  @override
  String get moviesYear => 'Année';

  @override
  String get moviesAllGenres => 'Tous';

  @override
  String get moviesAllYears => 'Toutes';

  @override
  String moviesGenreFilter(String value) {
    return 'Genre : $value';
  }

  @override
  String moviesYearFilter(String value) {
    return 'Année : $value';
  }

  @override
  String moviesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString titres',
      one: '1 titre',
      zero: 'Aucun titre',
    );
    return '$_temp0';
  }

  @override
  String get moviesNoResultsTitle => 'Aucun film trouvé';

  @override
  String moviesNoResultsText(String query) {
    return 'Aucun titre ne contient « $query ».';
  }

  @override
  String get moviesNoMatchTitle => 'Aucun film';

  @override
  String get moviesNoMatchText => 'Essayez un autre genre ou une autre année.';

  @override
  String get moviesNoFavoritesTitle => 'Aucun film favori';

  @override
  String get moviesNoFavoritesText =>
      'Ajoutez un film aux favoris depuis sa fiche.';

  @override
  String get movieNew => 'Nouveau';

  @override
  String get movieKind => 'Film';

  @override
  String movieDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String movieDurationHours(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String movieRating(String value) {
    return 'Note $value';
  }

  @override
  String get movieTrailer => 'Bande-annonce';

  @override
  String get movieTrailerFailed => 'Impossible d\'ouvrir la bande-annonce.';

  @override
  String get movieAbout => 'À propos';

  @override
  String get movieDirector => 'Réalisation';

  @override
  String get movieCast => 'Avec';

  @override
  String get movieGenre => 'Genre';

  @override
  String get movieSource => 'Source';

  @override
  String get movieSameCategory => 'Dans la même catégorie';

  @override
  String get genreAction => 'Action';

  @override
  String get genreAdventure => 'Aventure';

  @override
  String get genreAnimation => 'Animation';

  @override
  String get genreComedy => 'Comédie';

  @override
  String get genreCrime => 'Policier';

  @override
  String get genreDocumentary => 'Documentaire';

  @override
  String get genreDrama => 'Drame';

  @override
  String get genreFamily => 'Famille';

  @override
  String get genreFantasy => 'Fantastique';

  @override
  String get genreHistory => 'Histoire';

  @override
  String get genreHorror => 'Horreur';

  @override
  String get genreMusic => 'Musique';

  @override
  String get genreRomance => 'Romance';

  @override
  String get genreScienceFiction => 'Science-fiction';

  @override
  String get genreThriller => 'Thriller';

  @override
  String get genreWar => 'Guerre';

  @override
  String get genreWestern => 'Western';

  @override
  String get playerBack10 => 'Reculer de 10 secondes';

  @override
  String get playerForward10 => 'Avancer de 10 secondes';

  @override
  String get playerPosition => 'Position de lecture';

  @override
  String playerPositionValue(String elapsed, String total) {
    return '$elapsed sur $total';
  }

  @override
  String get searchFilterMovies => 'Films';

  @override
  String get searchMoviesSection => 'Films';

  @override
  String get settingsVodPrefixes => 'Préfixes films et séries';

  @override
  String get settingsVodPrefixesSubtitle => 'Groupes classés hors du direct';

  @override
  String get settingsVodPrefixesText =>
      'Les groupes d\'une playlist M3U qui commencent par l\'un de ces mots sont classés en films et séries. Pris en compte au prochain rafraîchissement des sources.';

  @override
  String get settingsVodPrefixesField => 'Préfixes';

  @override
  String get settingsVodPrefixesHint =>
      'Séparés par des virgules. Vide : les préfixes par défaut.';

  @override
  String settingsImageCacheUsage(String used, String limit) {
    return '$used sur $limit';
  }

  @override
  String get settingsImageCacheLimit => 'Limite du cache';

  @override
  String get settingsImageCacheLimitText =>
      'Au-delà, les images les moins récemment vues sont effacées.';

  @override
  String settingsSizeGb(int value) {
    return '$value Go';
  }

  @override
  String get gallerySectionPoster => 'Affiche';

  @override
  String get gallerySectionVodScrubber => 'Barre de temps VOD';

  @override
  String importDoneSeries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoNextEpisode => 'Épisode suivant automatique';

  @override
  String get libraryCatalog => 'Catalogue';

  @override
  String get seriesSearch => 'Rechercher une série';

  @override
  String seriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '1 série',
      zero: 'Aucune série',
    );
    return '$_temp0';
  }

  @override
  String get seriesAll => 'Toutes';

  @override
  String get seriesWatched => 'Vues récemment';

  @override
  String get seriesCategories => 'Catégories de séries';

  @override
  String get seriesNoResultsTitle => 'Aucune série trouvée';

  @override
  String get seriesNoFavoritesTitle => 'Aucune série favorite';

  @override
  String get seriesNoFavoritesText =>
      'Ajoutez une série aux favoris depuis sa fiche.';

  @override
  String get seriesNoMatchTitle => 'Aucune série';

  @override
  String get seriesKind => 'Série';

  @override
  String seriesSeasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saisons',
      one: '1 saison',
    );
    return '$_temp0';
  }

  @override
  String seriesEpisodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count épisodes',
      one: '1 épisode',
      zero: 'Aucun épisode',
    );
    return '$_temp0';
  }

  @override
  String seriesSeenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vus',
      one: '1 vu',
    );
    return '$_temp0';
  }

  @override
  String seriesSeason(int season) {
    return 'Saison $season';
  }

  @override
  String get seriesSeasonPicker => 'Saison';

  @override
  String seriesPlayEpisode(String code) {
    return 'Lecture $code';
  }

  @override
  String get seriesLoadingEpisodes => 'Chargement des épisodes…';

  @override
  String get seriesNoEpisodes => 'Aucun épisode pour l\'instant.';

  @override
  String episodeNumber(int number) {
    return 'Épisode $number';
  }

  @override
  String episodeListTitle(int number, String title) {
    return '$number. $title';
  }

  @override
  String episodeCode(int season, int number) {
    return 'S$season · É$number';
  }

  @override
  String get episodeSeen => 'Vu';

  @override
  String get playerEpisodes => 'Épisodes';

  @override
  String upNextCountdown(int seconds) {
    return 'Épisode suivant dans $seconds s';
  }

  @override
  String get upNextPlayNow => 'Lire maintenant';

  @override
  String get searchFilterSeries => 'Séries';

  @override
  String get searchMoviesAndSeriesSection => 'Films et séries';

  @override
  String get gallerySectionEpisode => 'Épisode';

  @override
  String get gallerySectionUpNext => 'Épisode suivant';

  @override
  String get resumeTitle => 'Reprendre';

  @override
  String resumeAt(String time) {
    return 'Reprendre à $time';
  }

  @override
  String get resumeFromStart => 'Depuis le début';

  @override
  String get resumePromptTitle => 'Reprendre la lecture ?';

  @override
  String resumePromptText(String time, String duration) {
    return 'Vous vous êtes arrêté à $time sur $duration.';
  }

  @override
  String resumePromptTextNoDuration(String time) {
    return 'Vous vous êtes arrêté à $time.';
  }

  @override
  String resumeProgress(String time, String duration) {
    return '$time sur $duration';
  }

  @override
  String seriesResumeEpisode(String code) {
    return 'Reprendre $code';
  }

  @override
  String get resumeKindMovie => 'Film';

  @override
  String get gallerySectionMediaCard => 'Carte média';

  @override
  String get gallerySectionTvFocus => 'Focus TV';

  @override
  String get galleryStateRest => 'Au repos';

  @override
  String get pairingTitle => 'Depuis votre téléphone';

  @override
  String get pairingText =>
      'Scannez le code avec l\'appareil photo, puis collez l\'URL de votre playlist ou vos identifiants Xtream.';

  @override
  String get pairingAddressIntro =>
      'Ou ouvrez cette adresse sur un appareil du même réseau Wi-Fi';

  @override
  String get pairingCodeIntro => 'et entrez le code';

  @override
  String get pairingQrLabel => 'QR code de jumelage';

  @override
  String pairingCodeLabel(String code) {
    return 'Code de jumelage : $code';
  }

  @override
  String get pairingStarting => 'Préparation du jumelage…';

  @override
  String get pairingPhoneSeen => 'Téléphone connecté. En attente de l\'envoi…';

  @override
  String get pairingNetworkHint =>
      'Toujours rien reçu. Vérifiez que le téléphone est sur le même Wi-Fi que la TV : les réseaux invités et certaines box bloquent les échanges entre appareils. Vous pouvez aussi saisir la source avec la télécommande.';

  @override
  String get pairingNoNetwork =>
      'La TV n\'est connectée à aucun réseau local. Saisissez la source avec la télécommande.';

  @override
  String get pairingUnavailable =>
      'Le jumelage n\'a pas pu démarrer. Réessayez ou saisissez la source avec la télécommande.';

  @override
  String get pairingExpired => 'Jumelage arrêté après 5 minutes sans activité.';

  @override
  String get pairingClosed => 'Jumelage arrêté après trop d\'essais invalides.';

  @override
  String get pairingRestart => 'Relancer le jumelage';

  @override
  String pairingFailed(String message) {
    return 'Ajout refusé : $message Corrigez la saisie sur le téléphone.';
  }

  @override
  String get pairingCancelledOnTv => 'L\'ajout a été annulé sur la TV.';

  @override
  String get tvRemoteEntry => 'Saisir avec la télécommande';

  @override
  String get tvUsePhone => 'Utiliser le téléphone à la place';

  @override
  String get welcomeTvText =>
      'Ajoutez la playlist ou le compte fourni par votre opérateur. Le plus simple : depuis votre téléphone.';

  @override
  String get addSourceTvText =>
      'Ajoutez une playlist M3U ou un compte Xtream Codes. Le plus simple : depuis votre téléphone.';

  @override
  String get addSourceTvKeyboardTip =>
      'Astuce : le clavier du système s\'ouvre si votre télécommande le permet.';

  @override
  String get tvKeyboardLabel => 'Clavier';

  @override
  String get tvKeyBackspace => 'Effacer';

  @override
  String get tvKeyEnter => 'Valider';

  @override
  String get tvKeyShift => 'Majuscules';

  @override
  String get tvKeyShiftShort => 'MAJ';

  @override
  String get tvKeySymbols => 'Chiffres et symboles';

  @override
  String get tvKeyLetters => 'Lettres';

  @override
  String get pairingPageTitle => 'Ajouter une source à DAStv';

  @override
  String get pairingPageCodeHeading => 'Entrez le code de la TV';

  @override
  String get pairingPageCodeText =>
      'Le code à 6 chiffres est affiché sur l\'écran de la TV, sous l\'adresse.';

  @override
  String get pairingPageCodeField => 'Code à 6 chiffres';

  @override
  String get pairingPageCodeSubmit => 'Continuer';

  @override
  String get pairingPageCodeWrong =>
      'Ce code ne correspond pas. Vérifiez le code affiché sur la TV.';

  @override
  String get pairingPageFormHeading => 'Ajouter une source sur la TV';

  @override
  String get pairingPageNameHint => 'Facultatif. Sinon, la TV propose un nom.';

  @override
  String get pairingPageSubmit => 'Envoyer à la TV';

  @override
  String get pairingPageSending => 'Envoi… La TV ajoute la source.';

  @override
  String get pairingPageWarning =>
      'Ces informations passent en clair sur votre réseau Wi-Fi. N\'envoyez pas vos identifiants depuis un Wi-Fi public.';

  @override
  String get pairingPageDoneHeading => 'Source ajoutée';

  @override
  String get pairingPageDoneText =>
      'Vous pouvez fermer cette page et reprendre la télécommande.';

  @override
  String get pairingPageRefusedHeading => 'Lien expiré';

  @override
  String get pairingPageRefusedText =>
      'Ce lien n\'est plus valable. Scannez le code affiché sur la TV, ou ouvrez l\'adresse et entrez le nouveau code.';

  @override
  String get pairingPageBusyHeading => 'Ajout en cours';

  @override
  String get pairingPageBusyText =>
      'La TV ajoute déjà une source. Regardez l\'écran de la TV.';

  @override
  String get pairingPageClosedHeading => 'Jumelage arrêté';

  @override
  String get pairingPageClosedText =>
      'Trop d\'essais invalides. Relancez le jumelage depuis la TV.';

  @override
  String get tvKeySpace => 'espace';

  @override
  String get tvKeyClear => 'Effacer';

  @override
  String get searchTvHint =>
      'Résultats dès la 2e lettre, sans tenir compte des accents.';

  @override
  String get addSourceServerHint =>
      'Adresse fournie par votre opérateur, port compris.';

  @override
  String get gallerySectionTvPairing => 'Jumelage TV';

  @override
  String get gallerySectionTvKeyboard => 'Clavier TV';

  @override
  String get gallerySectionTvChannelPanel => 'Liste des chaînes TV';

  @override
  String get channelsAllChannels => 'Toutes les chaînes';

  @override
  String get guideChannelsFilter => 'Chaînes du guide';

  @override
  String get guideTvHint => 'OK pour regarder';

  @override
  String get guideSelectedProgramme => 'Programme sélectionné';
}
