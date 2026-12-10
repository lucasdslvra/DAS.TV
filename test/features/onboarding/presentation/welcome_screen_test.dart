import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_empty_state.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:dastv/core/design/widgets/v_nav_pill.dart';
import 'package:dastv/core/design/widgets/v_source_card.dart';
import 'package:dastv/features/onboarding/presentation/welcome_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';

void main() {
  setUpAll(loadInter);

  late int urlRequests;
  late int xtreamRequests;
  late int fileRequests;

  setUp(() {
    urlRequests = 0;
    xtreamRequests = 0;
    fileRequests = 0;
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    FormFactor formFactor = FormFactor.desktop,
    Locale locale = const Locale('fr'),
    double textScale = 1,
    List<Widget> actions = const [],
  }) async {
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1440, 900),
    );
    await tester.pumpWidget(
      verreHarness(
        WelcomeScreen(
          onAddUrl: () => urlRequests++,
          onAddXtream: () => xtreamRequests++,
          onAddFile: () => fileRequests++,
          actions: actions,
        ),
        formFactor: formFactor,
        locale: locale,
        textScale: textScale,
        center: false,
      ),
    );
    await tester.pump();
  }

  group('Texte, choix et mention « aucun contenu » (US13)', () {
    testWidgets('PC : principe, cartes Playlist M3U, Xtream et Fichier local', (
      tester,
    ) async {
      await pumpScreen(tester);
      expect(find.text('Bienvenue sur DAStv'), findsOneWidget);
      expect(
        find.text(
          'Ajoutez la playlist ou le compte fourni par votre opérateur pour '
          'retrouver vos chaînes et le guide des programmes.',
        ),
        findsOneWidget,
      );
      expect(find.text('DAStv ne fournit aucun contenu.'), findsOneWidget);
      // Barre réduite : le logo, sans pilule de navigation.
      expect(find.byType(VTopBar), findsOneWidget);
      expect(find.byType(VNavPill), findsNothing);

      final cards = tester
          .widgetList<VSourceCard>(find.byType(VSourceCard))
          .toList();
      expect(cards.map((card) => card.title), [
        'Playlist M3U',
        'Compte Xtream Codes',
        'Fichier local',
      ]);
      expect(cards.map((card) => card.icon), [
        VIcons.link,
        VIcons.server,
        VIcons.file,
      ]);
      expect(
        find.text('Serveur, identifiant et mot de passe de votre fournisseur.'),
        findsOneWidget,
      );

      // Les trois cartes côte à côte, de même hauteur (PC-01).
      final first = tester.getRect(find.byType(VSourceCard).first);
      final last = tester.getRect(find.byType(VSourceCard).last);
      expect(first.top, last.top);
      expect(first.height, last.height);
      expect(last.left, greaterThan(first.right));
    });

    testWidgets('PC : chaque carte ouvre le formulaire dans son mode', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.text('Playlist M3U'));
      await tester.pump();
      expect((urlRequests, xtreamRequests, fileRequests), (1, 0, 0));
      await tester.tap(find.text('Compte Xtream Codes'));
      await tester.pump();
      expect((urlRequests, xtreamRequests, fileRequests), (1, 1, 0));
      await tester.tap(find.text('Fichier local'));
      await tester.pump();
      expect((urlRequests, xtreamRequests, fileRequests), (1, 1, 1));
    });

    testWidgets('mobile : bouton principal, Xtream, lien et note en bas', (
      tester,
    ) async {
      await pumpScreen(tester, formFactor: FormFactor.mobile);
      expect(find.text('Bienvenue sur DAStv'), findsOneWidget);
      expect(find.byType(VSourceCard), findsNothing);
      expect(find.byType(VTopBar), findsNothing);

      final note = tester.getRect(find.text('DAStv ne fournit aucun contenu.'));
      final button = tester.getRect(find.text('Coller une URL M3U'));
      final xtream = tester.getRect(find.text('Compte Xtream Codes'));
      final link = tester.getRect(find.text('Importer un fichier .m3u'));
      final title = tester.getRect(find.text('Bienvenue sur DAStv'));
      expect(title.bottom, lessThan(button.top));
      expect(button.bottom, lessThan(xtream.top));
      expect(xtream.bottom, lessThan(link.top));
      expect(link.bottom, lessThan(note.top));

      await tester.tap(find.text('Coller une URL M3U'));
      await tester.pump();
      await tester.tap(find.text('Compte Xtream Codes'));
      await tester.pump();
      await tester.tap(find.text('Importer un fichier .m3u'));
      await tester.pump();
      expect((urlRequests, xtreamRequests, fileRequests), (1, 1, 1));
    });

    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('en anglais (${formFactor.name})', (tester) async {
        await pumpScreen(
          tester,
          formFactor: formFactor,
          locale: const Locale('en'),
        );
        expect(find.text('Welcome to DAStv'), findsOneWidget);
        expect(
          find.text(
            'Add the playlist or account from your provider to find your '
            'channels and the programme guide.',
          ),
          findsOneWidget,
        );
        expect(
          find.text('DAStv does not provide any content.'),
          findsOneWidget,
        );
        if (formFactor == FormFactor.mobile) {
          expect(find.text('Paste an M3U URL'), findsOneWidget);
          expect(find.text('Import a .m3u file'), findsOneWidget);
        } else {
          expect(find.text('M3U playlist'), findsOneWidget);
          expect(find.text('Local file'), findsOneWidget);
        }
        expect(find.text('Xtream Codes account'), findsOneWidget);
      });

      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await pumpScreen(tester, formFactor: formFactor, textScale: 2);
        expect(tester.takeException(), isNull);
        expect(find.text('Bienvenue sur DAStv'), findsOneWidget);
        // Le bas de l'écran reste accessible : la note et les choix
        // s'atteignent en défilant.
        await tester.ensureVisible(
          find.text('DAStv ne fournit aucun contenu.'),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('titre en title-1 (état vide « prominent »)', (tester) async {
      await pumpScreen(tester);
      expect(
        tester.widget<VEmptyState>(find.byType(VEmptyState)).prominent,
        isTrue,
      );
    });

    testWidgets('actions passées par le routeur affichées en haut', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        formFactor: FormFactor.mobile,
        actions: [
          VIconButton(
            icon: VIcons.more,
            semanticLabel: 'Outils',
            onPressed: () {},
          ),
        ],
      );
      expect(find.bySemanticsLabel('Outils'), findsOneWidget);
    });
  });
}
