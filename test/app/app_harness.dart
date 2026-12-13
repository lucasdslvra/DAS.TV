import 'package:dastv/features/sources/domain/source.dart';
import 'package:dastv/features/sources/domain/source_repository.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';

import '../features/tv_pairing/pairing_fakes.dart';

/// Aucune source enregistrée.
final class EmptySourceRepository implements SourceRepository {
  const EmptySourceRepository();

  @override
  Future<bool> isNameTaken(String name) async => false;

  @override
  Future<String> availableName(String base) async => base;

  @override
  Stream<bool> watchHasSources() => Stream.value(false);

  @override
  Stream<int> watchActiveCount() => Stream.value(0);

  @override
  Stream<List<Source>> watchSources() => Stream.value(const []);

  @override
  Future<Source?> find(int id) async => null;

  @override
  Future<void> setActive(int id, {required bool active}) async {}

  @override
  Future<String?> xtreamUsername(int id) async => null;

  @override
  Future<void> update(int id, SourceEdit edit) async {}

  @override
  Future<void> delete(int id) async {}
}

/// Enveloppe l'app (ou un écran) dans un `ProviderScope` sans base ni
/// réseau : [sources] (aucune source par défaut), [overrides] en plus.
/// Le jumelage TV (US09) passe par [pairingHost], en mémoire.
Widget withProviders(
  Widget child, {
  SourceRepository sources = const EmptySourceRepository(),
  List<Override> overrides = const [],
  FakePairingHost? pairingHost,
}) => ProviderScope(
  overrides: [
    sourceRepositoryProvider.overrideWithValue(sources),
    ...pairingOverrides(host: pairingHost),
    ...overrides,
  ],
  child: child,
);
