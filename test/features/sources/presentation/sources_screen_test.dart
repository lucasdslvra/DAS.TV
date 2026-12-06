import 'dart:convert';

import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/core/design/widgets/v_dialog.dart';
import 'package:dastv/core/design/widgets/v_progress.dart';
import 'package:dastv/core/design/widgets/v_source_card.dart';
import 'package:dastv/core/design/widgets/v_toggle.dart';
import 'package:dastv/features/epg/domain/epg_importer.dart';
import 'package:dastv/features/epg/presentation/epg_providers.dart';
import 'package:dastv/features/sources/domain/playlist_importer.dart';
import 'package:dastv/features/sources/domain/source_naming.dart';
import 'package:dastv/features/sources/presentation/source_refresh_controller.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:dastv/features/sources/presentation/sources_screen.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'sources_fakes.dart';

final _now = DateTime.utc(2026, 12, 6, 20);

/// Écran Sources monté avec ses doublures.
final class _Harness {
  late FakeSourceRepository repository;
  final loader = FakeLoader();
  final importer = FakeImporter();
  final epg = FakeEpgImporter();
  final edited = <int>[];
  var addRequests = 0;
  var closeRequests = 0;

  Future<void> pump(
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
      ProviderScope(
        overrides: [
          sourceRepositoryProvider.overrideWithValue(repository),
          playlistLoaderProvider.overrideWithValue(loader),
          playlistImporterProvider.overrideWithValue(importer),
          playlistFilePickerProvider.overrideWithValue(() async => null),
          epgImporterProvider.overrideWithValue(epg),
        ],
        child: verreHarness(
          SourcesScreen(
            onAddSource: () => addRequests++,
            onEditSource: edited.add,
            onClose: () => closeRequests++,
            clock: () => _now,
          ),
          formFactor: formFactor,
          textScale: textScale,
          center: false,
        ),
      ),
    );
    await tester.pump();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SourcesScreen)));
}

/// Ligne de la source [name].
Finder _row(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(VSourceCard));

Finder _inRow(String name, Finder finder) =>
    find.descendant(of: _row(name), matching: finder);

