import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Nom de l'application, affiché dans la barre de titre et le sélecteur de tâches.
  ///
  /// In fr, this message translates to:
  /// **'dastv'**
  String get appTitle;

  /// Texte provisoire de l'écran de démarrage, remplacé par l'accueil (US14).
  ///
  /// In fr, this message translates to:
  /// **'L\'application est en cours de construction.'**
  String get bootPlaceholder;

  /// Nom de la zone de navigation (pilule PC, barre d'onglets mobile) pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Navigation principale'**
  String get navMain;

  /// Entrée de navigation vers l'accueil.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// Entrée de navigation vers les chaînes en direct.
  ///
  /// In fr, this message translates to:
  /// **'Direct'**
  String get navLive;

  /// Entrée de navigation vers le guide des programmes.
  ///
  /// In fr, this message translates to:
  /// **'Guide'**
  String get navGuide;

  /// Entrée de navigation vers les films (PC et TV).
  ///
  /// In fr, this message translates to:
  /// **'Films'**
  String get navMovies;

  /// Entrée de navigation vers les séries (PC et TV).
  ///
  /// In fr, this message translates to:
  /// **'Séries'**
  String get navSeries;

  /// Onglet mobile regroupant films et séries.
  ///
  /// In fr, this message translates to:
  /// **'Vidéothèque'**
  String get navLibrary;

  /// Bouton icône de recherche.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get actionSearch;

  /// Bouton icône des réglages.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get actionSettings;

  /// Bouton icône pour ajouter une chaîne aux favoris.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get actionAddFavorite;

  /// Bouton icône pause du lecteur.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get actionPause;

  /// Bouton icône pour fermer le lecteur.
  ///
  /// In fr, this message translates to:
  /// **'Fermer le lecteur'**
  String get actionClosePlayer;

  /// Bouton de l'écran provisoire ouvrant la galerie (debug uniquement).
  ///
  /// In fr, this message translates to:
  /// **'Galerie de composants'**
  String get bootOpenGallery;

  /// Titre de la galerie de composants (debug uniquement).
  ///
  /// In fr, this message translates to:
  /// **'Galerie Verre'**
  String get galleryTitle;

  /// Bascule de la galerie : thème sombre.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get galleryThemeDark;

  /// Bascule de la galerie : thème clair.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get galleryThemeLight;

  /// Bascule de la galerie : texte agrandi à 200 %.
  ///
  /// In fr, this message translates to:
  /// **'Texte 200 %'**
  String get galleryTextLarge;

  /// Bascule de la galerie : format déduit de la fenêtre.
  ///
  /// In fr, this message translates to:
  /// **'Auto'**
  String get galleryFormAuto;

  /// Bascule de la galerie : format mobile.
  ///
  /// In fr, this message translates to:
  /// **'Mobile'**
  String get galleryFormMobile;

  /// Bascule de la galerie : format PC.
  ///
  /// In fr, this message translates to:
  /// **'PC'**
  String get galleryFormDesktop;

  /// Bascule de la galerie : format TV.
  ///
  /// In fr, this message translates to:
  /// **'TV'**
  String get galleryFormTv;

  /// Section de la galerie.
  ///
  /// In fr, this message translates to:
  /// **'Couleurs'**
  String get gallerySectionColors;

  /// Section de la galerie.
  ///
  /// In fr, this message translates to:
  /// **'Typographie'**
  String get gallerySectionTypography;

  /// Section de la galerie (fiche Button).
  ///
  /// In fr, this message translates to:
  /// **'Bouton'**
  String get gallerySectionButton;

  /// Section de la galerie (fiche IconButton).
  ///
  /// In fr, this message translates to:
  /// **'Bouton icône'**
  String get gallerySectionIconButton;

  /// Section de la galerie (fiche NavPill).
  ///
  /// In fr, this message translates to:
  /// **'Navigation PC'**
  String get gallerySectionNavPill;

  /// Section de la galerie (fiche TabBar).
  ///
  /// In fr, this message translates to:
  /// **'Barre d\'onglets'**
  String get gallerySectionTabBar;

  /// Section de la galerie (fiche Icons).
  ///
  /// In fr, this message translates to:
  /// **'Icônes'**
  String get gallerySectionIcons;

  /// Sous-titre de la galerie.
  ///
  /// In fr, this message translates to:
  /// **'Variantes'**
  String get galleryVariants;

  /// Sous-titre de la galerie.
  ///
  /// In fr, this message translates to:
  /// **'Tailles'**
  String get gallerySizes;

  /// Sous-titre de la galerie.
  ///
  /// In fr, this message translates to:
  /// **'États'**
  String get galleryStates;

  /// Exemple d'état focalisé dans la galerie.
  ///
  /// In fr, this message translates to:
  /// **'Focalisé'**
  String get galleryStateFocused;

  /// Exemple d'état désactivé dans la galerie.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé'**
  String get galleryStateDisabled;

  /// Libellé d'exemple du bouton principal.
  ///
  /// In fr, this message translates to:
  /// **'Regarder'**
  String get gallerySampleWatch;

  /// Libellé d'exemple d'un bouton plein.
  ///
  /// In fr, this message translates to:
  /// **'Depuis le début'**
  String get gallerySampleFromStart;

  /// Libellé d'exemple d'un petit bouton.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get gallerySampleCancel;

  /// Libellé d'exemple du bouton danger.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la source'**
  String get gallerySampleDeleteSource;

  /// Libellé d'exemple du bouton lien.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser un compte Xtream'**
  String get gallerySampleUseXtream;

  /// Libellé d'exemple d'un bouton pleine largeur.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une source'**
  String get gallerySampleAddSource;

  /// Texte d'exemple de la typographie.
  ///
  /// In fr, this message translates to:
  /// **'Une équipe de guides prépare l\'ascension.'**
  String get gallerySampleTypography;

  /// Bouton de l'écran provisoire ouvrant le prototype de lecture (routes de développement uniquement).
  ///
  /// In fr, this message translates to:
  /// **'Prototype de lecture'**
  String get bootOpenPlayer;

  /// Titre de l'écran de test du lecteur (T03, routes de développement).
  ///
  /// In fr, this message translates to:
  /// **'Prototype de lecture'**
  String get playerProtoTitle;

  /// Flux de test HLS servi en HTTPS.
  ///
  /// In fr, this message translates to:
  /// **'HLS en HTTPS'**
  String get playerProtoStreamHttps;

  /// Flux de test HLS servi en HTTP en clair (test ATS iOS et Android).
  ///
  /// In fr, this message translates to:
  /// **'HLS en HTTP en clair'**
  String get playerProtoStreamHttp;

  /// Bouton de lecture du prototype.
  ///
  /// In fr, this message translates to:
  /// **'Lecture'**
  String get playerProtoPlay;

  /// Bouton d'arrêt du prototype.
  ///
  /// In fr, this message translates to:
  /// **'Arrêt'**
  String get playerProtoStop;

  /// Bouton de déplacement du prototype.
  ///
  /// In fr, this message translates to:
  /// **'Avancer de 30 s'**
  String get playerProtoForward;

  /// Ligne d'état du lecteur.
  ///
  /// In fr, this message translates to:
  /// **'État : {status}'**
  String playerProtoStatus(String status);

  /// Position de lecture (h:mm:ss).
  ///
  /// In fr, this message translates to:
  /// **'Position : {position}'**
  String playerProtoPosition(String position);

  /// État du lecteur : rien d'ouvert.
  ///
  /// In fr, this message translates to:
  /// **'arrêté'**
  String get playerStatusIdle;

  /// État du lecteur : ouverture du flux.
  ///
  /// In fr, this message translates to:
  /// **'ouverture'**
  String get playerStatusOpening;

  /// État du lecteur : attente de données.
  ///
  /// In fr, this message translates to:
  /// **'mise en mémoire tampon'**
  String get playerStatusBuffering;

  /// État du lecteur : lecture en cours.
  ///
  /// In fr, this message translates to:
  /// **'lecture'**
  String get playerStatusPlaying;

  /// État du lecteur : en pause.
  ///
  /// In fr, this message translates to:
  /// **'pause'**
  String get playerStatusPaused;

  /// État du lecteur : reconnexion après une coupure.
  ///
  /// In fr, this message translates to:
  /// **'reconnexion, tentative {attempt} sur {total}'**
  String playerStatusReconnecting(int attempt, int total);

  /// État du lecteur : fin du contenu.
  ///
  /// In fr, this message translates to:
  /// **'terminé'**
  String get playerStatusEnded;

  /// État du lecteur : échec définitif, le détail suit.
  ///
  /// In fr, this message translates to:
  /// **'échec'**
  String get playerStatusFailed;

  /// Erreur de lecture : coupure réseau après 3 tentatives.
  ///
  /// In fr, this message translates to:
  /// **'Le flux est injoignable. Vérifiez la connexion puis réessayez.'**
  String get playerFailureNetwork;

  /// Erreur de lecture : format ou codec non pris en charge.
  ///
  /// In fr, this message translates to:
  /// **'Ce format de flux n\'est pas pris en charge.'**
  String get playerFailureUnsupported;

  /// Erreur de lecture inconnue.
  ///
  /// In fr, this message translates to:
  /// **'La lecture a échoué.'**
  String get playerFailureUnknown;

  /// Bouton de l'écran provisoire ouvrant le prototype d'import (routes de développement uniquement).
  ///
  /// In fr, this message translates to:
  /// **'Prototype d\'import'**
  String get bootOpenImport;

  /// Titre de l'écran de mesure de l'import (T07, routes de développement).
  ///
  /// In fr, this message translates to:
  /// **'Prototype d\'import'**
  String get importProtoTitle;

  /// Explication de l'écran de mesure de l'import.
  ///
  /// In fr, this message translates to:
  /// **'Importe une playlist générée de noms fictifs dans une base temporaire, supprimée après l\'essai. Mesurez les images par seconde dans DevTools, en mode profile.'**
  String get importProtoHint;

  /// Bouton qui lance l'import de la playlist générée.
  ///
  /// In fr, this message translates to:
  /// **'Importer {count} entrées'**
  String importProtoRun(int count);

  /// Progression de l'insertion, lot par lot.
  ///
  /// In fr, this message translates to:
  /// **'{inserted} chaînes insérées sur {total}'**
  String importProtoProgress(int inserted, int total);

  /// Résultat : nombre de chaînes en base.
  ///
  /// In fr, this message translates to:
  /// **'{count} chaînes importées'**
  String importProtoCount(int count);

  /// Résultat : durée du parsing.
  ///
  /// In fr, this message translates to:
  /// **'Parsing dans un isolate : {ms} ms'**
  String importProtoParse(int ms);

  /// Résultat : durée de l'insertion en base.
  ///
  /// In fr, this message translates to:
  /// **'Insertion par lots de 500 : {ms} ms'**
  String importProtoInsert(int ms);

  /// Résultat : durée totale de l'import.
  ///
  /// In fr, this message translates to:
  /// **'Total : {ms} ms'**
  String importProtoTotal(int ms);

  /// Erreur de l'import de mesure.
  ///
  /// In fr, this message translates to:
  /// **'L\'import a échoué. Le détail est dans le journal de l\'app.'**
  String get importProtoFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
