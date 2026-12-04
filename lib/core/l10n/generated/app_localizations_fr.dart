// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'dastv';

  @override
  String get bootPlaceholder => 'L\'application est en cours de construction.';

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
      'Le flux est injoignable. Vérifiez la connexion puis réessayez.';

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
}
