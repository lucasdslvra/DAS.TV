import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/settings_repository.dart';

/// Fourni par `app/providers.dart` (drift), ou par une doublure en test.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError(
    'settingsRepositoryProvider : fourni par appProviderOverrides '
    '(app/providers.dart).',
  ),
);
