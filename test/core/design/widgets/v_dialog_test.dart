import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_dialog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

/// Bouton qui ouvre le dialogue et garde la réponse.
class _Opener extends StatefulWidget {
  const _Opener();

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  Object? answer = 'aucune';

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () async {
      final result = await showVDialog<bool>(
        context,
        title: 'Supprimer « Maison » ?',
        text: 'Ses 24 chaînes seront effacées de cet appareil.',
        actions: const [
          VDialogAction(
            label: 'Supprimer la source',
            value: true,
            variant: VButtonVariant.danger,
          ),
          VDialogAction(label: 'Annuler', value: false, autofocus: true),
        ],
      );
      setState(() => answer = result);
    },
    child: const Text('Ouvrir'),
  );
}

void main() {
  setUpAll(loadInter);

  Future<void> open(
    WidgetTester tester, {
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
  }) async {
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1440, 900),
    );
    await tester.pumpWidget(
      verreHarness(
        const _Opener(),
        formFactor: formFactor,
        textScale: textScale,
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  Object? answer(WidgetTester tester) =>
      tester.state<_OpenerState>(find.byType(_Opener)).answer;

  group('VDialog (US11, fiche Dialogue et feuille)', () {
    testWidgets('PC : centré, 420 px au plus, action principale en haut', (
      tester,
    ) async {
      await open(tester);
      final dialog = find.byType(VDialog);
      expect(tester.widget<VDialog>(dialog).sheet, isFalse);
      final rect = tester.getRect(dialog);
      expect(rect.width, 420);
      expect(rect.center.dx, closeTo(720, 1));
      expect(
        tester.getTopLeft(find.text('Supprimer la source')).dy,
        lessThan(tester.getTopLeft(find.text('Annuler')).dy),
      );
      // Boutons en pleine largeur.
      final buttons = tester.widgetList<VButton>(
        find.descendant(of: dialog, matching: find.byType(VButton)),
      );
      expect(buttons.every((b) => b.block), isTrue);
    });

    testWidgets('rend la valeur de l\'action choisie', (tester) async {
      await open(tester);
      await tester.tap(find.text('Supprimer la source'));
      await tester.pumpAndSettle();
      expect(answer(tester), isTrue);
      expect(find.byType(VDialog), findsNothing);
    });

    testWidgets('Échap ou le fond ferment sans choix', (tester) async {
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(answer(tester), isNull);

      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(VDialog), findsNothing);
    });

    testWidgets('focus sur l\'action sans risque à l\'ouverture', (
      tester,
    ) async {
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(answer(tester), isFalse);
    });

    testWidgets('mobile : feuille ancrée en bas, avec poignée', (tester) async {
      await open(tester, formFactor: FormFactor.mobile);
      final dialog = find.byType(VDialog);
      expect(tester.widget<VDialog>(dialog).sheet, isTrue);
      final rect = tester.getRect(dialog);
      expect(rect.bottom, 844);
      expect(rect.width, 390);
    });

    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await open(tester, formFactor: formFactor, textScale: 2);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('contenu (US15) : champ de saisie et choix qui ferme le '
        'dialogue avec sa valeur', (tester) async {
      setSurface(tester, const Size(390, 844));
      String? answer;
      await tester.pumpWidget(
        verreHarness(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                answer = await showVDialog<String?>(
                  context,
                  title: 'Mémoire tampon',
                  content: (dialogContext) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const TextField(),
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop('5 s'),
                        child: const Text('5 s'),
                      ),
                    ],
                  ),
                  actions: const [VDialogAction(label: 'Annuler', value: null)],
                );
              },
              child: const Text('Ouvrir'),
            ),
          ),
          formFactor: FormFactor.mobile,
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      // Un champ de saisie trouve son Material dans la feuille.
      expect(find.byType(TextField), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('5 s')).dy,
        lessThan(tester.getTopLeft(find.text('Annuler')).dy),
      );
      await tester.tap(find.text('5 s'));
      await tester.pumpAndSettle();
      expect(answer, '5 s');
    });
  });
}
