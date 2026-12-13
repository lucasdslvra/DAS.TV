import 'package:material_ui/material_ui.dart';

import '../theme/verre_metrics.dart';
import '../tokens/verre_tokens.g.dart';

/// Format d'affichage, d'après la section « Adapter aux écrans » de la
/// charte.
///
/// Un écran est un seul fichier qui choisit sa mise en page selon
/// `FormFactor.of(context)`.
enum FormFactor {
  mobile,
  desktop,
  tv;

  /// En dessous de ce petit côté (px logiques), mise en page mobile
  /// (décision T02, ADR 0006).
  static const double mobileBreakpoint = 600;

  /// Format déduit de la taille de la fenêtre. La TV n'est pas déduite de
  /// la taille : [isTv] vient de `detectTelevision` (T09).
  static FormFactor fromSize(Size size, {bool isTv = false}) {
    if (isTv) return FormFactor.tv;
    return size.shortestSide < mobileBreakpoint
        ? FormFactor.mobile
        : FormFactor.desktop;
  }

  /// Format imposé par le [VerreLayout] le plus proche, sinon déduit de la
  /// taille de l'écran.
  static FormFactor of(BuildContext context) =>
      VerreLayout.maybeOf(context) ?? fromSize(MediaQuery.sizeOf(context));

  /// Marge latérale des écrans : `space-5`, `space-12`, `space-tv`.
  double pageMargin(VerreSpacing space) => switch (this) {
    mobile => space.s5,
    desktop => space.s12,
    tv => space.tv,
  };

  /// Largeur d'une carte 16:9.
  double get mediaCardWidth => switch (this) {
    mobile => 240,
    desktop => 320,
    tv => 420,
  };

  /// Largeur d'une affiche 2:3 ; `null` sur mobile, où les affiches suivent
  /// une grille de [posterColumns] colonnes.
  double? get posterWidth => switch (this) {
    mobile => null,
    desktop => 160,
    tv => 220,
  };

  /// Colonnes de la grille d'affiches ; `null` hors mobile.
  int? get posterColumns => this == mobile ? 3 : null;

  /// Hauteur du hero (carte vedette sur mobile) ; `null` = toute la hauteur.
  double? get heroHeight => switch (this) {
    mobile => 176,
    desktop => 640,
    tv => null,
  };

  /// Agrandissement d'un élément focalisé.
  ///
  /// Sur mobile (tactile) le focus ne s'affiche qu'au clavier ou à la
  /// souris, avec la même valeur que sur PC.
  double focusScale(VerreEffects effects) => switch (this) {
    mobile || desktop => effects.focusScale,
    tv => VerreMetrics.tvFocusScale,
  };

  /// Sur TV, un élément est toujours focalisé et son focus toujours visible.
  bool get alwaysShowsFocus => this == tv;

  /// Styles TV (`tv-*`) au lieu des styles Écran et Texte.
  bool get usesTvTypography => this == tv;
}

/// Impose un [FormFactor] à un sous-arbre : l'app entière sur TV (T09), la
/// galerie, les tests.
class VerreLayout extends InheritedWidget {
  const VerreLayout({
    super.key,
    required this.formFactor,
    required super.child,
  });

  final FormFactor formFactor;

  static FormFactor? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<VerreLayout>()?.formFactor;

  @override
  bool updateShouldNotify(VerreLayout oldWidget) =>
      formFactor != oldWidget.formFactor;
}
