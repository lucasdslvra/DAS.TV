import 'package:dastv/core/design/widgets/v_button.dart';
import 'package:dastv/core/design/widgets/v_chips.dart';
import 'package:dastv/core/design/widgets/v_icon.dart';
import 'package:dastv/core/design/widgets/v_icon_button.dart';
import 'package:dastv/core/design/widgets/v_mobile_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../verre_harness.dart';

void main() {
  group('VMobileHeader (US01, fiche En-tête mobile)', () {
    testWidgets('grand titre, actions à droite, filtres dessous', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(
        verreHarness(
          VMobileHeader(
            title: 'Direct',
            actions: [
              VIconButton(
                icon: VIcons.plus,
                semanticLabel: 'Ajouter une source',
                onPressed: () {},
              ),
            ],
            bottom: [
              VChips(
                labels: const ['Toutes'],
                selectedIndex: 0,
                onSelected: (_) {},
              ),
            ],
          ),
          center: false,
        ),
      );
      final title = tester.getRect(find.text('Direct'));
      final action = tester.getRect(find.byType(VIconButton));
      final chips = tester.getRect(find.byType(VChips));
      expect(action.left, greaterThan(title.left));
      expect(chips.top, greaterThan(title.bottom));
    });

    testWidgets('barre de second niveau : titre centré entre deux actions', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(
        verreHarness(
          VMobileHeader.navbar(
            title: 'Nouvelle source',
            leading: VButton(
              label: 'Annuler',
              variant: VButtonVariant.link,
              onPressed: () {},
            ),
            trailing: VButton(
              label: 'Ajouter',
              variant: VButtonVariant.link,
              onPressed: () {},
            ),
          ),
          center: false,
        ),
      );
      final title = tester.getCenter(find.text('Nouvelle source'));
      expect(title.dx, moreOrLessEquals(195, epsilon: 1));
      expect(
        tester.getCenter(find.text('Annuler')).dx,
        lessThan(tester.getCenter(find.text('Ajouter')).dx),
      );
    });

    testWidgets('sous la zone système', (tester) async {
      setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(
        verreHarness(
          MediaQuery(
            data: const MediaQueryData(padding: EdgeInsets.only(top: 47)),
            child: const VMobileHeader(title: 'Direct'),
          ),
          center: false,
        ),
      );
      expect(tester.getTopLeft(find.text('Direct')).dy, greaterThan(47));
    });
  });
}
