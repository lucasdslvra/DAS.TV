import 'package:dastv/features/sources/domain/source_repository.dart';
import 'package:dastv/features/sources/presentation/sources_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';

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
}

/// Enveloppe l'app (ou un écran) dans un `ProviderScope` sans base ni
/// réseau : [sources] (aucune source par défaut), [overrides] en plus.
Widget withProviders(
  Widget child, {
  SourceRepository sources = const EmptySourceRepository(),
  List<Override> overrides = const [],
}) => ProviderScope(
  overrides: [
    sourceRepositoryProvider.overrideWithValue(sources),
    ...overrides,
  ],
  child: child,
);
