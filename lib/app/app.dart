import 'package:material_ui/material_ui.dart';

import '../core/l10n/generated/app_localizations.dart';

/// Langue utilisée quand celle du système n'est ni le français ni l'anglais.
const Locale fallbackLocale = Locale('fr');

/// Délégués de traduction de l'application.
///
/// On n'utilise pas `AppLocalizations.localizationsDelegates` : la liste
/// générée référence le `GlobalMaterialLocalizations` de
/// `flutter_localizations`, alors que `MaterialApp` vient de `material_ui`,
/// qui fournit ses propres traductions Material.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// Choisit la langue de l'app parmi [supported] d'après les préférences du
/// système, en revenant au français si aucune ne correspond.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final locale in preferred ?? const <Locale>[]) {
    for (final candidate in supported) {
      if (candidate.languageCode == locale.languageCode) return candidate;
    }
  }
  return fallbackLocale;
}

class DastvApp extends StatelessWidget {
  const DastvApp({super.key, this.locale});

  /// Langue imposée ; `null` suit le système (réglage « Système », US15).
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveAppLocale,
      home: const _BootScreen(),
    );
  }
}

/// Écran provisoire, remplacé par l'accueil (US14).
class _BootScreen extends StatelessWidget {
  const _BootScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(AppLocalizations.of(context).bootPlaceholder)),
    );
  }
}
