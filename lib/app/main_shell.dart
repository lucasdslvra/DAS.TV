import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/layout/form_factor.dart';
import '../core/design/theme/verre_context.dart';
import '../core/design/theme/verre_metrics.dart';
import '../core/design/widgets/v_icon.dart';
import '../core/design/widgets/v_icon_button.dart';
import '../core/design/widgets/v_nav_pill.dart';
import '../core/design/widgets/v_tab_bar.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../features/vod/presentation/vod_providers.dart';
import 'router.dart';

/// Sections de la navigation principale disponibles (US14).
///
/// Films (Vidéothèque sur mobile, US06) n'apparaît que si une source
/// active a des films ([availableSections]) ; Séries arrive avec US07.
/// Rechercher (US16) et Réglages (US15) sont des boutons icône de la barre
/// ([mainActions]).
enum MainSection {
  home(AppRoutes.home, VIcons.home),
  live(AppRoutes.live, VIcons.live),
  guide(AppRoutes.guide, VIcons.guide),
  movies(AppRoutes.movies, VIcons.film);

  const MainSection(this.route, this.icon);

  final String route;
  final VIcons icon;

  /// [mobile] : la section Films s'appelle Vidéothèque (MO-07).
  String label(AppLocalizations l10n, {bool mobile = false}) => switch (this) {
    home => l10n.navHome,
    live => l10n.navLive,
    guide => l10n.navGuide,
    movies => mobile ? l10n.navLibrary : l10n.navMovies,
  };

  /// Section d'un chemin, `null` hors navigation principale.
  static MainSection? fromPath(String path) {
    for (final section in values) {
      if (path == section.route) return section;
    }
    return null;
  }
}

/// Sections affichées : Films seulement si une source active a des films
/// (décision US06), ou si on y est déjà (dernier film supprimé pendant la
/// visite).
List<MainSection> availableSections({
  required bool hasMovies,
  MainSection? current,
}) => [
  for (final section in MainSection.values)
    if (section != MainSection.movies ||
        hasMovies ||
        current == MainSection.movies)
      section,
];

/// Boutons icône de la navigation (barre PC, en-têtes mobiles).
///
/// - Rechercher (US16) ouvre l'écran Recherche ; [searchActive] : on y est
///   déjà, le bouton passe en blanc inversé (PC-13). [search] faux le
///   retire, pour l'en-tête mobile de Direct qui a son propre champ (MO-05).
/// - Réglages (US15) ouvre l'écran Réglages, d'où l'on gagne Sources.
///   [settingsActive] : on est dans Réglages ou l'un de ses écrans (blanc
///   inversé, PC-14 et PC-03). [settings] faux le retire.
/// - Les builds de développement ajoutent un accès aux outils (galerie,
///   prototypes).
List<Widget> mainActions(
  BuildContext context, {
  required bool mobile,
  bool search = true,
  bool searchActive = false,
  bool settings = true,
  bool settingsActive = false,
}) {
  final l10n = AppLocalizations.of(context);
  final variant = mobile ? VIconButtonVariant.solid : VIconButtonVariant.glass;
  final size = mobile ? VIconButtonSize.small : VIconButtonSize.regular;
  return [
    if (search)
      VIconButton(
        icon: VIcons.search,
        semanticLabel: l10n.actionSearch,
        variant: searchActive ? VIconButtonVariant.primary : variant,
        size: size,
        // Déjà dans la Recherche : le bouton reste plein, sans effet.
        onPressed: searchActive ? () {} : () => context.push(AppRoutes.search),
      ),
    if (settings)
      VIconButton(
        icon: VIcons.settings,
        semanticLabel: l10n.actionSettings,
        variant: settingsActive ? VIconButtonVariant.primary : variant,
        size: size,
        onPressed: settingsActive
            ? () {}
            : () => context.push(AppRoutes.settings),
      ),
    if (devRoutesEnabled)
      VIconButton(
        icon: VIcons.more,
        semanticLabel: l10n.devTools,
        variant: variant,
        size: size,
        onPressed: () => context.push(AppRoutes.devTools),
      ),
  ];
}

