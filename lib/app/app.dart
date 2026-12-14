import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/layout/form_factor.dart';
import '../core/design/layout/v_tv_focus_keeper.dart';
import '../core/design/layout/v_tv_viewport.dart';
import '../core/design/theme/verre_theme_data.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../features/settings/domain/app_settings.dart';
import '../features/settings/presentation/settings_providers.dart';
import '../features/settings/presentation/update_check.dart';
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

/// Mode de thème d'un réglage « Thème » (US15).
ThemeMode themeModeFor(ThemePreference theme) => switch (theme) {
  ThemePreference.dark => ThemeMode.dark,
  ThemePreference.light => ThemeMode.light,
  ThemePreference.system => ThemeMode.system,
};

/// Langue d'un réglage « Langue » ; `null` : celle du système (US15).
Locale? localeFor(LanguagePreference language) => switch (language) {
  LanguagePreference.system => null,
  LanguagePreference.fr => const Locale('fr'),
  LanguagePreference.en => const Locale('en'),
};

/// Application.
///
/// Le routeur suit la présence de sources (US13) : sans source, l'écran
/// Bienvenue ; dès la première, l'Accueil ; après la suppression de la
/// dernière, de nouveau l'écran Bienvenue.
///
/// Thème et langue suivent les réglages (US15) et changent sans
/// redémarrage. Sur TV, seul le thème sombre existe. Au démarrage, les
/// sources anciennes se rafraîchissent (RG4) et une nouvelle version est
/// cherchée (US17).
///
/// Sur TV ([isTv], T09) : format [FormFactor.tv], surface 1920 × 1080 mise
/// à l'échelle de l'écran et un élément toujours focalisé. Sur un appareil
/// faible ([reducedEffects], T11) : thème Verre sans flou ni ombre floutée.
class DastvApp extends ConsumerStatefulWidget {
  const DastvApp({
    super.key,
    this.locale,
    this.themeMode,
    this.router,
    this.isTv = false,
    this.reducedEffects = false,
  });

  /// Appareil Android TV ou Fire TV (`detectTelevision`).
  final bool isTv;

  /// Appareil faible (`detectLowEndDevice`) : effets réduits du thème
  /// Verre (ADR 0034).
  final bool reducedEffects;

  /// Langue imposée (tests) ; `null` : celle des réglages.
  final Locale? locale;

  /// Thème imposé (tests) ; `null` : celui des réglages.
  final ThemeMode? themeMode;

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

  /// Contexte de la route du haut du navigateur racine, pour un dialogue
  /// ou un toast ouvert hors d'un écran (mise à jour au démarrage, US17).
  BuildContext? _topRouteContext() {
    Route<dynamic>? top;
    // Parcours sans retrait : le prédicat s'arrête sur la première route.
    _router.routerDelegate.navigatorKey.currentState?.popUntil((route) {
      top = route;
      return true;
    });
    return switch (top) {
      final ModalRoute<dynamic> route => route.subtreeContext,
      _ => null,
    };
  }

  /// Pas de dialogue avant la redirection de l'écran de démarrage (elle
  /// l'emporterait), ni sur le lecteur plein écran : il attend sa
  /// fermeture.
  bool _canPresentUpdate() {
    final routes = _router.routerDelegate.currentConfiguration;
    if (routes.isEmpty) return false;
    // `uri` garde l'adresse de base après un `push` : on lit la route du
    // haut.
    final path = routes.last.matchedLocation;
    return path != AppRoutes.boot && path != AppRoutes.livePlayer;
  }

  @override
  Widget build(BuildContext context) {
    // Garde la présence de sources à jour et relance la redirection quand
    // elle change.
    ref.listen(hasSourcesProvider, (previous, next) => _router.refresh());
    final settings = ref.watch(settingsControllerProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: widget.locale ?? localeFor(settings.language),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveAppLocale,
      theme: buildVerreTheme(
        Brightness.light,
        reducedEffects: widget.reducedEffects,
      ),
      darkTheme: buildVerreTheme(
        Brightness.dark,
        reducedEffects: widget.reducedEffects,
      ),
      // Sombre seul sur TV, quel que soit le réglage (charte).
      themeMode: widget.isTv
          ? ThemeMode.dark
          : widget.themeMode ?? themeModeFor(settings.theme),
      routerConfig: _router,
      builder: (context, child) {
        // Sources de plus de 24 h rafraîchies en arrière-plan (RG4), puis
        // nouvelle version cherchée au plus une fois par jour (US17).
        Widget app = StartupSourceRefresh(
          child: StartupUpdateCheck(
            dialogContext: _topRouteContext,
            canPresent: _canPresentUpdate,
            changes: _router.routerDelegate,
            child: child ?? const SizedBox.shrink(),
          ),
        );
        // Sombre seul sur TV, quel que soit le réglage (charte).
        if (FormFactor.of(context) == FormFactor.tv &&
            Theme.of(context).brightness != Brightness.dark) {
          app = Theme(
            data: buildVerreTheme(
              Brightness.dark,
              reducedEffects: widget.reducedEffects,
            ),
            child: app,
          );
        }
        if (widget.isTv) {
          app = VerreLayout(
            formFactor: FormFactor.tv,
            child: VTvViewport(
              // Échap fait Retour, comme la touche de la télécommande :
              // aperçu sur PC, clavier branché sur la TV.
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                includeSemantics: false,
                onKeyEvent: (node, event) {
                  if (event is! KeyDownEvent ||
                      event.logicalKey != LogicalKeyboardKey.escape) {
                    return KeyEventResult.ignored;
                  }
                  unawaited(_router.routerDelegate.popRoute());
                  return KeyEventResult.handled;
                },
                child: VTvFocusKeeper(child: app),
              ),
            ),
          );
        }
        return app;
      },
    );
  }
}
