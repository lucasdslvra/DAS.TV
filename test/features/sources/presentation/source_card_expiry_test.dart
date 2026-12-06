import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_badge.dart';
import 'package:dastv/core/design/widgets/v_source_card.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/source.dart';
import 'package:dastv/features/sources/domain/xtream_account.dart';
import 'package:dastv/features/sources/presentation/source_refresh_controller.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:dastv/features/sources/presentation/sources_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'sources_fakes.dart';

/// Heure de l'écran : 27/11/2026, 20 h UTC.
final _now = DateTime.utc(2026, 11, 27, 20);

Source _xtream(
  String name, {
  DateTime? expiresAt,
  XtreamAccountStatus status = XtreamAccountStatus.active,
  int? maxConnections = 2,
}) => fakeSource(
  1,
  name,
  type: SourceType.xtream,
  channelCount: 3410,
  updatedAt: _now,
  accountStatus: status,
  expiresAt: expiresAt,
  maxConnections: maxConnections,
);

/// Date d'expiration du compte sur la fiche de la source (critère 2
/// d'US05 ; PC-03, MO-03, fiche Carte source : `warning` à moins de
/// 7 jours).
void main() {
  setUpAll(loadInter);

  Future<FakeXtreamImporter> pump(
    WidgetTester tester,
    Source source, {
    FormFactor formFactor = FormFactor.desktop,
    double textScale = 1,
  }) async {
    setSurface(
      tester,
      formFactor == FormFactor.mobile
          ? const Size(390, 844)
          : const Size(1440, 900),
    );
    final xtream = FakeXtreamImporter();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sourceRepositoryProvider.overrideWithValue(
            FakeSourceRepository.withSources([source]),
          ),
          playlistLoaderProvider.overrideWithValue(FakeLoader()),
          playlistImporterProvider.overrideWithValue(FakeImporter()),
          xtreamImporterProvider.overrideWithValue(xtream),
          playlistFilePickerProvider.overrideWithValue(() async => null),
        ],
        child: verreHarness(
          SourcesScreen(
            onAddSource: () {},
            onEditSource: (_) {},
            onClose: () {},
            clock: () => _now,
          ),
          formFactor: formFactor,
          textScale: textScale,
          center: false,
        ),
      ),
    );
    await tester.pump();
    return xtream;
  }

  VBadge? badge(WidgetTester tester) {
    final badges = find.descendant(
      of: find.byType(VSourceCard),
      matching: find.byType(VBadge),
    );
    return badges.evaluate().isEmpty ? null : tester.widget<VBadge>(badges);
  }

  group('Fiche de la source Xtream', () {
    testWidgets('moins de 7 jours : badge warning « Expire le 2 déc. »', (
      tester,
    ) async {
      await pump(
        tester,
        _xtream('Fournisseur Xtream', expiresAt: DateTime.utc(2026, 12, 2, 12)),
      );
      // Séparateur des milliers : espace fine insécable en français.
      expect(
        find.textContaining(RegExp(r'^Xtream · 3\s410 chaînes$')),
        findsOneWidget,
      );
      expect(find.text('2 connexions max'), findsOneWidget);
      expect(badge(tester)?.label, 'Expire le 2 déc.');
      expect(badge(tester)?.tone, VBadgeTone.warning);
    });

    testWidgets('plus loin : la date en méta, « À jour » en badge', (
      tester,
    ) async {
      await pump(
        tester,
        _xtream('Fournisseur Xtream', expiresAt: DateTime.utc(2027, 3, 12, 12)),
      );
      expect(find.text('Expire le 12 mars 2027'), findsOneWidget);
      expect(badge(tester)?.label, 'À jour');
      expect(badge(tester)?.tone, VBadgeTone.success);
    });

    testWidgets('date passée : badge danger « Expiré le … »', (tester) async {
      await pump(
        tester,
        _xtream(
          'Fournisseur Xtream',
          expiresAt: DateTime.utc(2026, 11, 20, 12),
        ),
      );
      expect(badge(tester)?.label, 'Expiré le 20 nov.');
      expect(badge(tester)?.tone, VBadgeTone.danger);
    });

    testWidgets('statut « Expired » sans date : « Compte expiré »', (
      tester,
    ) async {
      await pump(
        tester,
        _xtream('Fournisseur Xtream', status: XtreamAccountStatus.expired),
      );
      expect(badge(tester)?.label, 'Compte expiré');
      expect(badge(tester)?.tone, VBadgeTone.danger);
    });

    testWidgets('compte banni : « Compte suspendu »', (tester) async {
      await pump(
        tester,
        _xtream('Fournisseur Xtream', status: XtreamAccountStatus.banned),
      );
      expect(badge(tester)?.label, 'Compte suspendu');
    });

    testWidgets('sans date ni connexions annoncées : rien de plus', (
      tester,
    ) async {
      await pump(tester, _xtream('Fournisseur Xtream', maxConnections: null));
      expect(find.textContaining('Expire'), findsNothing);
      expect(find.textContaining('connexion'), findsNothing);
      expect(badge(tester)?.label, 'À jour');
    });

    testWidgets('une erreur passe avant l\'expiration', (tester) async {
      final xtream = await pump(
        tester,
        _xtream('Fournisseur Xtream', expiresAt: DateTime.utc(2026, 12, 2, 12)),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SourcesScreen)),
      );
      final source = (await container.read(sourceRepositoryProvider).find(1))!;
      final outcome = container
          .read(sourceRefreshControllerProvider.notifier)
          .refresh(source, untitledName: 'Chaîne {n}');
      await tester.pump();
      expect(xtream.refreshes, [1]);
      xtream.pending!.completeError(
        const PlaylistImportException(PlaylistImportFailure.credentialsMissing),
      );
      await outcome;
      await tester.pump();
      expect(badge(tester)?.label, 'Identifiants manquants');
      expect(badge(tester)?.tone, VBadgeTone.danger);
    });

    testWidgets('mobile : badge d\'expiration (MO-03)', (tester) async {
      await pump(
        tester,
        _xtream('Fournisseur Xtream', expiresAt: DateTime.utc(2026, 12, 2, 12)),
        formFactor: FormFactor.mobile,
      );
      expect(badge(tester)?.label, 'Expire le 2 déc.');
    });

    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await pump(
          tester,
          _xtream(
            'Fournisseur Xtream',
            expiresAt: DateTime.utc(2026, 12, 2, 12),
          ),
          formFactor: formFactor,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('accountExpiry (seuil de 7 jours)', () {
    AccountExpiry at(Duration left, {XtreamAccountStatus? status}) =>
        accountExpiry(
          expiresAt: _now.add(left),
          status: status ?? XtreamAccountStatus.active,
          now: _now,
        );

    test('bornes', () {
      expect(at(const Duration(days: 7)), AccountExpiry.later);
      expect(
        at(const Duration(days: 7) - const Duration(minutes: 1)),
        AccountExpiry.soon,
      );
      expect(at(const Duration(minutes: 1)), AccountExpiry.soon);
      expect(at(Duration.zero), AccountExpiry.expired);
      expect(
        accountExpiry(
          expiresAt: null,
          status: XtreamAccountStatus.active,
          now: _now,
        ),
        AccountExpiry.none,
      );
      expect(
        at(const Duration(days: 30), status: XtreamAccountStatus.expired),
        AccountExpiry.expired,
      );
    });
  });
}
