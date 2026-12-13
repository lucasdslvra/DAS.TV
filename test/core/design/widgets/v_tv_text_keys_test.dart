import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_field.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

/// Champ entre deux boutons, pour voir où va la croix.
Widget _form(TextEditingController controller) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    TextButton(onPressed: () {}, child: const Text('Haut')),
    SizedBox(
      width: 600,
      child: VField(label: 'URL', controller: controller, autofocus: true),
    ),
    Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(onPressed: () {}, child: const Text('Bas')),
        TextButton(onPressed: () {}, child: const Text('Droite')),
      ],
    ),
  ],
);

bool _textFieldFocused() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<EditableText>() !=
    null;

void main() {
  group('La croix sort d\'un champ texte sur TV (T09)', () {
    testWidgets('↓ quitte le champ vers l\'élément du dessous', (tester) async {
      setSurface(tester, const Size(1920, 1080));
      final controller = TextEditingController(text: 'abc');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        verreHarness(_form(controller), formFactor: FormFactor.tv),
      );
      await tester.pump();
      expect(_textFieldFocused(), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_textFieldFocused(), isFalse);
    });

    testWidgets('← et → bougent le curseur, puis quittent le champ au bout', (
      tester,
    ) async {
      setSurface(tester, const Size(1920, 1080));
      final controller = TextEditingController(text: 'ab');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        verreHarness(_form(controller), formFactor: FormFactor.tv),
      );
      await tester.pump();
      controller.selection = const TextSelection.collapsed(offset: 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_textFieldFocused(), isTrue);
      expect(controller.selection.baseOffset, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(_textFieldFocused(), isFalse);
    });

    testWidgets('hors TV, le champ garde ↑ et ↓', (tester) async {
      setSurface(tester, const Size(1280, 800));
      final controller = TextEditingController(text: 'abc');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        verreHarness(_form(controller), formFactor: FormFactor.desktop),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_textFieldFocused(), isTrue);
    });
  });
}
