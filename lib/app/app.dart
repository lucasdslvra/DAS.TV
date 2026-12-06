import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/theme/verre_theme_data.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../features/sources/presentation/sources_providers.dart';
import '../features/sources/presentation/startup_refresh.dart';
import 'router.dart';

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

/// Application.
///
/// Le routeur suit la présence de sources (US13) : sans source, l'écran
/// Bienvenue ; dès la première, l'Accueil ; après la suppression de la
/// dernière, de nouveau l'écran Bienvenue.
class DastvApp extends ConsumerStatefulWidget {
  const DastvApp({
    super.key,
    this.locale,
    this.themeMode = ThemeMode.dark,
    this.router,
  });

  /// Langue imposée ; `null` suit le système (réglage « Système », US15).
  final Locale? locale;

  /// Sombre par défaut ; le réglage du thème arrive avec US15.
  final ThemeMode themeMode;

  /// Routeur imposé (tests) ; sinon [buildRouter].
  final GoRouter? router;

  @override
  ConsumerState<DastvApp> createState() => _DastvAppState();
}

class _DastvAppState extends ConsumerState<DastvApp> {
  GoRouter? _ownRouter;

  GoRouter get _router => widget.router ?? (_ownRouter ??= buildRouter());

  @override
  void dispose() {
    _ownRouter?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Garde la présence de sources à jour et relance la redirection quand
    // elle change.
    ref.listen(hasSourcesProvider, (previous, next) => _router.refresh());
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: widget.locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveAppLocale,
      theme: buildVerreTheme(Brightness.light),
      darkTheme: buildVerreTheme(Brightness.dark),
      themeMode: widget.themeMode,
      routerConfig: _router,
      // Sources de plus de 24 h rafraîchies en arrière-plan (RG4).
      builder: (context, child) =>
          StartupSourceRefresh(child: child ?? const SizedBox.shrink()),
    );
  }
}
