import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_nav_pill.dart';
import '../../../core/design/widgets/v_source_card.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../sources/presentation/import_completion.dart';
import '../../tv_pairing/presentation/pairing_panel.dart';

/// Écran Bienvenue, ouvert tant qu'aucune source n'existe (US13 ; maquettes
/// PC-01 et MO-01).
///
/// Le principe en une phrase, trois façons d'ajouter une source (playlist
/// M3U par URL, compte Xtream Codes depuis US05, fichier local) et le
/// rappel « DAStv ne fournit aucun contenu. ».
///
/// - PC : barre réduite au logo, état vide, cartes de choix, note.
/// - Mobile : état vide centré, bouton principal, lien et note en bas.
/// - TV (TV-01, US09) : titre, « Saisir avec la télécommande » et note à
///   gauche ; jumelage par QR code à droite. Le serveur de jumelage tourne
///   tant que l'écran est ouvert (RG12, écart validé du 30/11/2026).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onAddUrl,
    required this.onAddXtream,
    required this.onAddFile,
    this.onRemoteEntry,
    this.onImported,
    this.actions = const [],
  });

  /// Formulaire d'ajout, sur l'URL.
  final VoidCallback onAddUrl;

  /// Formulaire d'ajout, sur le compte Xtream Codes (US05).
  final VoidCallback onAddXtream;

  /// Formulaire d'ajout, sur le fichier local.
  final VoidCallback onAddFile;

  /// TV : formulaire d'ajout à la télécommande ; [onAddUrl] par défaut.
  final VoidCallback? onRemoteEntry;

  /// TV : source ajoutée depuis le téléphone (Accueil).
  final VoidCallback? onImported;

  /// Boutons icône de la barre (PC) ou du haut de l'écran (mobile).
  /// Réglages arrive avec US15.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final intro = VEmptyState(
      icon: VIcons.live,
      title: l10n.welcomeTitle,
      text: l10n.welcomeText,
      prominent: true,
    );
    final formFactor = FormFactor.of(context);
    if (formFactor == FormFactor.tv) {
      return Scaffold(
        body: AddSourceCompletion(
          onImported: onImported ?? () {},
          child: TvPairingLayout(
            top: VBrand(name: l10n.appTitle),
            title: l10n.welcomeTitle,
            text: l10n.welcomeTvText,
            actions: [
              VButton(
                label: l10n.tvRemoteEntry,
                variant: VButtonVariant.plain,
                autofocus: true,
                onPressed: onRemoteEntry ?? onAddUrl,
              ),
            ],
            note: l10n.welcomeNoContent,
          ),
        ),
      );
    }
    return Scaffold(
      body: formFactor == FormFactor.mobile
          ? _MobileLayout(
              intro: intro,
              onAddUrl: onAddUrl,
              onAddXtream: onAddXtream,
              onAddFile: onAddFile,
              actions: actions,
            )
          : _WideLayout(
              intro: intro,
              onAddUrl: onAddUrl,
              onAddXtream: onAddXtream,
              onAddFile: onAddFile,
              actions: actions,
            ),
    );
  }
}

/// Rappel « DAStv ne fournit aucun contenu. » (`.v-note`).
class _NoContentNote extends StatelessWidget {
  const _NoContentNote();

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    return Text(
      AppLocalizations.of(context).welcomeNoContent,
      textAlign: TextAlign.center,
      style: verre.text.footnote.copyWith(color: verre.colors.textTertiary),
    );
  }
}

/// PC et TV (PC-01).
class _WideLayout extends StatelessWidget {
  const _WideLayout({
    required this.intro,
    required this.onAddUrl,
    required this.onAddXtream,
    required this.onAddFile,
    required this.actions,
  });

  final Widget intro;
  final VoidCallback onAddUrl;
  final VoidCallback onAddXtream;
  final VoidCallback onAddFile;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    final cards = [
      VSourceCard.choice(
        icon: VIcons.link,
        title: l10n.welcomeChoiceM3u,
        description: l10n.welcomeChoiceM3uText,
        onPressed: onAddUrl,
      ),
      VSourceCard.choice(
        icon: VIcons.server,
        title: l10n.welcomeChoiceXtream,
        description: l10n.welcomeChoiceXtreamText,
        onPressed: onAddXtream,
      ),
      VSourceCard.choice(
        icon: VIcons.file,
        title: l10n.welcomeChoiceFile,
        description: l10n.welcomeChoiceFileText,
        onPressed: onAddFile,
      ),
    ];

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: VTopBar(
            brand: VBrand(name: l10n.appTitle),
            actions: actions,
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(space.s12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: VerreMetrics.welcomeMaxWidth,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          intro,
                          const SizedBox(height: VerreMetrics.welcomeGap),
                          FocusTraversalGroup(
                            child: _ChoiceGrid(gap: space.s4, cards: cards),
                          ),
                          const SizedBox(height: VerreMetrics.welcomeGap),
                          const _NoContentNote(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Cartes de choix en colonnes d'au moins 260 px, de même hauteur sur une
/// ligne (`grid-template-columns: repeat(auto-fit, minmax(260px, 1fr))`).
class _ChoiceGrid extends StatelessWidget {
  const _ChoiceGrid({required this.gap, required this.cards});

  final double gap;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            ((constraints.maxWidth + gap) /
                    (VerreMetrics.sourceChoiceMinWidth + gap))
                .floor()
                .clamp(1, cards.length);
        final rows = <Widget>[];
        for (var start = 0; start < cards.length; start += columns) {
          final row = cards.skip(start).take(columns).toList();
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < columns; i++) ...[
                    if (i > 0) SizedBox(width: gap),
                    Expanded(
                      child: i < row.length ? row[i] : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0) SizedBox(height: gap),
              row,
            ],
          ],
        );
      },
    );
  }
}

/// Mobile (MO-01).
class _MobileLayout extends StatelessWidget {
  const _MobileLayout({
    required this.intro,
    required this.onAddUrl,
    required this.onAddXtream,
    required this.onAddFile,
    required this.actions,
  });

  final Widget intro;
  final VoidCallback onAddUrl;
  final VoidCallback onAddXtream;
  final VoidCallback onAddFile;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(space.s5, 0, space.s5, space.s10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(
                  top: VerreMetrics.mobileHeaderPaddingTop,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions,
                ),
              ),
            // L'état vide défile seul si le texte agrandi l'exige.
            Expanded(child: intro),
            FocusTraversalGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VButton(
                    label: l10n.welcomePasteUrl,
                    icon: VIcons.link,
                    block: true,
                    onPressed: onAddUrl,
                  ),
                  // 10 px entre les boutons (MO-01).
                  const SizedBox(height: VerreMetrics.welcomeButtonGap),
                  VButton(
                    label: l10n.welcomeChoiceXtream,
                    icon: VIcons.server,
                    variant: VButtonVariant.plain,
                    block: true,
                    onPressed: onAddXtream,
                  ),
                  // 10 px entre les boutons, 6 px de plus au-dessus du lien.
                  SizedBox(height: space.s4),
                  Center(
                    child: VButton(
                      label: l10n.welcomeImportFile,
                      variant: VButtonVariant.link,
                      onPressed: onAddFile,
                    ),
                  ),
                ],
              ),
            ),
            // 10 px sous le lien, plus 14 px au-dessus de la note (MO-01).
            SizedBox(height: space.s6),
            const _NoContentNote(),
          ],
        ),
      ),
    );
  }
}
