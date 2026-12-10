import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/layout/form_factor.dart';
import '../core/design/theme/verre_context.dart';
import '../core/design/theme/verre_metrics.dart';
import '../core/design/widgets/v_chips.dart';
import '../core/design/widgets/v_icon.dart';
import '../core/design/widgets/v_icon_button.dart';
import '../core/design/widgets/v_nav_pill.dart';
import '../core/design/widgets/v_tab_bar.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../features/vod/presentation/vod_providers.dart';
import 'router.dart';

/// Sections de la navigation principale disponibles (US14).
///
/// Films (US06) et Séries (US07) n'apparaissent que si une source active
/// en a ([availableSections]). Sur mobile, les deux forment l'onglet
/// Vidéothèque, avec un segment Films / Séries ([LibrarySwitch]).
/// Rechercher (US16) et Réglages (US15) sont des boutons icône de la barre
/// ([mainActions]).
enum MainSection {
  home(AppRoutes.home, VIcons.home),
  live(AppRoutes.live, VIcons.live),
  guide(AppRoutes.guide, VIcons.guide),
  movies(AppRoutes.movies, VIcons.film),
  series(AppRoutes.series, VIcons.series);

  const MainSection(this.route, this.icon);

  final String route;
  final VIcons icon;

  /// [mobile] : Films et Séries forment l'onglet Vidéothèque (MO-07).
  String label(AppLocalizations l10n, {bool mobile = false}) => switch (this) {
    home => l10n.navHome,
    live => l10n.navLive,
    guide => l10n.navGuide,
    movies || series when mobile => l10n.navLibrary,
    movies => l10n.navMovies,
    series => l10n.navSeries,
  };

  /// Films ou Séries.
  bool get isLibrary => this == movies || this == series;

  /// Section d'un chemin, `null` hors navigation principale.
  static MainSection? fromPath(String path) {
    for (final section in values) {
      if (path == section.route) return section;
    }
    return null;
  }
}

/// Sections affichées : Films seulement si une source active a des films
/// (décision US06), Séries seulement si elle a des séries (US07), ou si on
/// y est déjà (dernier film supprimé pendant la visite).
///
/// [mobile] : un seul onglet Vidéothèque ([MainSection.movies]) pour les
/// films et les séries.
List<MainSection> availableSections({
  required bool hasMovies,
  bool hasSeries = false,
  MainSection? current,
  bool mobile = false,
}) => [
  for (final section in MainSection.values)
    if (switch (section) {
      MainSection.movies when mobile =>
        hasMovies || hasSeries || (current?.isLibrary ?? false),
      MainSection.series when mobile => false,
      MainSection.movies => hasMovies || current == MainSection.movies,
      MainSection.series => hasSeries || current == MainSection.series,
      _ => true,
    })
      section,
];

/// Segment Films / Séries de l'onglet Vidéothèque (MO-07, MO-08) ; rien si
/// une seule des deux sections a du contenu.
class LibrarySwitch extends ConsumerWidget {
  const LibrarySwitch({super.key, required this.current});

  final MainSection current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return VSegmented(
      semanticLabel: l10n.libraryCatalog,
      labels: [l10n.navMovies, l10n.navSeries],
      selectedIndex: current == MainSection.series ? 1 : 0,
      onSelected: (index) =>
          context.go(index == 0 ? AppRoutes.movies : AppRoutes.series),
    );
  }
}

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
      hasSeries: ref.watch(hasSeriesProvider),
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
/// Films, Séries).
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
      final hasMovies = ref.watch(hasMoviesProvider);
      final sections = availableSections(
        hasMovies: hasMovies,
        hasSeries: ref.watch(hasSeriesProvider),
        current: current,
        mobile: true,
      );
      final selected = current.isLibrary ? MainSection.movies : current;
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
                selectedIndex: sections.indexOf(selected),
                // Vidéothèque sans film : directement les séries.
                onSelected: (index) => context.go(
                  sections[index] == MainSection.movies && !hasMovies
                      ? AppRoutes.series
                      : sections[index].route,
                ),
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