/// Fait disparaître le toast (4 s) avant la fin du test.
Future<void> _dismissToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadInter);

  late _Harness h;
  setUp(() {
    h = _Harness()
      ..repository = FakeSourceRepository.withSources([
        fakeSource(
          1,
          'Maison',
          channelCount: 24,
          updatedAt: _now.subtract(const Duration(hours: 3)),
        ),
        fakeSource(
          2,
          'Chalet',
          channelCount: 1,
          url: localFileSourceUrl('chalet.m3u'),
          updatedAt: _now.subtract(const Duration(days: 3)),
        ),
        fakeSource(
          3,
          'Ancienne playlist',
          channelCount: 860,
          active: false,
          updatedAt: _now.subtract(const Duration(days: 40)),
        ),
      ]);
  });

  group('Écran Sources (US11)', () {
    testWidgets('chaque source : type, nombre de chaînes, dernière mise à '
        'jour et état', (tester) async {
      await h.pump(tester);

      expect(find.text('Sources'), findsOneWidget);
      expect(find.byType(VSourceCard), findsNWidgets(3));
      expect(_inRow('Maison', find.text('M3U · 24 chaînes')), findsOneWidget);
      expect(
        _inRow('Maison', find.text('Mise à jour il y a 3 h')),
        findsOneWidget,
      );
      expect(_inRow('Maison', find.text('À JOUR')), findsOneWidget);
      // Plus de 24 h : pas de badge « À jour ».
      expect(_inRow('Chalet', find.text('M3U · 1 chaîne')), findsOneWidget);
      expect(
        _inRow('Chalet', find.text('Mise à jour il y a 3 jours')),
        findsOneWidget,
      );
      expect(_inRow('Chalet', find.text('À JOUR')), findsNothing);
      // Désactivée : mention et ligne estompée, interrupteur décoché.
      expect(
        _inRow('Ancienne playlist', find.text('Désactivée')),
        findsOneWidget,
      );
      expect(
        tester.widget<VSourceCard>(_row('Ancienne playlist')).active,
        isFalse,
      );
      expect(
        tester
            .widget<VToggle>(_inRow('Ancienne playlist', find.byType(VToggle)))
            .value,
        isFalse,
      );
      // Rafraîchir n'est proposé que pour une source active.
      expect(find.bySemanticsLabel('Rafraîchir Maison'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Rafraîchir Ancienne playlist'),
        findsNothing,
      );
      expect(
        find.textContaining('se rafraîchissent au lancement'),
        findsOneWidget,
      );
    });

    testWidgets('mise à jour en cours : barre de progression, puis toast '
        'et « À jour »', (tester) async {
      await h.pump(tester);
      await tester.tap(find.bySemanticsLabel('Rafraîchir Maison'));
      await tester.pump();

      expect(_inRow('Maison', find.text('Mise à jour…')), findsOneWidget);
      expect(_inRow('Maison', find.byType(VProgress)), findsOneWidget);
      expect(find.bySemanticsLabel('Rafraîchir Maison'), findsNothing);
      h.loader.onProgress!(50, 100);
      await tester.pump();
      // « 15 % », avec l'espace insécable fine du français.
      expect(_inRow('Maison', find.textContaining('15')), findsOneWidget);

      h.loader.last!.completer.complete(utf8.encode('#EXTM3U\n'));
      await tester.pump();
      h.repository.put(
        copySource(
          h.repository.sources.first,
          channelCount: 25,
          updatedAt: _now,
        ),
      );
      h.importer.pending!.complete(
        const ImportReport(sourceId: 1, channelCount: 25, ignoredCount: 3),
      );
      await tester.pump();
      await tester.pump();

      expect(
        find.text('Maison : 25 chaînes importées · 3 entrées ignorées'),
        findsOneWidget,
      );
      expect(_inRow('Maison', find.byType(VProgress)), findsNothing);
      expect(
        _inRow('Maison', find.text('Mise à jour à l\'instant')),
        findsOneWidget,
      );
      expect(_inRow('Maison', find.text('À JOUR')), findsOneWidget);
      await _dismissToast(tester);
    });

    testWidgets('guide de la playlist : « Mise à jour du guide… » et sa '
        'progression (US04, PC-03)', (tester) async {
      await h.pump(tester);
      await tester.tap(find.bySemanticsLabel('Rafraîchir Maison'));
      await tester.pump();
      h.loader.last!.completer.complete(utf8.encode('#EXTM3U\n'));
      await tester.pump();
      h.importer.onProgress!(const ImportInserted(10, 10));
      await tester.pump();
      expect(_inRow('Maison', find.text('Mise à jour…')), findsOneWidget);

      h.importer.onProgress!(const ImportGuide(0.72));
      await tester.pump();
      expect(
        _inRow('Maison', find.text('Mise à jour du guide…')),
        findsOneWidget,
      );
      expect(_inRow('Maison', find.textContaining('72')), findsOneWidget);

      // Taille du guide inconnue : la barre garde sa valeur.
      h.importer.onProgress!(const ImportGuide(null));
      await tester.pump();
      expect(_inRow('Maison', find.textContaining('72')), findsOneWidget);

      h.importer.pending!.complete(
        const ImportReport(sourceId: 1, channelCount: 10),
      );
      await tester.pump();
      await _dismissToast(tester);
    });

    testWidgets('erreur : ce qui s\'est passé et « Réessayer »', (
      tester,
    ) async {
      await h.pump(tester);
      await tester.tap(find.bySemanticsLabel('Rafraîchir Maison'));
      await tester.pump();
      h.loader.last!.completer.completeError(
        const PlaylistImportException(PlaylistImportFailure.unreachable),
      );
      await tester.pump();
      await tester.pump();

      expect(
        _inRow('Maison', find.text('IMPOSSIBLE DE JOINDRE LE SERVEUR')),
        findsOneWidget,
      );
      // Les chaînes déjà importées restent comptées.
      expect(_inRow('Maison', find.text('M3U · 24 chaînes')), findsOneWidget);
      expect(_inRow('Maison', find.text('À JOUR')), findsNothing);
      expect(find.bySemanticsLabel('Rafraîchir Maison'), findsNothing);

      await tester.tap(_inRow('Maison', find.text('Réessayer')));
      await tester.pump();
      expect(h.loader.requests, hasLength(2));
      expect(_inRow('Maison', find.text('Mise à jour…')), findsOneWidget);
      h.loader.last!.completer.completeError(
        const PlaylistImportException(
          PlaylistImportFailure.notFound,
          statusCode: 404,
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(
        _inRow('Maison', find.text('PLAYLIST INTROUVABLE (404)')),
        findsOneWidget,
      );
    });

    testWidgets('fichier local : « Rafraîchir » redemande le fichier', (
      tester,
    ) async {
      await h.pump(tester);
      await tester.tap(find.bySemanticsLabel('Rafraîchir Chalet'));
      await tester.pump();
      // Sélecteur fermé : rien n'est téléchargé ni importé.
      expect(h.loader.requests, isEmpty);
      expect(h.importer.refreshes, isEmpty);
      expect(_inRow('Chalet', find.text('Mise à jour…')), findsNothing);
    });

    testWidgets('l\'interrupteur active et désactive sur-le-champ', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await h.pump(tester);
      final toggle = _inRow('Maison', find.byType(VToggle));
      expect(
        tester.getSemantics(toggle),
        matchesSemantics(
          label: 'Source Maison active',
          isToggled: true,
          hasToggledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      await tester.tap(toggle);
      await tester.pump();
      expect(h.repository.calls, ['active 1 false']);
      expect(_inRow('Maison', find.text('Désactivée')), findsOneWidget);

      await tester.tap(_inRow('Ancienne playlist', find.byType(VToggle)));
      await tester.pump();
      expect(h.repository.calls.last, 'active 3 true');
      expect(
        _inRow('Ancienne playlist', find.text('Désactivée')),
        findsNothing,
      );
      semantics.dispose();
    });

    testWidgets('« Plus » : Modifier ouvre le formulaire', (tester) async {
      await h.pump(tester);
      await tester.tap(find.bySemanticsLabel('Options de Maison'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      expect(h.edited, [1]);
      expect(find.text('Modifier'), findsNothing);
    });

    testWidgets('supprimer demande confirmation, puis supprime', (
      tester,
    ) async {
      await h.pump(tester);
      await tester.tap(find.bySemanticsLabel('Options de Maison'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();

      expect(find.byType(VDialog), findsOneWidget);
      expect(find.text('Supprimer « Maison » ?'), findsOneWidget);
      expect(
        find.text(
          'Ses 24 chaînes, ses favoris et son historique seront effacés de '
          'cet appareil.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(h.repository.calls, isEmpty);
      expect(_row('Maison'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Options de Maison'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer la source'));
      await tester.pumpAndSettle();

      expect(h.repository.calls, ['delete 1']);
      expect(_row('Maison'), findsNothing);
      expect(find.text('« Maison » supprimée'), findsOneWidget);
      await _dismissToast(tester);
    });

    testWidgets('supprimer pendant une mise à jour l\'interrompt', (
      tester,
    ) async {
      await h.pump(tester);
      await tester.tap(find.bySemanticsLabel('Rafraîchir Maison'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Options de Maison'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer la source'));
      await tester.pumpAndSettle();

      expect(h.loader.last!.cancelled, isTrue);
      expect(
        h.container(tester).read(sourceRefreshControllerProvider),
        isEmpty,
      );
      await _dismissToast(tester);
    });

    testWidgets('Échap ferme la confirmation sans supprimer', (tester) async {
      await h.pump(tester);
      await tester.tap(find.bySemanticsLabel('Options de Maison'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(VDialog), findsNothing);
      expect(h.repository.calls, isEmpty);
    });

    testWidgets('« Ajouter une source »', (tester) async {
      await h.pump(tester);
      await tester.tap(find.text('Ajouter une source'));
      expect(h.addRequests, 1);
    });

    testWidgets('PC : « Guide : fournisseur » pour une source qui a un '
        'guide (US04, PC-03)', (tester) async {
      h.repository.put(
        fakeSource(
          1,
          'Maison',
          channelCount: 24,
          hasGuide: true,
          updatedAt: _now.subtract(const Duration(hours: 3)),
        ),
      );
      await h.pump(tester);
      expect(
        _inRow('Maison', find.text('Guide : fournisseur')),
        findsOneWidget,
      );
      expect(find.text('Guide : fournisseur'), findsOneWidget);

      // Mobile : fiche compacte, sans la ligne du guide (MO-03).
      await h.pump(tester, formFactor: FormFactor.mobile);
      expect(find.text('Guide : fournisseur'), findsNothing);
    });

    testWidgets('PC : « Guide : fichier local » pour un guide choisi sur '
        'l\'appareil (US04)', (tester) async {
      h.repository.put(
        fakeSource(
          1,
          'Maison',
          channelCount: 24,
          hasGuide: true,
          epgUrl: localFileSourceUrl('guide-maison.xml'),
          updatedAt: _now.subtract(const Duration(hours: 3)),
        ),
      );
      await h.pump(tester);
      expect(
        _inRow('Maison', find.text('Guide : fichier local')),
        findsOneWidget,
      );
      expect(find.text('Guide : fournisseur'), findsNothing);
      await h.pump(tester, formFactor: FormFactor.mobile);
      expect(find.text('Guide : fichier local'), findsNothing);
    });

    testWidgets('PC : « Guide : par défaut » pour une source sans guide '
        'propre dont des chaînes suivent le guide par défaut (ADR 0026)', (
      tester,
    ) async {
      h.repository.put(
        fakeSource(
          1,
          'Maison',
          channelCount: 24,
          usesDefaultGuide: true,
          updatedAt: _now.subtract(const Duration(hours: 3)),
        ),
      );
      await h.pump(tester);
      expect(_inRow('Maison', find.text('Guide : par défaut')), findsOneWidget);
      // Guide propre : il passe d'abord.
      h.repository.put(
        fakeSource(
          1,
          'Maison',
          channelCount: 24,
          hasGuide: true,
          usesDefaultGuide: true,
          updatedAt: _now.subtract(const Duration(hours: 3)),
        ),
      );
      await h.pump(tester);
      expect(find.text('Guide : par défaut'), findsNothing);
      expect(find.text('Guide : fournisseur'), findsOneWidget);
    });

    testWidgets('guide local : « Mise à jour du guide… » pendant la lecture, '
        'badge « Guide illisible » en cas d\'échec (US04)', (tester) async {
      await h.pump(tester);
      final source = h.repository.sources.first;
      final outcome = h
          .container(tester)
          .read(sourceRefreshControllerProvider.notifier)
          .importGuideFile(source, pickedGuide);
      await tester.pump();
      await tester.pump();
      expect(
        _inRow(source.name, find.text('Mise à jour du guide…')),
        findsOneWidget,
      );
      h.epg.pending!.completeError(
        const EpgImportException(EpgImportFailure.unreadable),
      );
      await tester.pump();
      await tester.pump();
      expect(
        h.container(tester).read(sourceRefreshControllerProvider)[source.id],
        isA<SourceGuideFailed>(),
      );
      expect((await outcome)?.failed, isTrue);
      expect(_inRow(source.name, find.text('GUIDE ILLISIBLE')), findsOneWidget);
      expect(_inRow(source.name, find.text('À JOUR')), findsNothing);
    });

    testWidgets('bouton rond « Retour » vers les Réglages (US15)', (
      tester,
    ) async {
      await h.pump(tester);
      expect(find.text('Réglages'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Retour'));
      expect(h.closeRequests, 1);
    });

    for (final formFactor in [FormFactor.desktop, FormFactor.mobile]) {
      testWidgets('texte à 200 % sans débordement (${formFactor.name})', (
        tester,
      ) async {
        await h.pump(tester, formFactor: formFactor, textScale: 2);
        expect(tester.takeException(), isNull);
        // Même une ligne en erreur.
        await tester.tap(find.bySemanticsLabel('Source Maison active'));
        await h
            .container(tester)
            .read(sourceRefreshControllerProvider.notifier)
            .refresh(h.repository.sources[1], untitledName: 'Chaîne {n}');
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Écran Sources sur mobile (MO-03)', () {
    testWidgets('interrupteur seul ; balayer montre Rafraîchir, Modifier, '
        'Supprimer', (tester) async {
      await h.pump(tester, formFactor: FormFactor.mobile);
      expect(find.bySemanticsLabel('Options de Maison'), findsNothing);
      expect(find.bySemanticsLabel('Rafraîchir Maison'), findsNothing);
      expect(find.textContaining('Balayez une source'), findsOneWidget);
      // Actions cachées tant que la ligne n'est pas balayée.
      expect(find.text('Modifier').hitTestable(), findsNothing);

      await tester.drag(_row('Maison'), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Rafraîchir').hitTestable(), findsOneWidget);
      expect(find.text('Modifier').hitTestable(), findsOneWidget);
      expect(find.text('Supprimer').hitTestable(), findsOneWidget);

      await tester.tap(find.text('Modifier').hitTestable());
      await tester.pumpAndSettle();
      expect(h.edited, [1]);
      // La ligne se referme.
      expect(find.text('Modifier').hitTestable(), findsNothing);
    });

    testWidgets('balayer puis Supprimer : confirmation en feuille', (
      tester,
    ) async {
      await h.pump(tester, formFactor: FormFactor.mobile);
      await tester.drag(_row('Maison'), const Offset(-400, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer').hitTestable());
      await tester.pumpAndSettle();
      expect(tester.widget<VDialog>(find.byType(VDialog)).sheet, isTrue);
      await tester.tap(find.text('Supprimer la source'));
      await tester.pumpAndSettle();
      expect(h.repository.calls, ['delete 1']);
      await _dismissToast(tester);
    });

    testWidgets('actions du balayage proposées aux lecteurs d\'écran', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await h.pump(tester, formFactor: FormFactor.mobile);
      final node = tester.getSemantics(
        find
            .ancestor(of: _row('Maison'), matching: find.byType(Semantics))
            .first,
      );
      final labels = [
        for (final id
            in node.getSemanticsData().customSemanticsActionIds ??
                const <int>[])
          CustomSemanticsAction.getAction(id)!.label,
      ];
      expect(labels, ['Rafraîchir', 'Modifier', 'Supprimer']);
      semantics.dispose();
    });

    testWidgets('erreur : « Réessayer » à la place de l\'interrupteur', (
      tester,
    ) async {
      await h.pump(tester, formFactor: FormFactor.mobile);
      final refresh = h
          .container(tester)
          .read(sourceRefreshControllerProvider.notifier)
          .refresh(h.repository.sources.first, untitledName: 'Chaîne {n}');
      await tester.pump();
      h.loader.last!.completer.completeError(
        const PlaylistImportException(PlaylistImportFailure.unreachable),
      );
      await refresh;
      await tester.pump();

      expect(_inRow('Maison', find.byType(VToggle)), findsNothing);
      expect(_inRow('Maison', find.text('Réessayer')), findsOneWidget);
      expect(
        _inRow('Maison', find.text('IMPOSSIBLE DE JOINDRE LE SERVEUR')),
        findsOneWidget,
      );
    });

    testWidgets('bouton rond « Retour » (US15) et « + »', (tester) async {
      await h.pump(tester, formFactor: FormFactor.mobile);
      expect(find.text('Réglages'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Retour'));
      await tester.tap(find.bySemanticsLabel('Ajouter une source'));
      expect(h.closeRequests, 1);
      expect(h.addRequests, 1);
    });
  });
}
