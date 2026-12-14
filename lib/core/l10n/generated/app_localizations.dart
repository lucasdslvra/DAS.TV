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
  /// **'DAStv'**
  String get appTitle;

  /// Écran Bienvenue (premier lancement, US13) : titre.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur DAStv'**
  String get welcomeTitle;

  /// Écran Bienvenue : le principe de l'application en une phrase.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez la playlist ou le compte fourni par votre opérateur pour retrouver vos chaînes et le guide des programmes.'**
  String get welcomeText;

  /// Écran Bienvenue : rappel obligatoire que l'application ne fournit aucun contenu (spec, positionnement « lecteur vide »).
  ///
  /// In fr, this message translates to:
  /// **'DAStv ne fournit aucun contenu.'**
  String get welcomeNoContent;

  /// Écran Bienvenue PC : carte de choix, ajout d'une playlist par URL.
  ///
  /// In fr, this message translates to:
  /// **'Playlist M3U'**
  String get welcomeChoiceM3u;

  /// Écran Bienvenue PC : description de la carte « Playlist M3U ».
  ///
  /// In fr, this message translates to:
  /// **'Collez l\'URL de votre playlist .m3u ou .m3u8.'**
  String get welcomeChoiceM3uText;

  /// Écran Bienvenue PC : carte de choix, import d'un fichier.
  ///
  /// In fr, this message translates to:
  /// **'Fichier local'**
  String get welcomeChoiceFile;

  /// Écran Bienvenue PC : description de la carte « Fichier local ».
  ///
  /// In fr, this message translates to:
  /// **'Importez un fichier .m3u enregistré sur cet ordinateur.'**
  String get welcomeChoiceFileText;

  /// Écran Bienvenue mobile : bouton principal, ajout d'une playlist par URL.
  ///
  /// In fr, this message translates to:
  /// **'Coller une URL M3U'**
  String get welcomePasteUrl;

  /// Écran Bienvenue mobile : lien, import d'un fichier.
  ///
  /// In fr, this message translates to:
  /// **'Importer un fichier .m3u'**
  String get welcomeImportFile;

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

  /// Bouton cœur : la chaîne n'est pas favorite.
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

  /// Erreur de lecture : coupure réseau après 3 tentatives de reconnexion (US02).
  ///
  /// In fr, this message translates to:
  /// **'Connexion perdue. Vérifiez votre réseau ou réessayez.'**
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

  /// Action d'ajout d'une source (bouton, bouton icône).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une source'**
  String get actionAddSource;

  /// Bouton retour d'un écran de second niveau.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get actionBack;

  /// Bouton d'annulation.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get actionCancel;

  /// Titre de l'écran d'ajout de source (PC).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une source'**
  String get addSourceTitle;

  /// Titre compact de l'écran d'ajout de source (mobile).
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle source'**
  String get addSourceMobileTitle;

  /// Bouton qui lance l'import de la source.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get addSourceSubmit;

  /// Titre du formulaire d'ajout (PC).
  ///
  /// In fr, this message translates to:
  /// **'Votre source'**
  String get addSourceHeading;

  /// Rappel sous le titre du formulaire : rien n'est envoyé ailleurs qu'au fournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Votre playlist reste sur cet appareil.'**
  String get addSourceIntro;

  /// Nom du contrôle segmenté (lecteurs d'écran).
  ///
  /// In fr, this message translates to:
  /// **'Type de source'**
  String get addSourceType;

  /// Segment : playlist en ligne.
  ///
  /// In fr, this message translates to:
  /// **'Playlist M3U'**
  String get addSourceTypeM3u;

  /// Segment : fichier sur l'appareil.
  ///
  /// In fr, this message translates to:
  /// **'Fichier local'**
  String get addSourceTypeFile;

  /// Libellé du champ Nom.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la source'**
  String get addSourceName;

  /// Aide du champ Nom.
  ///
  /// In fr, this message translates to:
  /// **'Doit être unique. Visible dans la liste des sources.'**
  String get addSourceNameHint;

  /// Libellé du champ URL.
  ///
  /// In fr, this message translates to:
  /// **'URL de la playlist'**
  String get addSourceUrl;

  /// Libellé du choix de fichier.
  ///
  /// In fr, this message translates to:
  /// **'Fichier de la playlist'**
  String get addSourceFile;

  /// Bouton qui ouvre le sélecteur de fichiers.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un fichier'**
  String get addSourceChooseFile;

  /// Bouton qui rouvre le sélecteur de fichiers.
  ///
  /// In fr, this message translates to:
  /// **'Changer de fichier'**
  String get addSourceChangeFile;

  /// Aide quand aucun fichier n'est choisi.
  ///
  /// In fr, this message translates to:
  /// **'Fichier .m3u ou .m3u8'**
  String get addSourceNoFile;

  /// Libellé du champ URL EPG.
  ///
  /// In fr, this message translates to:
  /// **'Guide des programmes (facultatif)'**
  String get addSourceEpg;

  /// Texte d'exemple du champ URL EPG.
  ///
  /// In fr, this message translates to:
  /// **'Détecté depuis la playlist'**
  String get addSourceEpgPlaceholder;

  /// Aide du champ URL EPG.
  ///
  /// In fr, this message translates to:
  /// **'L\'URL url-tvg de la playlist est proposée automatiquement.'**
  String get addSourceEpgHint;

  /// Section dépliable des en-têtes HTTP.
  ///
  /// In fr, this message translates to:
  /// **'Options avancées'**
  String get addSourceAdvanced;

  /// Détail de la section Options avancées.
  ///
  /// In fr, this message translates to:
  /// **'User-Agent, Referer'**
  String get addSourceAdvancedDetail;

  /// Libellé du champ User-Agent.
  ///
  /// In fr, this message translates to:
  /// **'User-Agent'**
  String get addSourceUserAgent;

  /// Libellé du champ Referer.
  ///
  /// In fr, this message translates to:
  /// **'Referer'**
  String get addSourceReferer;

  /// Aide des champs d'en-têtes.
  ///
  /// In fr, this message translates to:
  /// **'Envoyés au fournisseur pour la playlist et ses chaînes. Laissez vide pour utiliser les réglages.'**
  String get addSourceHeadersHint;

  /// Nom de la barre de progression (lecteurs d'écran).
  ///
  /// In fr, this message translates to:
  /// **'Import de la playlist'**
  String get importProgressLabel;

  /// Étape de l'import : téléchargement.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement de la playlist…'**
  String get importDownloading;

  /// Quantité téléchargée, quand la taille totale est inconnue.
  ///
  /// In fr, this message translates to:
  /// **'{size} Mo reçus'**
  String importDownloaded(String size);

  /// Étape de l'import : lecture du fichier local.
  ///
  /// In fr, this message translates to:
  /// **'Lecture du fichier…'**
  String get importReading;

  /// Étape de l'import : parsing.
  ///
  /// In fr, this message translates to:
  /// **'Analyse de la playlist…'**
  String get importAnalysing;

  /// Étape de l'import : insertion des chaînes en base.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement des chaînes…'**
  String get importSaving;

  /// Étape de l'import : insertion par lots.
  ///
  /// In fr, this message translates to:
  /// **'{inserted} chaînes sur {total}'**
  String importInserting(int inserted, int total);

  /// Toast de fin d'import : nom de la source et nombre de chaînes.
  ///
  /// In fr, this message translates to:
  /// **'{name} : {count, plural, =1{1 chaîne importée} other{{count} chaînes importées}}'**
  String importDoneChannels(String name, int count);

  /// Toast de fin d'import : entrées sans URL et doublons.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 entrée ignorée} other{{count} entrées ignorées}}'**
  String importDoneSkipped(int count);

  /// Nom d'une chaîne sans titre dans la playlist ; {n} est sa position.
  ///
  /// In fr, this message translates to:
  /// **'Chaîne {n}'**
  String channelUntitled(String n);

  /// Erreur : URL de playlist mal saisie.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez une adresse qui commence par http:// ou https://.'**
  String get errorUrlInvalid;

  /// Erreur : aucun fichier choisi.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un fichier .m3u ou .m3u8.'**
  String get errorFileMissing;

  /// Erreur : nom de source déjà pris (RG1).
  ///
  /// In fr, this message translates to:
  /// **'Ce nom est déjà utilisé. Choisissez-en un autre.'**
  String get errorNameTaken;

  /// Erreur : serveur injoignable ou délai dépassé.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre le serveur. Vérifiez l\'URL ou réessayez.'**
  String get errorUnreachable;

  /// Erreur : HTTP 401 ou 403.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur refuse l\'accès à la playlist (code {code}). Vérifiez l\'URL fournie par votre opérateur.'**
  String errorAccessDenied(int code);

  /// Erreur : HTTP 404 ou 410.
  ///
  /// In fr, this message translates to:
  /// **'Playlist introuvable (code {code}). Vérifiez l\'URL fournie par votre opérateur.'**
  String errorNotFound(int code);

  /// Erreur : autre réponse HTTP hors 2xx.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur a répondu par une erreur (code {code}). Réessayez plus tard.'**
  String errorServer(int code);

  /// Erreur : certificat TLS refusé.
  ///
  /// In fr, this message translates to:
  /// **'Le certificat du serveur est refusé. Vérifiez l\'adresse.'**
  String get errorBadCertificate;

  /// Erreur : fichier local illisible.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lire ce fichier. Choisissez-en un autre.'**
  String get errorUnreadableFile;

  /// Erreur : contenu téléchargé non M3U (maquette MO-02).
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n\'est pas une playlist M3U (pas d\'en-tête #EXTM3U). Vérifiez l\'URL fournie par votre opérateur.'**
  String get errorNotM3uUrl;

  /// Erreur : fichier local non M3U.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n\'est pas une playlist M3U (pas d\'en-tête #EXTM3U). Vérifiez le fichier choisi.'**
  String get errorNotM3uFile;

  /// Erreur : aucune entrée exploitable.
  ///
  /// In fr, this message translates to:
  /// **'Cette playlist ne contient aucune chaîne.'**
  String get errorEmpty;

  /// Erreur inattendue pendant l'import ; le détail est dans le journal.
  ///
  /// In fr, this message translates to:
  /// **'L\'import a échoué. Réessayez.'**
  String get errorStorage;

  /// Nombre de chaînes à côté du titre Direct.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune chaîne} =1{1 chaîne} other{{count} chaînes}}'**
  String channelsCount(int count);

  /// Chip : toutes les chaînes.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get channelsAll;

  /// Chip : chaînes sans group-title ni #EXTGRP.
  ///
  /// In fr, this message translates to:
  /// **'Sans groupe'**
  String get channelsUngrouped;

  /// Nom de la rangée de chips (lecteurs d'écran).
  ///
  /// In fr, this message translates to:
  /// **'Groupes de chaînes'**
  String get channelsGroups;

  /// Liste des chaînes vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune chaîne pour l\'instant.'**
  String get channelsEmpty;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Chips et contrôle segmenté'**
  String get gallerySectionChips;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Champ'**
  String get gallerySectionField;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Progression'**
  String get gallerySectionProgress;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Toast'**
  String get gallerySectionToast;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Logo de chaîne'**
  String get gallerySectionChannelLogo;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Ligne de chaîne'**
  String get gallerySectionChannelRow;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'En-tête mobile'**
  String get gallerySectionMobileHeader;

  /// Galerie : programme fictif d'exemple.
  ///
  /// In fr, this message translates to:
  /// **'Journal du soir'**
  String get gallerySampleProgram;

  /// Galerie : nom de source fictif.
  ///
  /// In fr, this message translates to:
  /// **'Maison'**
  String get gallerySampleSource;

  /// Bouton icône lecture du lecteur.
  ///
  /// In fr, this message translates to:
  /// **'Lecture'**
  String get actionPlay;

  /// Bouton : relancer la lecture après un échec.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get actionRetry;

  /// Bouton : passer le lecteur ou la fenêtre en plein écran.
  ///
  /// In fr, this message translates to:
  /// **'Plein écran'**
  String get actionFullscreen;

  /// Bouton icône : rendre la fenêtre en mode normal.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le plein écran'**
  String get actionExitFullscreen;

  /// Bouton icône du lecteur : couper le son.
  ///
  /// In fr, this message translates to:
  /// **'Couper le son'**
  String get actionMute;

  /// Bouton icône du lecteur : rétablir le son.
  ///
  /// In fr, this message translates to:
  /// **'Rétablir le son'**
  String get actionUnmute;

  /// Bouton icône du lecteur : ouvre le choix des pistes.
  ///
  /// In fr, this message translates to:
  /// **'Audio et sous-titres'**
  String get playerAudioAndSubtitles;

  /// Titre de la liste des chaînes ouverte par ← dans le lecteur direct TV (TV-11).
  ///
  /// In fr, this message translates to:
  /// **'Chaînes'**
  String get playerChannelsTitle;

  /// Aide en bas de la liste des chaînes du lecteur direct TV (TV-11).
  ///
  /// In fr, this message translates to:
  /// **'OK : regarder · → : fermer la liste'**
  String get playerTvListHint;

  /// Aide sous la barre de temps du lecteur VOD TV (TV-12).
  ///
  /// In fr, this message translates to:
  /// **'← → : ±10 s · maintenir pour aller plus vite'**
  String get playerTvSeekHint;

  /// Titre du panneau des pistes audio.
  ///
  /// In fr, this message translates to:
  /// **'Audio'**
  String get playerAudio;

  /// Titre du panneau des sous-titres.
  ///
  /// In fr, this message translates to:
  /// **'Sous-titres'**
  String get playerSubtitles;

  /// Option : sous-titres désactivés.
  ///
  /// In fr, this message translates to:
  /// **'Désactivés'**
  String get playerSubtitlesOff;

  /// Panneau audio quand le flux ne propose aucun choix.
  ///
  /// In fr, this message translates to:
  /// **'Piste unique'**
  String get playerNoAudioTracks;

  /// Badge EN DIRECT dans le lecteur (affiché en capitales).
  ///
  /// In fr, this message translates to:
  /// **'Direct'**
  String get playerLive;

  /// Badge EN DIRECT de l'aperçu PC (affiché en capitales).
  ///
  /// In fr, this message translates to:
  /// **'En direct'**
  String get playerLiveBadge;

  /// Bouton de zapping vers la chaîne précédente du groupe.
  ///
  /// In fr, this message translates to:
  /// **'Chaîne précédente'**
  String get playerPreviousChannel;

  /// Bouton de zapping vers la chaîne suivante du groupe.
  ///
  /// In fr, this message translates to:
  /// **'Chaîne suivante'**
  String get playerNextChannel;

  /// Aperçu PC de l'écran Direct, avant toute lecture.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une chaîne pour la regarder ici.'**
  String get livePreviewEmpty;

  /// Toast du lecteur pendant une reconnexion (US02).
  ///
  /// In fr, this message translates to:
  /// **'Flux interrompu · reconnexion ({attempt}/{total})'**
  String playerReconnecting(int attempt, int total);

  /// Piste sans langue ni titre.
  ///
  /// In fr, this message translates to:
  /// **'Piste {number}'**
  String playerTrackNumber(int number);

  /// Nom d'une langue de piste d'après son code ISO 639-1 ; vide si inconnue (le code est alors affiché).
  ///
  /// In fr, this message translates to:
  /// **'{code, select, fr{Français} en{Anglais} de{Allemand} es{Espagnol} it{Italien} pt{Portugais} nl{Néerlandais} ar{Arabe} tr{Turc} pl{Polonais} ru{Russe} ja{Japonais} zh{Chinois} other{}}'**
  String playerLanguageName(String code);

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Badges'**
  String get gallerySectionBadge;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Panneau d\'options'**
  String get gallerySectionOptionsPanel;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Commandes du lecteur'**
  String get gallerySectionPlayerControls;

  /// Galerie : badge d'exemple.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get gallerySampleNew;

  /// Galerie : badge d'état de source.
  ///
  /// In fr, this message translates to:
  /// **'À jour'**
  String get gallerySampleUpToDate;

  /// Galerie : badge d'état de source.
  ///
  /// In fr, this message translates to:
  /// **'Expire dans 5 j'**
  String get gallerySampleExpires;

  /// Galerie : badge d'état de source.
  ///
  /// In fr, this message translates to:
  /// **'Erreur'**
  String get gallerySampleError;

  /// Champ de recherche de l'écran Direct : libellé lu et texte indicatif (US03).
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une chaîne'**
  String get channelsSearch;

  /// Bouton d'effacement du champ de recherche.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get actionClearSearch;

  /// Chip : chaînes favorites (US03).
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get channelsFavorites;

  /// Bouton cœur plein : la chaîne est favorite.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get actionRemoveFavorite;

  /// Recherche sans résultat : titre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get channelsNoResultsTitle;

  /// Recherche sans résultat : texte.
  ///
  /// In fr, this message translates to:
  /// **'Aucune chaîne ne correspond à « {query} ».'**
  String channelsNoResultsText(String query);

  /// Onglet Favoris vide : titre.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de favoris'**
  String get channelsFavoritesEmptyTitle;

  /// Onglet Favoris vide : texte.
  ///
  /// In fr, this message translates to:
  /// **'Touchez le cœur pendant la lecture d\'une chaîne : elle apparaîtra ici.'**
  String get channelsFavoritesEmptyText;

  /// Nombre de résultats annoncé aux lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun résultat} =1{1 résultat} other{{count} résultats}}'**
  String channelsSearchResults(int count);

  /// Recherche globale : titre de la section des chaînes trouvées.
  ///
  /// In fr, this message translates to:
  /// **'Chaînes'**
  String get searchChannelsSection;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Recherche'**
  String get gallerySectionSearch;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'État vide'**
  String get gallerySectionEmptyState;

  /// Galerie : note d'un état vide (premier lancement, US13).
  ///
  /// In fr, this message translates to:
  /// **'Cette application ne fournit aucun contenu.'**
  String get gallerySampleNoContent;

  /// Accueil : titre de la rangée des chaînes favorites.
  ///
  /// In fr, this message translates to:
  /// **'Chaînes favorites'**
  String get homeFavorites;

  /// Accueil : titre de la rangée des chaînes regardées récemment (US12).
  ///
  /// In fr, this message translates to:
  /// **'Récemment regardées'**
  String get homeRecent;

  /// Accueil : lien d'une rangée vers la liste complète (Direct, onglet Favoris).
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get homeSeeAll;

  /// Accueil : bouton du hero qui lance la chaîne.
  ///
  /// In fr, this message translates to:
  /// **'Regarder'**
  String get homeWatch;

  /// Accueil : nom de la carte vedette mobile pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Regarder {name}'**
  String homeWatchChannel(String name);

  /// Accueil sans chaîne récente ni favori : titre.
  ///
  /// In fr, this message translates to:
  /// **'Votre accueil est encore vide'**
  String get homeEmptyTitle;

  /// Accueil sans chaîne récente ni favori : texte.
  ///
  /// In fr, this message translates to:
  /// **'Regardez une chaîne ou ajoutez-la à vos favoris : elle apparaîtra ici.'**
  String get homeEmptyText;

  /// Accueil vide : ouvre l'écran Direct.
  ///
  /// In fr, this message translates to:
  /// **'Voir les chaînes'**
  String get homeShowChannels;

  /// Flèche gauche d'une rangée (PC), pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Voir les précédents'**
  String get railPrevious;

  /// Flèche droite d'une rangée (PC), pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Voir les suivants'**
  String get railNext;

  /// Tuile au bout d'une rangée d'affiches de l'Accueil : mène à l'écran Films ou Séries.
  ///
  /// In fr, this message translates to:
  /// **'Voir plus'**
  String get railSeeMore;

  /// Rangée de l'Accueil : les 15 derniers films ajoutés (PC-04).
  ///
  /// In fr, this message translates to:
  /// **'Films ajoutés récemment'**
  String get homeRecentMovies;

  /// Rangée de l'Accueil : les 15 dernières séries ajoutées (PC-04).
  ///
  /// In fr, this message translates to:
  /// **'Séries ajoutées récemment'**
  String get homeRecentSeries;

  /// Bouton des builds de développement : ouvre la galerie et les prototypes.
  ///
  /// In fr, this message translates to:
  /// **'Outils de développement'**
  String get devTools;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Hero'**
  String get gallerySectionHero;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Carte vedette'**
  String get gallerySectionFeatureCard;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Cartes source'**
  String get gallerySectionSourceCard;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Rangée et tuiles de chaîne'**
  String get gallerySectionRail;

  /// Galerie : groupe de chaînes fictif (sur-titre du hero, légende de la carte vedette).
  ///
  /// In fr, this message translates to:
  /// **'Généralistes'**
  String get gallerySampleGroup;

  /// Titre de l'écran Sources (US11).
  ///
  /// In fr, this message translates to:
  /// **'Sources'**
  String get sourcesTitle;

  /// Note sous la liste des sources (PC-03).
  ///
  /// In fr, this message translates to:
  /// **'Les sources se rafraîchissent au lancement si leur dernière mise à jour date de plus de 24 h. Vos favoris et votre progression sont conservés.'**
  String get sourcesNote;

  /// Note sous la liste des sources sur mobile (MO-03).
  ///
  /// In fr, this message translates to:
  /// **'Balayez une source vers la gauche pour la rafraîchir, la modifier ou la supprimer.'**
  String get sourcesSwipeHint;

  /// Type de source M3U.
  ///
  /// In fr, this message translates to:
  /// **'M3U'**
  String get sourceTypeM3u;

  /// Type de source Xtream Codes.
  ///
  /// In fr, this message translates to:
  /// **'Xtream'**
  String get sourceTypeXtream;

  /// Nombre de chaînes d'une source.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucune chaîne} =1{1 chaîne} other{{count} chaînes}}'**
  String sourceChannelCount(int count);

  /// Dernière mise à jour il y a moins d'une minute.
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour à l\'instant'**
  String get sourceUpdatedJustNow;

  /// Dernière mise à jour, en minutes.
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour il y a {count} min'**
  String sourceUpdatedMinutes(int count);

  /// Dernière mise à jour, en heures.
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour il y a {count} h'**
  String sourceUpdatedHours(int count);

  /// Dernière mise à jour, en jours.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Mise à jour il y a 1 jour} other{Mise à jour il y a {count} jours}}'**
  String sourceUpdatedDays(int count);

  /// Source sans mise à jour réussie.
  ///
  /// In fr, this message translates to:
  /// **'Jamais mise à jour'**
  String get sourceNeverUpdated;

  /// Badge d'état : source à jour.
  ///
  /// In fr, this message translates to:
  /// **'À jour'**
  String get sourceStatusUpToDate;

  /// État d'une source désactivée.
  ///
  /// In fr, this message translates to:
  /// **'Désactivée'**
  String get sourceStatusDisabled;

  /// Libellé de la barre de progression d'une source en cours de mise à jour.
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour…'**
  String get sourceStatusUpdating;

  /// Libellé de l'interrupteur d'activation d'une source.
  ///
  /// In fr, this message translates to:
  /// **'Source {name} active'**
  String sourceActiveLabel(String name);

  /// Bouton icône Rafraîchir d'une source.
  ///
  /// In fr, this message translates to:
  /// **'Rafraîchir {name}'**
  String sourceRefreshLabel(String name);

  /// Bouton « Plus » d'une source.
  ///
  /// In fr, this message translates to:
  /// **'Options de {name}'**
  String sourceOptionsLabel(String name);

  /// Action : rafraîchir une source.
  ///
  /// In fr, this message translates to:
  /// **'Rafraîchir'**
  String get sourceActionRefresh;

  /// Action : modifier une source.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get sourceActionEdit;

  /// Action : supprimer une source.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get sourceActionDelete;

  /// Sources TV : ligne du panneau de détail qui rafraîchit la source (TV-03).
  ///
  /// In fr, this message translates to:
  /// **'Rafraîchir maintenant'**
  String get sourceRefreshNow;

  /// Sources TV : interrupteur d'activation dans le panneau de détail (TV-03).
  ///
  /// In fr, this message translates to:
  /// **'Source active'**
  String get sourceActiveRow;

  /// Sources TV : ligne du panneau de détail qui ouvre la modification (TV-03).
  ///
  /// In fr, this message translates to:
  /// **'Modifier la source'**
  String get sourceEditRow;

  /// Sources TV : ligne du panneau de détail qui supprime la source (TV-03).
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la source'**
  String get sourceDeleteRow;

  /// Badge d'erreur : serveur injoignable ou hors ligne.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre le serveur'**
  String get sourceErrorUnreachable;

  /// Badge d'erreur : HTTP 401 ou 403.
  ///
  /// In fr, this message translates to:
  /// **'Accès refusé ({code})'**
  String sourceErrorAccessDenied(int code);

  /// Badge d'erreur : HTTP 404 ou 410.
  ///
  /// In fr, this message translates to:
  /// **'Playlist introuvable ({code})'**
  String sourceErrorNotFound(int code);

  /// Badge d'erreur : autre réponse HTTP.
  ///
  /// In fr, this message translates to:
  /// **'Erreur du serveur ({code})'**
  String sourceErrorServer(int code);

  /// Badge d'erreur : certificat TLS refusé.
  ///
  /// In fr, this message translates to:
  /// **'Certificat refusé'**
  String get sourceErrorBadCertificate;

  /// Badge d'erreur : fichier local illisible.
  ///
  /// In fr, this message translates to:
  /// **'Fichier illisible'**
  String get sourceErrorUnreadableFile;

  /// Badge d'erreur : contenu non M3U.
  ///
  /// In fr, this message translates to:
  /// **'Pas une playlist M3U'**
  String get sourceErrorNotM3u;

  /// Badge d'erreur : playlist sans chaîne.
  ///
  /// In fr, this message translates to:
  /// **'Aucune chaîne'**
  String get sourceErrorEmpty;

  /// Badge d'erreur : erreur inattendue.
  ///
  /// In fr, this message translates to:
  /// **'Échec de la mise à jour'**
  String get sourceErrorStorage;

  /// Titre de la confirmation de suppression d'une source.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {name} » ?'**
  String sourceDeleteTitle(String name);

  /// Texte de la confirmation de suppression d'une source.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Ses favoris et son historique seront effacés de cet appareil.} =1{Sa chaîne, ses favoris et son historique seront effacés de cet appareil.} other{Ses {count} chaînes, ses favoris et son historique seront effacés de cet appareil.}}'**
  String sourceDeleteText(int count);

  /// Bouton de confirmation de suppression d'une source.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la source'**
  String get sourceDeleteConfirm;

  /// Toast après la suppression d'une source.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » supprimée'**
  String sourceDeleted(String name);

  /// Titre du formulaire Modifier une source.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la source'**
  String get editSourceTitle;

  /// Bouton Enregistrer du formulaire Modifier.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get editSourceSave;

  /// Aide sous le nom du fichier d'une source locale, dans Modifier.
  ///
  /// In fr, this message translates to:
  /// **'Rafraîchissez la source pour choisir un autre fichier.'**
  String get editSourceFileHint;

  /// Toast après l'enregistrement d'une source modifiée.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » enregistrée'**
  String editSourceSaved(String name);

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Interrupteur'**
  String get gallerySectionToggle;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Dialogue et feuille'**
  String get gallerySectionDialog;

  /// Titre de l'écran Réglages (US15).
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// Réglages : titre de groupe.
  ///
  /// In fr, this message translates to:
  /// **'Contenu'**
  String get settingsGroupContent;

  /// Réglages : titre de groupe.
  ///
  /// In fr, this message translates to:
  /// **'Lecture'**
  String get settingsGroupPlayback;

  /// Réglages : titre de groupe.
  ///
  /// In fr, this message translates to:
  /// **'Affichage'**
  String get settingsGroupDisplay;

  /// Réglages : titre de groupe (PC).
  ///
  /// In fr, this message translates to:
  /// **'Stockage'**
  String get settingsGroupStorage;

  /// Réglages : titre de groupe (PC).
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get settingsGroupPrivacy;

  /// Réglages : titre de groupe (mobile).
  ///
  /// In fr, this message translates to:
  /// **'Stockage et confidentialité'**
  String get settingsGroupStoragePrivacy;

  /// Réglages : titre de groupe.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get settingsGroupAbout;

  /// Réglages : sous-titre de la ligne Sources.
  ///
  /// In fr, this message translates to:
  /// **'Playlists M3U et comptes Xtream'**
  String get settingsSourcesSubtitle;

  /// Réglages : nombre de sources actives.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucune active} =1{1 active} other{{count} actives}}'**
  String settingsSourcesActive(int count);

  /// Réglage de la mémoire tampon de lecture.
  ///
  /// In fr, this message translates to:
  /// **'Mémoire tampon'**
  String get settingsBuffer;

  /// Durée de la mémoire tampon, en secondes.
  ///
  /// In fr, this message translates to:
  /// **'{seconds} s'**
  String settingsBufferValue(int seconds);

  /// Explication du choix de la mémoire tampon.
  ///
  /// In fr, this message translates to:
  /// **'Plus de mémoire tampon : moins de coupures, mais une reprise plus lente après une coupure. S\'applique à la lecture suivante.'**
  String get settingsBufferText;

  /// Réglage du User-Agent par défaut (PC).
  ///
  /// In fr, this message translates to:
  /// **'User-Agent par défaut'**
  String get settingsUserAgent;

  /// Sous-titre du User-Agent par défaut.
  ///
  /// In fr, this message translates to:
  /// **'Utilisé si la source n\'en définit pas'**
  String get settingsUserAgentSubtitle;

  /// Réglage du Referer par défaut (PC).
  ///
  /// In fr, this message translates to:
  /// **'Referer par défaut'**
  String get settingsReferer;

  /// Referer par défaut vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get settingsRefererNone;

  /// Réglage des en-têtes par défaut (mobile) et titre du dialogue.
  ///
  /// In fr, this message translates to:
  /// **'En-têtes HTTP par défaut'**
  String get settingsHeaders;

  /// Texte du dialogue des en-têtes par défaut.
  ///
  /// In fr, this message translates to:
  /// **'Envoyés pour toute source et chaîne qui n\'en définit pas.'**
  String get settingsHeadersText;

  /// Libellé du champ User-Agent.
  ///
  /// In fr, this message translates to:
  /// **'User-Agent'**
  String get settingsUserAgentField;

  /// Aide du champ User-Agent : valeur par défaut.
  ///
  /// In fr, this message translates to:
  /// **'Vide : {value}'**
  String settingsUserAgentHint(String value);

  /// Libellé du champ Referer.
  ///
  /// In fr, this message translates to:
  /// **'Referer'**
  String get settingsRefererField;

  /// Texte d'exemple du champ Referer vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get settingsRefererPlaceholder;

  /// Aide du champ Referer.
  ///
  /// In fr, this message translates to:
  /// **'Vide : aucun Referer'**
  String get settingsRefererHint;

  /// Réglage de la langue audio préférée.
  ///
  /// In fr, this message translates to:
  /// **'Langue audio préférée'**
  String get settingsAudioLanguage;

  /// Langue audio par défaut : celle de l'app.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l\'app'**
  String get settingsAudioLanguageApp;

  /// Explication du choix de la langue audio.
  ///
  /// In fr, this message translates to:
  /// **'Piste choisie au démarrage de la lecture, si le flux la propose.'**
  String get settingsAudioLanguageText;

  /// Réglage du thème.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsTheme;

  /// Thème sombre.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get settingsThemeDark;

  /// Thème clair.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get settingsThemeLight;

  /// Thème du système.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get settingsThemeSystem;

  /// Réglage de la langue de l'app.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// Langue du système.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get settingsLanguageSystem;

  /// Taille du cache des logos et affiches.
  ///
  /// In fr, this message translates to:
  /// **'Cache des images'**
  String get settingsImageCache;

  /// Action qui vide le cache des images.
  ///
  /// In fr, this message translates to:
  /// **'Vider le cache'**
  String get settingsClearCache;

  /// Toast après « Vider le cache ».
  ///
  /// In fr, this message translates to:
  /// **'{size} libérés'**
  String settingsCacheCleared(String size);

  /// Toast d'échec de « Vider le cache ».
  ///
  /// In fr, this message translates to:
  /// **'Impossible de vider le cache. Réessayez.'**
  String get settingsCacheClearFailed;

  /// Taille en mégaoctets.
  ///
  /// In fr, this message translates to:
  /// **'{value} Mo'**
  String settingsSizeMb(String value);

  /// Taille en kilooctets.
  ///
  /// In fr, this message translates to:
  /// **'{value} Ko'**
  String settingsSizeKb(String value);

  /// Réglage des rapports de plantage locaux.
  ///
  /// In fr, this message translates to:
  /// **'Rapports de plantage'**
  String get settingsCrashReports;

  /// Sous-titre des rapports de plantage.
  ///
  /// In fr, this message translates to:
  /// **'Désactivés par défaut. Gardés sur cet appareil, rien n\'est envoyé.'**
  String get settingsCrashReportsSubtitle;

  /// Accès aux rapports de plantage enregistrés.
  ///
  /// In fr, this message translates to:
  /// **'Voir les rapports'**
  String get settingsCrashReportsView;

  /// Nombre de rapports de plantage enregistrés.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun} =1{1 rapport} other{{count} rapports}}'**
  String settingsCrashReportsCount(int count);

  /// Version de l'app.
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// Ouvre l'écran des licences.
  ///
  /// In fr, this message translates to:
  /// **'Licences open source'**
  String get settingsLicenses;

  /// Mention sous « À propos ».
  ///
  /// In fr, this message translates to:
  /// **'DAStv ne fournit aucun contenu.'**
  String get settingsNoContent;

  /// Mention sous « À propos » sur mobile, avec la version.
  ///
  /// In fr, this message translates to:
  /// **'DAStv {version} · ne fournit aucun contenu.'**
  String settingsNoContentWithVersion(String version);

  /// Titre de l'écran des rapports de plantage.
  ///
  /// In fr, this message translates to:
  /// **'Rapports de plantage'**
  String get crashReportsTitle;

  /// État vide des rapports de plantage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun rapport'**
  String get crashReportsEmptyTitle;

  /// Texte de l'état vide des rapports.
  ///
  /// In fr, this message translates to:
  /// **'Si l\'app plante, le rapport apparaîtra ici. Il reste sur cet appareil.'**
  String get crashReportsEmptyText;

  /// Note sous la liste des rapports.
  ///
  /// In fr, this message translates to:
  /// **'Les 5 derniers rapports restent sur cet appareil, adresses et identifiants masqués. Rien n\'est envoyé sans vous.'**
  String get crashReportsNote;

  /// Titre du dialogue d'un rapport.
  ///
  /// In fr, this message translates to:
  /// **'Rapport de plantage'**
  String get crashReportTitle;

  /// Ouvre un ticket GitHub pré-rempli dans le navigateur.
  ///
  /// In fr, this message translates to:
  /// **'Signaler sur GitHub'**
  String get crashReportGitHub;

  /// Copie le rapport dans le presse-papiers.
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get crashReportCopy;

  /// Toast après la copie d'un rapport.
  ///
  /// In fr, this message translates to:
  /// **'Rapport copié'**
  String get crashReportCopied;

  /// Ferme le dialogue d'un rapport.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get crashReportClose;

  /// Toast si le navigateur ne s'ouvre pas.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir le navigateur. Copiez le rapport à la place.'**
  String get crashReportOpenFailed;

  /// Galerie : titre de section.
  ///
  /// In fr, this message translates to:
  /// **'Groupe de réglages'**
  String get gallerySectionSettingsGroup;

  /// Réglages › À propos : vérifie si une nouvelle version est publiée (US17).
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une mise à jour'**
  String get settingsCheckUpdate;

  /// Valeur de la ligne « Rechercher une mise à jour » pendant la vérification.
  ///
  /// In fr, this message translates to:
  /// **'Recherche…'**
  String get settingsCheckingUpdate;

  /// Titre du dialogue de mise à jour.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle version disponible'**
  String get updateAvailableTitle;

  /// Texte du dialogue de mise à jour.
  ///
  /// In fr, this message translates to:
  /// **'DAStv {latest} est disponible. Vous utilisez la {current}.'**
  String updateAvailableText(String latest, String current);

  /// Ouvre la page de la release dans le navigateur.
  ///
  /// In fr, this message translates to:
  /// **'Voir la nouvelle version'**
  String get updateOpenRelease;

  /// Ferme le dialogue de mise à jour ; il revient le lendemain.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get updateLater;

  /// Toast après une vérification manuelle sans nouvelle version.
  ///
  /// In fr, this message translates to:
  /// **'DAStv est à jour (version {version}).'**
  String updateUpToDate(String version);

  /// Toast d'erreur après une vérification manuelle.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de vérifier les mises à jour. Vérifiez la connexion.'**
  String get updateCheckFailed;

  /// Toast si la page de la release ne s'ouvre pas.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir le navigateur.'**
  String get updateOpenFailed;

  /// Outils de développement : vérifie les mises à jour contre les prereleases, comme une version 0.0.0.
  ///
  /// In fr, this message translates to:
  /// **'Essai de mise à jour (prereleases)'**
  String get devUpdateTrial;

  /// Écran Bienvenue : carte (PC) et bouton (mobile) d'ajout d'un compte Xtream (US05).
  ///
  /// In fr, this message translates to:
  /// **'Compte Xtream Codes'**
  String get welcomeChoiceXtream;

  /// Écran Bienvenue PC : description de la carte « Compte Xtream Codes ».
  ///
  /// In fr, this message translates to:
  /// **'Serveur, identifiant et mot de passe de votre fournisseur.'**
  String get welcomeChoiceXtreamText;

  /// Segment : compte Xtream Codes (US05).
  ///
  /// In fr, this message translates to:
  /// **'Xtream Codes'**
  String get addSourceTypeXtream;

  /// Segment mobile (MO-02) : playlist en ligne.
  ///
  /// In fr, this message translates to:
  /// **'M3U'**
  String get addSourceTypeM3uShort;

  /// Segment mobile (MO-02) : compte Xtream Codes.
  ///
  /// In fr, this message translates to:
  /// **'Xtream'**
  String get addSourceTypeXtreamShort;

  /// Segment mobile (MO-02) : fichier sur l'appareil.
  ///
  /// In fr, this message translates to:
  /// **'Fichier'**
  String get addSourceTypeFileShort;

  /// Ajout Xtream (PC-02) : où vont les identifiants (RG6).
  ///
  /// In fr, this message translates to:
  /// **'Les identifiants restent sur cet appareil, dans le coffre sécurisé du système.'**
  String get addSourceXtreamIntro;

  /// Ajout Xtream mobile (MO-02) : où vont les identifiants (RG6).
  ///
  /// In fr, this message translates to:
  /// **'Les identifiants restent sur ce téléphone, dans le trousseau sécurisé.'**
  String get addSourceXtreamIntroMobile;

  /// Ajout Xtream : champ adresse du serveur.
  ///
  /// In fr, this message translates to:
  /// **'Serveur'**
  String get addSourceServer;

  /// Ajout Xtream : champ identifiant.
  ///
  /// In fr, this message translates to:
  /// **'Identifiant'**
  String get addSourceUsername;

  /// Ajout Xtream : champ mot de passe.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get addSourcePassword;

  /// Ajout Xtream : texte indicatif du champ guide.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser le guide du fournisseur (xmltv.php)'**
  String get addSourceXtreamEpgPlaceholder;

  /// Ajout et modification Xtream : aide du champ guide.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour utiliser le guide fourni par le serveur.'**
  String get addSourceXtreamEpgHint;

  /// Ajout Xtream PC (PC-02) : bouton principal.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get addSourceConnect;

  /// Ajout Xtream : lecture du compte.
  ///
  /// In fr, this message translates to:
  /// **'Connexion au serveur…'**
  String get importConnecting;

  /// Ajout Xtream : téléchargement du catalogue live.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement des chaînes…'**
  String get importDownloadingChannels;

  /// Ajout ou rafraîchissement d'une source (Xtream xmltv.php, M3U url-tvg ou champ Guide) : import du guide.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement du guide des programmes…'**
  String get importGuide;

  /// Toast de fin d'import d'une source : programmes du guide gardés.
  ///
  /// In fr, this message translates to:
  /// **'guide : {count, plural, =0{aucun programme} =1{1 programme} other{{count} programmes}}'**
  String importDoneGuide(int count);

  /// Toast de fin d'import d'une source : le guide n'a pas pu être importé.
  ///
  /// In fr, this message translates to:
  /// **'guide indisponible'**
  String get importDoneGuideFailed;

  /// Ajout Xtream : adresse du serveur vide ou illisible.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez l\'adresse du serveur, par exemple http://fournisseur.exemple:8080.'**
  String get errorServerInvalid;

  /// Ajout Xtream : identifiant vide.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez l\'identifiant fourni par votre opérateur.'**
  String get errorUsernameMissing;

  /// Ajout Xtream : mot de passe vide.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le mot de passe fourni par votre opérateur.'**
  String get errorPasswordMissing;

  /// Ajout Xtream : identifiants refusés, le serveur ne donne pas de message (décision US05).
  ///
  /// In fr, this message translates to:
  /// **'Identifiant ou mot de passe refusé par le serveur.'**
  String get errorXtreamRejected;

  /// Ajout Xtream : réponse inattendue du serveur.
  ///
  /// In fr, this message translates to:
  /// **'Ce serveur ne répond pas comme un serveur Xtream Codes. Vérifiez l\'adresse fournie par votre opérateur.'**
  String get errorNotXtream;

  /// Ajout Xtream : aucune chaîne live.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte ne contient aucune chaîne.'**
  String get errorXtreamEmpty;

  /// Source Xtream sans identifiants dans le coffre (restauration, changement d'appareil).
  ///
  /// In fr, this message translates to:
  /// **'Les identifiants de cette source ne sont plus sur cet appareil. Saisissez-les de nouveau.'**
  String get errorCredentialsMissing;

  /// Coffre du système inaccessible (trousseau verrouillé…).
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'utiliser le coffre sécurisé du système. Déverrouillez-le, puis réessayez.'**
  String get errorVault;

  /// Badge d'erreur d'une source Xtream : identifiants refusés.
  ///
  /// In fr, this message translates to:
  /// **'Identifiants refusés'**
  String get sourceErrorRejected;

  /// Badge d'erreur d'une source Xtream : réponse qui n'est pas celle d'un serveur Xtream.
  ///
  /// In fr, this message translates to:
  /// **'Réponse inattendue du serveur'**
  String get sourceErrorNotXtream;

  /// Badge d'erreur d'une source Xtream : identifiants absents du coffre.
  ///
  /// In fr, this message translates to:
  /// **'Identifiants manquants'**
  String get sourceErrorCredentialsMissing;

  /// Badge d'erreur : coffre du système inaccessible.
  ///
  /// In fr, this message translates to:
  /// **'Coffre inaccessible'**
  String get sourceErrorVault;

  /// Ligne d'une source Xtream (PC-03) : connexions simultanées.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 connexion max} other{{count} connexions max}}'**
  String sourceMaxConnections(int count);

  /// Ligne d'une source Xtream (PC-03) : date d'expiration du compte.
  ///
  /// In fr, this message translates to:
  /// **'Expire le {date}'**
  String sourceExpiresOn(String date);

  /// Ligne d'une source Xtream : compte expiré à cette date.
  ///
  /// In fr, this message translates to:
  /// **'Expiré le {date}'**
  String sourceExpiredOn(String date);

  /// Ligne d'une source Xtream : compte expiré, sans date.
  ///
  /// In fr, this message translates to:
  /// **'Compte expiré'**
  String get sourceAccountExpired;

  /// Ligne d'une source Xtream : compte banni ou désactivé par le fournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Compte suspendu'**
  String get sourceAccountSuspended;

  /// Modifier une source Xtream : texte indicatif du mot de passe.
  ///
  /// In fr, this message translates to:
  /// **'Inchangé'**
  String get editSourcePasswordKeep;

  /// Modifier une source Xtream : aide du mot de passe.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour garder le mot de passe actuel.'**
  String get editSourcePasswordHint;

  /// Lecteur : source Xtream sans identifiants dans le coffre.
  ///
  /// In fr, this message translates to:
  /// **'Les identifiants de cette source ne sont plus sur cet appareil. Saisissez-les de nouveau dans Réglages › Sources.'**
  String get playerFailureCredentialsMissing;

  /// Durée d'un programme de moins d'une heure.
  ///
  /// In fr, this message translates to:
  /// **'{count} min'**
  String programmeMinutes(int count);

  /// Durée d'un programme d'une heure ou plus ; minutes sur deux chiffres.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h {minutes}'**
  String programmeHours(int hours, String minutes);

  /// Temps restant du programme en cours (hero de l'accueil).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 min restante} other{{count} min restantes}}'**
  String programmeRemainingMinutes(int count);

  /// Temps restant du programme en cours, une heure ou plus ; minutes sur deux chiffres.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h {minutes} restantes'**
  String programmeRemainingHours(int hours, String minutes);

  /// Aperçu PC de Direct : titre de la liste des programmes suivants.
  ///
  /// In fr, this message translates to:
  /// **'Ensuite sur {channel}'**
  String programmeNextOn(String channel);

  /// Lecteur direct : programme suivant sous la barre de temps.
  ///
  /// In fr, this message translates to:
  /// **'Ensuite {time} · {title}'**
  String programmeNext(String time, String title);

  /// Titre de l'écran Guide (PC).
  ///
  /// In fr, this message translates to:
  /// **'Guide des programmes'**
  String get guideTitle;

  /// Guide : revenir à l'heure courante.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant'**
  String get guideNow;

  /// Guide : jour précédent.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get guideYesterday;

  /// Guide : jour courant.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get guideToday;

  /// Guide et recherche : jour suivant.
  ///
  /// In fr, this message translates to:
  /// **'Demain'**
  String get guideTomorrow;

  /// Guide : nom du groupe de choix du jour, pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get guideDay;

  /// Guide : ligne d'une chaîne sans programme.
  ///
  /// In fr, this message translates to:
  /// **'Aucune information de programme'**
  String get guideNoInformation;

  /// Guide mobile : ligne d'une chaîne sans programme.
  ///
  /// In fr, this message translates to:
  /// **'Aucune information'**
  String get guideNoInformationShort;

  /// Guide PC : lancer la chaîne du programme sélectionné.
  ///
  /// In fr, this message translates to:
  /// **'Regarder'**
  String get guideWatch;

  /// Guide : aucune source n'a de guide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun guide des programmes'**
  String get guideEmptyTitle;

  /// Guide : explication quand aucune source n'a de guide.
  ///
  /// In fr, this message translates to:
  /// **'Vos sources ne fournissent pas encore de guide. Ajoutez l\'adresse d\'un guide XMLTV dans Réglages › Sources.'**
  String get guideEmptyText;

  /// Guide vide : ouvrir l'écran Sources.
  ///
  /// In fr, this message translates to:
  /// **'Gérer les sources'**
  String get guideManageSources;

  /// Guide : libellé d'un programme pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'{title}, {channel}, {range}'**
  String guideCellSemantics(String title, String channel, String range);

  /// Recherche : titre de la section des programmes.
  ///
  /// In fr, this message translates to:
  /// **'Programmes'**
  String get searchProgrammesSection;

  /// Recherche : chip de tous les résultats.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get searchFilterAll;

  /// Recherche : chip des chaînes.
  ///
  /// In fr, this message translates to:
  /// **'Chaînes'**
  String get searchFilterChannels;

  /// Recherche : chip des programmes.
  ///
  /// In fr, this message translates to:
  /// **'Programmes'**
  String get searchFilterProgrammes;

  /// Fiche d'une source : elle a un guide des programmes importé.
  ///
  /// In fr, this message translates to:
  /// **'Guide : fournisseur'**
  String get sourceGuideProvider;

  /// Recherche : badge DIRECT d'un programme en cours (affiché en capitales).
  ///
  /// In fr, this message translates to:
  /// **'Direct'**
  String get searchLiveBadge;

  /// Recherche mobile : fin du programme en cours (« jusqu'à 21:45 »).
  ///
  /// In fr, this message translates to:
  /// **'jusqu\'à {time}'**
  String programmeUntil(String time);

  /// Recherche : libellé lu d'un programme trouvé.
  ///
  /// In fr, this message translates to:
  /// **'{title}, {channel}, {when}'**
  String searchProgrammeSemantics(String title, String channel, String when);

  /// Galerie : section de la grille du guide.
  ///
  /// In fr, this message translates to:
  /// **'Guide des programmes'**
  String get gallerySectionEpg;

  /// Galerie : deuxième programme fictif d'exemple.
  ///
  /// In fr, this message translates to:
  /// **'Le grand débat'**
  String get gallerySampleProgramNext;

  /// Galerie : programme documentaire fictif d'exemple.
  ///
  /// In fr, this message translates to:
  /// **'Les Sommets du monde'**
  String get gallerySampleProgramDoc;

  /// Galerie : description fictive d'un programme.
  ///
  /// In fr, this message translates to:
  /// **'Au Népal, une équipe de guides prépare l\'ascension la plus tardive de la saison.'**
  String get gallerySampleProgramDesc;

  /// Libellé de la barre de progression d'une source pendant l'import de son guide (PC-03).
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour du guide…'**
  String get sourceStatusUpdatingGuide;

  /// Ajout et modification d'une source : choisir un guide XMLTV sur l'appareil (US04).
  ///
  /// In fr, this message translates to:
  /// **'Choisir un fichier…'**
  String get addSourceGuideChooseFile;

  /// Ajout et modification d'une source : ne plus utiliser le guide local choisi.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get addSourceGuideRemoveFile;

  /// Ajout et modification d'une source : rappel sous le guide local.
  ///
  /// In fr, this message translates to:
  /// **'Ce guide ne se met pas à jour tout seul : choisissez de nouveau le fichier pour le rafraîchir.'**
  String get addSourceGuideFileHint;

  /// Ajout d'une source : import du guide local choisi.
  ///
  /// In fr, this message translates to:
  /// **'Lecture du guide des programmes…'**
  String get importGuideFile;

  /// Fiche d'une source : son guide vient d'un fichier choisi sur l'appareil.
  ///
  /// In fr, this message translates to:
  /// **'Guide : fichier local'**
  String get sourceGuideLocal;

  /// Fiche d'une source : badge quand le guide local choisi n'a pas pu être lu.
  ///
  /// In fr, this message translates to:
  /// **'Guide illisible'**
  String get sourceGuideUnreadable;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Guide des programmes'**
  String get settingsGuide;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Par défaut'**
  String get settingsGuideOn;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Sources seules'**
  String get settingsGuideOff;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Guide par défaut'**
  String get defaultGuideTitle;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Un guide public, mis à jour chaque jour, pour les chaînes dont la source n\'a pas de guide. Il vient d\'epgshare01, un service tiers qui reçoit l\'adresse IP de l\'appareil à chaque mise à jour.'**
  String get defaultGuideText;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Environ 200 Mo par jour, app ouverte'**
  String get defaultGuideToggleSubtitle;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Adresse du guide'**
  String get defaultGuideUrl;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Fichier XMLTV, .xml ou .xml.gz. Laissez vide pour reprendre l\'adresse proposée.'**
  String get defaultGuideUrlHint;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Autoriser les données mobiles'**
  String get defaultGuideMobileData;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Sinon, la mise à jour attend le Wi-Fi'**
  String get defaultGuideMobileDataSubtitle;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour maintenant'**
  String get defaultGuideUpdateNow;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour… {percent}'**
  String defaultGuideUpdating(String percent);

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour…'**
  String get defaultGuideUpdatingUnknown;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'En attente du Wi-Fi'**
  String get defaultGuideWaitingWifi;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Dernière mise à jour en échec'**
  String get defaultGuideFailed;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Pas encore mis à jour'**
  String get defaultGuideNever;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun programme} =1{1 programme} other{{count} programmes}}'**
  String defaultGuideProgrammes(int count);

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Ajouter le guide par défaut ?'**
  String get defaultGuideOfferTitle;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Un guide public, mis à jour chaque jour, pour les chaînes dont la source n\'a pas de guide : environ 200 Mo par jour, en Wi-Fi. Il vient d\'epgshare01, un service tiers. Modifiable dans Réglages.'**
  String get defaultGuideOfferText;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get defaultGuideOfferAccept;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get defaultGuideOfferLater;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Activer le guide par défaut'**
  String get guideEnableDefault;

  /// Guide par défaut (US04, ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Guide : par défaut'**
  String get sourceGuideDefault;

  /// Ferme un dialogue (guide par défaut)
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get actionClose;

  /// Raison de l'échec du guide par défaut (ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Échec : guide injoignable'**
  String get defaultGuideFailedDownload;

  /// Raison de l'échec du guide par défaut (ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Échec : ce n\'est pas un guide XMLTV'**
  String get defaultGuideFailedInvalid;

  /// Raison de l'échec du guide par défaut (ADR 0026)
  ///
  /// In fr, this message translates to:
  /// **'Échec : enregistrement impossible'**
  String get defaultGuideFailedStorage;

  /// Toast de fin d'import : nombre de films importés (US06).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 film} other{{count} films}}'**
  String importDoneMovies(int count);

  /// Écran Films : champ de recherche.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un film'**
  String get moviesSearch;

  /// Écran Films : chip des films ajoutés par leur source depuis un mois au plus, les derniers d'abord ; absent s'il n'y en a aucun.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutés récemment'**
  String get moviesRecent;

  /// Écran Films : chip de tout le catalogue, les derniers ajoutés d'abord (même ordre qu'« Ajoutés récemment », sans la limite d'un mois).
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get moviesAll;

  /// Écran Films : chip des films favoris.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get moviesFavorites;

  /// Écran Films : chip des films sans catégorie.
  ///
  /// In fr, this message translates to:
  /// **'Sans catégorie'**
  String get moviesUncategorized;

  /// Écran Films : nom du groupe de chips pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Catégories de films'**
  String get moviesCategories;

  /// Écran Films : titre du choix du genre.
  ///
  /// In fr, this message translates to:
  /// **'Genre'**
  String get moviesGenre;

  /// Écran Films : titre du choix de l'année.
  ///
  /// In fr, this message translates to:
  /// **'Année'**
  String get moviesYear;

  /// Écran Films : aucun filtre de genre.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get moviesAllGenres;

  /// Écran Films : aucun filtre d'année.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get moviesAllYears;

  /// Écran Films : bouton du filtre de genre.
  ///
  /// In fr, this message translates to:
  /// **'Genre : {value}'**
  String moviesGenreFilter(String value);

  /// Écran Films : bouton du filtre d'année.
  ///
  /// In fr, this message translates to:
  /// **'Année : {value}'**
  String moviesYearFilter(String value);

  /// Écran Films : compteur des films du chip et des filtres.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun titre} =1{1 titre} other{{count} titres}}'**
  String moviesCount(int count);

  /// Écran Films : recherche sans résultat, titre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun film trouvé'**
  String get moviesNoResultsTitle;

  /// Écran Films : recherche sans résultat, texte.
  ///
  /// In fr, this message translates to:
  /// **'Aucun titre ne contient « {query} ».'**
  String moviesNoResultsText(String query);

  /// Écran Films : aucun film pour ce chip ou ces filtres.
  ///
  /// In fr, this message translates to:
  /// **'Aucun film'**
  String get moviesNoMatchTitle;

  /// Écran Films : filtres sans résultat.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre genre ou une autre année.'**
  String get moviesNoMatchText;

  /// Écran Films : chip Favoris vide, titre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun film favori'**
  String get moviesNoFavoritesTitle;

  /// Écran Films : chip Favoris vide, texte.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un film aux favoris depuis sa fiche.'**
  String get moviesNoFavoritesText;

  /// Badge d'un film sorti il y a un mois au plus.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get movieNew;

  /// Type de contenu : légende « Film · 2024 ».
  ///
  /// In fr, this message translates to:
  /// **'Film'**
  String get movieKind;

  /// Durée d'un film de moins d'une heure.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String movieDurationMinutes(int minutes);

  /// Durée d'un film : heures et minutes sur deux chiffres (« 1 h 48 »).
  ///
  /// In fr, this message translates to:
  /// **'{hours} h {minutes}'**
  String movieDurationHours(int hours, String minutes);

  /// Note du film sur 10.
  ///
  /// In fr, this message translates to:
  /// **'Note {value}'**
  String movieRating(String value);

  /// Fiche film : bouton de la bande-annonce.
  ///
  /// In fr, this message translates to:
  /// **'Bande-annonce'**
  String get movieTrailer;

  /// Fiche film : aucune application n'a pu ouvrir la bande-annonce.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir la bande-annonce.'**
  String get movieTrailerFailed;

  /// Fiche film : titre de la section du synopsis.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get movieAbout;

  /// Fiche film : réalisateur.
  ///
  /// In fr, this message translates to:
  /// **'Réalisation'**
  String get movieDirector;

  /// Fiche film : acteurs.
  ///
  /// In fr, this message translates to:
  /// **'Avec'**
  String get movieCast;

  /// Fiche film : genre.
  ///
  /// In fr, this message translates to:
  /// **'Genre'**
  String get movieGenre;

  /// Fiche film : source du film.
  ///
  /// In fr, this message translates to:
  /// **'Source'**
  String get movieSource;

  /// Fiche film : rangée des films de la même catégorie.
  ///
  /// In fr, this message translates to:
  /// **'Dans la même catégorie'**
  String get movieSameCategory;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Action'**
  String get genreAction;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Aventure'**
  String get genreAdventure;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Animation'**
  String get genreAnimation;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Comédie'**
  String get genreComedy;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Policier'**
  String get genreCrime;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Documentaire'**
  String get genreDocumentary;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Drame'**
  String get genreDrama;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Famille'**
  String get genreFamily;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Fantastique'**
  String get genreFantasy;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Histoire'**
  String get genreHistory;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Horreur'**
  String get genreHorror;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Musique'**
  String get genreMusic;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Romance'**
  String get genreRomance;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Science-fiction'**
  String get genreScienceFiction;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Thriller'**
  String get genreThriller;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Guerre'**
  String get genreWar;

  /// Genre de film.
  ///
  /// In fr, this message translates to:
  /// **'Western'**
  String get genreWestern;

  /// Lecteur VOD : bouton −10 s.
  ///
  /// In fr, this message translates to:
  /// **'Reculer de 10 secondes'**
  String get playerBack10;

  /// Lecteur VOD : bouton +10 s.
  ///
  /// In fr, this message translates to:
  /// **'Avancer de 10 secondes'**
  String get playerForward10;

  /// Lecteur VOD : barre de temps, pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Position de lecture'**
  String get playerPosition;

  /// Lecteur VOD : position lue par les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'{elapsed} sur {total}'**
  String playerPositionValue(String elapsed, String total);

  /// Recherche : chip des films.
  ///
  /// In fr, this message translates to:
  /// **'Films'**
  String get searchFilterMovies;

  /// Recherche globale : titre de la section des films trouvés.
  ///
  /// In fr, this message translates to:
  /// **'Films'**
  String get searchMoviesSection;

  /// Réglages : préfixes des groupes classés hors du direct (RG7).
  ///
  /// In fr, this message translates to:
  /// **'Préfixes films et séries'**
  String get settingsVodPrefixes;

  /// Réglages : sous-titre des préfixes films et séries.
  ///
  /// In fr, this message translates to:
  /// **'Groupes classés hors du direct'**
  String get settingsVodPrefixesSubtitle;

  /// Réglages : explication des préfixes.
  ///
  /// In fr, this message translates to:
  /// **'Les groupes d\'une playlist M3U qui commencent par l\'un de ces mots sont classés en films et séries. Pris en compte au prochain rafraîchissement des sources.'**
  String get settingsVodPrefixesText;

  /// Réglages : champ des préfixes.
  ///
  /// In fr, this message translates to:
  /// **'Préfixes'**
  String get settingsVodPrefixesField;

  /// Réglages : aide du champ des préfixes.
  ///
  /// In fr, this message translates to:
  /// **'Séparés par des virgules. Vide : les préfixes par défaut.'**
  String get settingsVodPrefixesHint;

  /// Réglages : taille du cache d'images sur sa limite (« 312 Mo sur 500 Mo »).
  ///
  /// In fr, this message translates to:
  /// **'{used} sur {limit}'**
  String settingsImageCacheUsage(String used, String limit);

  /// Réglages : plafond du cache d'images (RG11).
  ///
  /// In fr, this message translates to:
  /// **'Limite du cache'**
  String get settingsImageCacheLimit;

  /// Réglages : explication de la limite du cache.
  ///
  /// In fr, this message translates to:
  /// **'Au-delà, les images les moins récemment vues sont effacées.'**
  String get settingsImageCacheLimitText;

  /// Taille en gigaoctets.
  ///
  /// In fr, this message translates to:
  /// **'{value} Go'**
  String settingsSizeGb(int value);

  /// Galerie : section des affiches (US06).
  ///
  /// In fr, this message translates to:
  /// **'Affiche'**
  String get gallerySectionPoster;

  /// Galerie : section de la barre de temps du lecteur VOD (US06).
  ///
  /// In fr, this message translates to:
  /// **'Barre de temps VOD'**
  String get gallerySectionVodScrubber;

  /// Toast de fin d'import : séries importées (US07).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 série} other{{count} séries}}'**
  String importDoneSeries(int count);

  /// Réglages › Lecture : enchaîner les épisodes (US07).
  ///
  /// In fr, this message translates to:
  /// **'Épisode suivant automatique'**
  String get settingsAutoNextEpisode;

  /// Vidéothèque mobile : nom du segment Films / Séries (MO-08).
  ///
  /// In fr, this message translates to:
  /// **'Catalogue'**
  String get libraryCatalog;

  /// Écran Séries : champ de recherche.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une série'**
  String get seriesSearch;

  /// Écran Séries : nombre de séries affichées.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune série} =1{1 série} other{{count} séries}}'**
  String seriesCount(int count);

  /// Écran Séries : chip de toutes les séries.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get seriesAll;

  /// Écran Séries : chip des séries dont un épisode a été regardé, les dernières regardées d'abord.
  ///
  /// In fr, this message translates to:
  /// **'Vues récemment'**
  String get seriesWatched;

  /// Écran Séries : nom des chips, pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Catégories de séries'**
  String get seriesCategories;

  /// Écran Séries : recherche sans résultat.
  ///
  /// In fr, this message translates to:
  /// **'Aucune série trouvée'**
  String get seriesNoResultsTitle;

  /// Écran Séries : chip Favoris vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune série favorite'**
  String get seriesNoFavoritesTitle;

  /// Écran Séries : chip Favoris vide, explication.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une série aux favoris depuis sa fiche.'**
  String get seriesNoFavoritesText;

  /// Écran Séries : chip sans série.
  ///
  /// In fr, this message translates to:
  /// **'Aucune série'**
  String get seriesNoMatchTitle;

  /// Recherche : légende d'une affiche de série.
  ///
  /// In fr, this message translates to:
  /// **'Série'**
  String get seriesKind;

  /// Nombre de saisons d'une série.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 saison} other{{count} saisons}}'**
  String seriesSeasons(int count);

  /// Nombre d'épisodes d'une série ou d'une saison.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun épisode} =1{1 épisode} other{{count} épisodes}}'**
  String seriesEpisodes(int count);

  /// Fiche série : épisodes vus de la saison (« 3 vus »).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 vu} other{{count} vus}}'**
  String seriesSeenCount(int count);

  /// Saison d'une série.
  ///
  /// In fr, this message translates to:
  /// **'Saison {season}'**
  String seriesSeason(int season);

  /// Fiche série : nom du choix de la saison, pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Saison'**
  String get seriesSeasonPicker;

  /// Fiche série : lancer le prochain épisode (« Lecture S1 · É5 »).
  ///
  /// In fr, this message translates to:
  /// **'Lecture {code}'**
  String seriesPlayEpisode(String code);

  /// Fiche série : épisodes demandés au fournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des épisodes…'**
  String get seriesLoadingEpisodes;

  /// Fiche série : aucun épisode connu.
  ///
  /// In fr, this message translates to:
  /// **'Aucun épisode pour l\'instant.'**
  String get seriesNoEpisodes;

  /// Épisode sans titre, ou numéro dans le lecteur.
  ///
  /// In fr, this message translates to:
  /// **'Épisode {number}'**
  String episodeNumber(int number);

  /// Ligne d'épisode : numéro et titre (« 4. La frontière »).
  ///
  /// In fr, this message translates to:
  /// **'{number}. {title}'**
  String episodeListTitle(int number, String title);

  /// Saison et épisode abrégés (« S1 · É5 »).
  ///
  /// In fr, this message translates to:
  /// **'S{season} · É{number}'**
  String episodeCode(int season, int number);

  /// Épisode vu à plus de 90 % (RG9).
  ///
  /// In fr, this message translates to:
  /// **'Vu'**
  String get episodeSeen;

  /// Lecteur : liste des épisodes de la saison (PC-12).
  ///
  /// In fr, this message translates to:
  /// **'Épisodes'**
  String get playerEpisodes;

  /// Carte « Épisode suivant » : compte à rebours.
  ///
  /// In fr, this message translates to:
  /// **'Épisode suivant dans {seconds} s'**
  String upNextCountdown(int seconds);

  /// Carte « Épisode suivant » : lancer tout de suite.
  ///
  /// In fr, this message translates to:
  /// **'Lire maintenant'**
  String get upNextPlayNow;

  /// Recherche : chip des séries.
  ///
  /// In fr, this message translates to:
  /// **'Séries'**
  String get searchFilterSeries;

  /// Recherche globale : titre de la section des films et séries trouvés.
  ///
  /// In fr, this message translates to:
  /// **'Films et séries'**
  String get searchMoviesAndSeriesSection;

  /// Galerie : section des épisodes.
  ///
  /// In fr, this message translates to:
  /// **'Épisode'**
  String get gallerySectionEpisode;

  /// Galerie : section de la carte « Épisode suivant ».
  ///
  /// In fr, this message translates to:
  /// **'Épisode suivant'**
  String get gallerySectionUpNext;

  /// Rangée des films et épisodes entamés (US08).
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get resumeTitle;

  /// Reprendre un contenu entamé à sa position (« Reprendre à 42:10 »).
  ///
  /// In fr, this message translates to:
  /// **'Reprendre à {time}'**
  String resumeAt(String time);

  /// Relancer un contenu entamé depuis le début.
  ///
  /// In fr, this message translates to:
  /// **'Depuis le début'**
  String get resumeFromStart;

  /// Choix de reprise d'un contenu entamé (MO-09).
  ///
  /// In fr, this message translates to:
  /// **'Reprendre la lecture ?'**
  String get resumePromptTitle;

  /// Choix de reprise : position et durée (« 42:10 sur 1 h 44 »).
  ///
  /// In fr, this message translates to:
  /// **'Vous vous êtes arrêté à {time} sur {duration}.'**
  String resumePromptText(String time, String duration);

  /// Choix de reprise, durée inconnue.
  ///
  /// In fr, this message translates to:
  /// **'Vous vous êtes arrêté à {time}.'**
  String resumePromptTextNoDuration(String time);

  /// Fiche film : avancement sous la description (« 42:10 sur 1 h 44 »).
  ///
  /// In fr, this message translates to:
  /// **'{time} sur {duration}'**
  String resumeProgress(String time, String duration);

  /// Fiche série : reprendre l'épisode entamé (« Reprendre S1 · É4 »).
  ///
  /// In fr, this message translates to:
  /// **'Reprendre {code}'**
  String seriesResumeEpisode(String code);

  /// Rangée « Reprendre » de l'Accueil : carte d'un film.
  ///
  /// In fr, this message translates to:
  /// **'Film'**
  String get resumeKindMovie;

  /// Galerie : section des cartes média.
  ///
  /// In fr, this message translates to:
  /// **'Carte média'**
  String get gallerySectionMediaCard;

  /// Galerie : section des widgets focalisables en format TV, au repos puis focalisés (T09).
  ///
  /// In fr, this message translates to:
  /// **'Focus TV'**
  String get gallerySectionTvFocus;

  /// Galerie : état d'un widget non focalisé.
  ///
  /// In fr, this message translates to:
  /// **'Au repos'**
  String get galleryStateRest;

  /// Jumelage TV (TV-01) : titre du bloc QR code.
  ///
  /// In fr, this message translates to:
  /// **'Depuis votre téléphone'**
  String get pairingTitle;

  /// Jumelage TV : explication sous le titre.
  ///
  /// In fr, this message translates to:
  /// **'Scannez le code avec l\'appareil photo, puis collez l\'URL de votre playlist ou vos identifiants Xtream.'**
  String get pairingText;

  /// Jumelage TV : avant l'adresse en clair.
  ///
  /// In fr, this message translates to:
  /// **'Ou ouvrez cette adresse sur un appareil du même réseau Wi-Fi'**
  String get pairingAddressIntro;

  /// Jumelage TV : avant le code à 6 chiffres.
  ///
  /// In fr, this message translates to:
  /// **'et entrez le code'**
  String get pairingCodeIntro;

  /// Jumelage TV : libellé du QR code pour les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'QR code de jumelage'**
  String get pairingQrLabel;

  /// Jumelage TV : code lu chiffre par chiffre par les lecteurs d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Code de jumelage : {code}'**
  String pairingCodeLabel(String code);

  /// Jumelage TV : serveur en cours de démarrage.
  ///
  /// In fr, this message translates to:
  /// **'Préparation du jumelage…'**
  String get pairingStarting;

  /// Jumelage TV : une requête est arrivée.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone connecté. En attente de l\'envoi…'**
  String get pairingPhoneSeen;

  /// Jumelage TV : aucune connexion après 60 s.
  ///
  /// In fr, this message translates to:
  /// **'Toujours rien reçu. Vérifiez que le téléphone est sur le même Wi-Fi que la TV : les réseaux invités et certaines box bloquent les échanges entre appareils. Vous pouvez aussi saisir la source avec la télécommande.'**
  String get pairingNetworkHint;

  /// Jumelage TV : aucune adresse locale.
  ///
  /// In fr, this message translates to:
  /// **'La TV n\'est connectée à aucun réseau local. Saisissez la source avec la télécommande.'**
  String get pairingNoNetwork;

  /// Jumelage TV : le serveur n'a pas démarré.
  ///
  /// In fr, this message translates to:
  /// **'Le jumelage n\'a pas pu démarrer. Réessayez ou saisissez la source avec la télécommande.'**
  String get pairingUnavailable;

  /// Jumelage TV : arrêt pour inactivité (RG12).
  ///
  /// In fr, this message translates to:
  /// **'Jumelage arrêté après 5 minutes sans activité.'**
  String get pairingExpired;

  /// Jumelage TV : 5 requêtes invalides.
  ///
  /// In fr, this message translates to:
  /// **'Jumelage arrêté après trop d\'essais invalides.'**
  String get pairingClosed;

  /// Jumelage TV : bouton qui relance le serveur.
  ///
  /// In fr, this message translates to:
  /// **'Relancer le jumelage'**
  String get pairingRestart;

  /// Jumelage TV : l'ajout envoyé par le téléphone a échoué.
  ///
  /// In fr, this message translates to:
  /// **'Ajout refusé : {message} Corrigez la saisie sur le téléphone.'**
  String pairingFailed(String message);

  /// Page du téléphone : ajout annulé à la télécommande.
  ///
  /// In fr, this message translates to:
  /// **'L\'ajout a été annulé sur la TV.'**
  String get pairingCancelledOnTv;

  /// TV-01, TV-02 : passer à la saisie à la télécommande.
  ///
  /// In fr, this message translates to:
  /// **'Saisir avec la télécommande'**
  String get tvRemoteEntry;

  /// TV-02 : revenir au jumelage.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser le téléphone à la place'**
  String get tvUsePhone;

  /// TV-01 : texte sous le titre.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez la playlist ou le compte fourni par votre opérateur. Le plus simple : depuis votre téléphone.'**
  String get welcomeTvText;

  /// Ajout de source TV, vue jumelage : texte sous le titre.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une playlist M3U ou un compte Xtream Codes. Le plus simple : depuis votre téléphone.'**
  String get addSourceTvText;

  /// TV-02 : sous le clavier à l'écran.
  ///
  /// In fr, this message translates to:
  /// **'Astuce : le clavier du système s\'ouvre si votre télécommande le permet.'**
  String get addSourceTvKeyboardTip;

  /// Clavier à l'écran TV : nom du groupe.
  ///
  /// In fr, this message translates to:
  /// **'Clavier'**
  String get tvKeyboardLabel;

  /// Clavier à l'écran : touche ⌫.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get tvKeyBackspace;

  /// Clavier à l'écran : touche ↵.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get tvKeyEnter;

  /// Clavier à l'écran : touche MAJ.
  ///
  /// In fr, this message translates to:
  /// **'Majuscules'**
  String get tvKeyShift;

  /// Clavier à l'écran : libellé de la touche majuscules.
  ///
  /// In fr, this message translates to:
  /// **'MAJ'**
  String get tvKeyShiftShort;

  /// Clavier à l'écran : touche 123.
  ///
  /// In fr, this message translates to:
  /// **'Chiffres et symboles'**
  String get tvKeySymbols;

  /// Clavier à l'écran : touche ABC.
  ///
  /// In fr, this message translates to:
  /// **'Lettres'**
  String get tvKeyLetters;

  /// Page du téléphone : titre de l'onglet.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une source à DAStv'**
  String get pairingPageTitle;

  /// Page du téléphone : saisie du code.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code de la TV'**
  String get pairingPageCodeHeading;

  /// Page du téléphone : aide de la saisie du code.
  ///
  /// In fr, this message translates to:
  /// **'Le code à 6 chiffres est affiché sur l\'écran de la TV, sous l\'adresse.'**
  String get pairingPageCodeText;

  /// Page du téléphone : libellé du champ code.
  ///
  /// In fr, this message translates to:
  /// **'Code à 6 chiffres'**
  String get pairingPageCodeField;

  /// Page du téléphone : bouton de la saisie du code.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get pairingPageCodeSubmit;

  /// Page du téléphone : code faux.
  ///
  /// In fr, this message translates to:
  /// **'Ce code ne correspond pas. Vérifiez le code affiché sur la TV.'**
  String get pairingPageCodeWrong;

  /// Page du téléphone : titre du formulaire.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une source sur la TV'**
  String get pairingPageFormHeading;

  /// Page du téléphone : aide du nom.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif. Sinon, la TV propose un nom.'**
  String get pairingPageNameHint;

  /// Page du téléphone : bouton d'envoi.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer à la TV'**
  String get pairingPageSubmit;

  /// Page du téléphone : bouton pendant l'envoi.
  ///
  /// In fr, this message translates to:
  /// **'Envoi… La TV ajoute la source.'**
  String get pairingPageSending;

  /// Page du téléphone : avertissement de sécurité (spec § Jumelage).
  ///
  /// In fr, this message translates to:
  /// **'Ces informations passent en clair sur votre réseau Wi-Fi. N\'envoyez pas vos identifiants depuis un Wi-Fi public.'**
  String get pairingPageWarning;

  /// Page du téléphone : confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Source ajoutée'**
  String get pairingPageDoneHeading;

  /// Page du téléphone : sous la confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez fermer cette page et reprendre la télécommande.'**
  String get pairingPageDoneText;

  /// Page du téléphone : jeton absent, faux ou déjà utilisé.
  ///
  /// In fr, this message translates to:
  /// **'Lien expiré'**
  String get pairingPageRefusedHeading;

  /// Page du téléphone : jeton refusé.
  ///
  /// In fr, this message translates to:
  /// **'Ce lien n\'est plus valable. Scannez le code affiché sur la TV, ou ouvrez l\'adresse et entrez le nouveau code.'**
  String get pairingPageRefusedText;

  /// Page du téléphone : un ajout est déjà en cours.
  ///
  /// In fr, this message translates to:
  /// **'Ajout en cours'**
  String get pairingPageBusyHeading;

  /// Page du téléphone : ajout déjà en cours.
  ///
  /// In fr, this message translates to:
  /// **'La TV ajoute déjà une source. Regardez l\'écran de la TV.'**
  String get pairingPageBusyText;

  /// Page du téléphone : trop d'essais invalides.
  ///
  /// In fr, this message translates to:
  /// **'Jumelage arrêté'**
  String get pairingPageClosedHeading;

  /// Page du téléphone : jumelage fermé.
  ///
  /// In fr, this message translates to:
  /// **'Trop d\'essais invalides. Relancez le jumelage depuis la TV.'**
  String get pairingPageClosedText;

  /// Clavier à l'écran : barre d'espace.
  ///
  /// In fr, this message translates to:
  /// **'espace'**
  String get tvKeySpace;

  /// Clavier à l'écran de la Recherche TV : efface toute la saisie (TV-13).
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get tvKeyClear;

  /// Recherche TV : aide sous le clavier à l'écran (TV-13).
  ///
  /// In fr, this message translates to:
  /// **'Résultats dès la 2e lettre, sans tenir compte des accents.'**
  String get searchTvHint;

  /// TV-02 : aide sous le champ Serveur.
  ///
  /// In fr, this message translates to:
  /// **'Adresse fournie par votre opérateur, port compris.'**
  String get addSourceServerHint;

  /// Galerie : section du jumelage TV (VTvPairing).
  ///
  /// In fr, this message translates to:
  /// **'Jumelage TV'**
  String get gallerySectionTvPairing;

  /// Galerie : section du clavier à l'écran (VTvKeyboard).
  ///
  /// In fr, this message translates to:
  /// **'Clavier TV'**
  String get gallerySectionTvKeyboard;

  /// Galerie : section de la liste des chaînes du lecteur TV (VTvChannelPanel).
  ///
  /// In fr, this message translates to:
  /// **'Liste des chaînes TV'**
  String get gallerySectionTvChannelPanel;

  /// Direct TV : catégorie qui regroupe toutes les chaînes (T10).
  ///
  /// In fr, this message translates to:
  /// **'Toutes les chaînes'**
  String get channelsAllChannels;

  /// Guide TV : titre du dialogue de choix des chaînes affichées (T10).
  ///
  /// In fr, this message translates to:
  /// **'Chaînes du guide'**
  String get guideChannelsFilter;

  /// Guide TV : aide sous l'aperçu du programme focalisé (TV-06).
  ///
  /// In fr, this message translates to:
  /// **'OK pour regarder'**
  String get guideTvHint;

  /// Guide TV : nom de la zone d'aperçu, pour les lecteurs d'écran (TV-06).
  ///
  /// In fr, this message translates to:
  /// **'Programme sélectionné'**
  String get guideSelectedProgramme;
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
