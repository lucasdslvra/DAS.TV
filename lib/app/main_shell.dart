import 'dart:math' as math;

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
import 'router.dart';

/// Sections de la navigation principale disponibles (US14).
///
/// Seules les sections qui existent sont listées : Guide arrive avec US04,
/// Films et Séries (Vidéothèque sur mobile) avec la v1.2. Rechercher (US16)
/// et Réglages (US15) sont des boutons icône de la barre ([mainActions]).
enum MainSection {
  home(AppRoutes.home, VIcons.home),
  live(AppRoutes.live, VIcons.live);

  const MainSection(this.route, this.icon);

  final String route;
  final VIcons icon;

  String label(AppLocalizations l10n) => switch (this) {
    home => l10n.navHome,
    live => l10n.navLive,
  };

  /// Section d'un chemin, `null` hors navigation principale.
  static MainSection? fromPath(String path) {
    for (final section in values) {
      if (path == section.route) return section;
    }
    return null;
  }
}

/// Boutons icône de la navigation (barre PC, en-têtes mobiles).
///
/// - Rechercher (US16) ouvre l'écran Recherche ; [searchActive] : on y est
///   déjà, le bouton passe en blanc inversé (PC-13). [search] faux le
///   retire, pour l'en-tête mobile de Direct qui a son propre champ (MO-05).
/// - Sources (US11) ouvre l'écran Sources, avec l'icône Réglages : en
///   attendant l'écran Réglages (US15), qui s'intercalera. [sourcesActive] :
///   on y est déjà (blanc inversé, PC-03). [sources] faux le retire (écran
///   Bienvenue, sans source à gérer).
/// - Les builds de développement ajoutent un accès aux outils (galerie,
///   prototypes).
List<Widget> mainActions(
  BuildContext context, {
  required bool mobile,
  bool search = true,
  bool searchActive = false,
  bool sources = true,
  bool sourcesActive = false,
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
    if (sources)
      VIconButton(
        icon: VIcons.settings,
        semanticLabel: l10n.navSources,
        variant: sourcesActive ? VIconButtonVariant.primary : variant,
        size: size,
        onPressed: sourcesActive
            ? () {}
            : () => context.push(AppRoutes.sources),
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
enum _TopBarPage { search, sources }

/// Barre du haut PC et TV (fiche Navigation PC) : logo, pilule des sections
/// disponibles, boutons icône. Posée sur le hero de l'Accueil, au-dessus de
/// la liste dans Direct, en tête de l'écran Recherche.
class MainTopBar extends StatelessWidget {
  const MainTopBar({super.key, required MainSection this.current})
    : _page = null;

  /// Barre de l'écran Recherche : aucune section choisie, bouton Rechercher
  /// en blanc inversé (PC-13).
  const MainTopBar.search({super.key})
    : current = null,
      _page = _TopBarPage.search;

  /// Barre de l'écran Sources : aucune section choisie, bouton Sources en
  /// blanc inversé (PC-03).
  const MainTopBar.sources({super.key})
    : current = null,
      _page = _TopBarPage.sources;

  /// Section courante ; `null` dans les écrans Recherche et Sources.
  final MainSection? current;
  final _TopBarPage? _page;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const sections = MainSection.values;
    return SafeArea(
      bottom: false,
      child: VTopBar(
        brand: VBrand(name: l10n.appTitle),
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
          sourcesActive: _page == _TopBarPage.sources,
        ),
      ),
    );
  }
}

/// Cadre des écrans de la navigation principale (Accueil, Direct).
///
/// - Mobile : barre d'onglets flottante en bas ; la marge du bas transmise
///   aux écrans (`MediaQuery.padding`) inclut sa hauteur, pour que les
///   listes défilent au-dessus d'elle.
/// - PC et TV : rien ici, chaque écran pose [MainTopBar] (sur le hero ou
///   au-dessus de son contenu).
///
/// Retour (Android) depuis une autre section : revient à l'Accueil.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.current, required this.child});

  final MainSection current;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    Widget content = child;
    if (mobile) {
      const sections = MainSection.values;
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
                    VTabItem(icon: section.icon, label: section.label(l10n)),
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