/// Écran hors sections dont la barre du haut met le bouton en avant.
enum _TopBarPage { search, settings }

/// Barre du haut PC et TV (fiche Navigation PC) : logo, pilule des sections
/// disponibles, boutons icône. Posée sur le hero de l'Accueil, au-dessus de
/// la liste dans Direct, en tête de l'écran Recherche.
class MainTopBar extends ConsumerWidget {
  const MainTopBar({super.key, required MainSection this.current, this.onBack})
    : _page = null;

  /// Barre de l'écran Recherche : aucune section choisie, bouton Rechercher
  /// en blanc inversé (PC-13).
  const MainTopBar.search({super.key})
    : current = null,
      onBack = null,
      _page = _TopBarPage.search;

  /// Barre des écrans Réglages, Sources et Rapports de plantage : aucune
  /// section choisie, bouton Réglages en blanc inversé (PC-14, PC-03).
  const MainTopBar.settings({super.key})
    : current = null,
      onBack = null,
      _page = _TopBarPage.settings;

  /// Section courante ; `null` dans les écrans Recherche et Réglages.
  final MainSection? current;
  final _TopBarPage? _page;

  /// Bouton retour rond à la place du logo (fiche d'un film, PC-09).
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sections = availableSections(
      hasMovies: ref.watch(hasMoviesProvider),
      current: current,
    );
    final onBack = this.onBack;
    return SafeArea(
      bottom: false,
      child: VTopBar(
        brand: onBack == null
            ? VBrand(name: l10n.appTitle)
            : VIconButton(
                icon: VIcons.left,
                semanticLabel: l10n.actionBack,
                onPressed: onBack,
              ),
        navigation: VNavPill(
          semanticLabel: l10n.navMain,
          items: [for (final section in sections) section.label(l10n)],
          selectedIndex: current == null ? null : sections.indexOf(current!),
          onSelected: (index) => context.go(sections[index].route),
        ),
        actions: mainActions(
          context,
          mobile: false,
          searchActive: _page == _TopBarPage.search,
          settingsActive: _page == _TopBarPage.settings,
        ),
      ),
    );
  }
}

/// Cadre des écrans de la navigation principale (Accueil, Direct, Guide,
/// Films).
///
/// - Mobile : barre d'onglets flottante en bas ; la marge du bas transmise
///   aux écrans (`MediaQuery.padding`) inclut sa hauteur, pour que les
///   listes défilent au-dessus d'elle.
/// - PC et TV : rien ici, chaque écran pose [MainTopBar] (sur le hero ou
///   au-dessus de son contenu).
///
/// Retour (Android) depuis une autre section : revient à l'Accueil.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.current, required this.child});

  final MainSection current;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    Widget content = child;
    if (mobile) {
      final sections = availableSections(
        hasMovies: ref.watch(hasMoviesProvider),
        current: current,
      );
      final media = MediaQuery.of(context);
      final bottom = math.max(VTabBar.bottomInset, media.padding.bottom);
      final reserved =
          bottom + VerreMetrics.tabBarHeight + context.verre.space.s3;
      content = Stack(
        children: [
          Positioned.fill(
            child: MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(bottom: reserved),
              ),
              child: child,
            ),
          ),
          Positioned(
            left: VTabBar.sideInset(context),
            right: VTabBar.sideInset(context),
            bottom: bottom,
            // Hors du Scaffold de l'écran : le Material transparent donne
            // aux libellés leur style de texte.
            child: Material(
              type: MaterialType.transparency,
              child: VTabBar(
                semanticLabel: l10n.navMain,
                items: [
                  for (final section in sections)
                    VTabItem(
                      icon: section.icon,
                      label: section.label(l10n, mobile: true),
                    ),
                ],
                selectedIndex: sections.indexOf(current),
                onSelected: (index) => context.go(sections[index].route),
              ),
            ),
          ),
        ],
      );
    }
    return PopScope(
      canPop: current == MainSection.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.home);
      },
      child: content,
    );
  }
}
