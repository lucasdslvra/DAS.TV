import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../../epg/presentation/default_guide_controller.dart';
import '../../epg/presentation/epg_providers.dart';
import 'source_refresh_controller.dart';

/// Lance, une fois la première image affichée, la purge du guide (RG5,
/// US04) et des fichiers de guide temporaires restés après un arrêt
/// brutal, le rafraîchissement en arrière-plan des sources de plus de
/// 24 h (RG4, US11), puis le guide par défaut (mise à jour quotidienne,
/// ADR 0026). L'interface n'attend pas : l'état de chaque source se lit
/// dans l'écran Sources.
class StartupSourceRefresh extends ConsumerStatefulWidget {
  const StartupSourceRefresh({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<StartupSourceRefresh> createState() =>
      _StartupSourceRefreshState();
}

class _StartupSourceRefreshState extends ConsumerState<StartupSourceRefresh> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (!mounted) return;
    final untitledName = AppLocalizations.of(context).channelUntitled('{n}');
    final clock = ref.read(clockProvider);
    final defaultGuide = ref.read(defaultGuideControllerProvider.notifier);
    // État du guide par défaut lu tout de suite (écran Guide, Réglages).
    unawaited(
      defaultGuide.load().catchError(
        (Object error) =>
            AppLog.warning('Guide par défaut : état illisible', error: error),
      ),
    );
    try {
      await ref.read(epgImporterProvider).deleteTemporaryFiles();
    } catch (error) {
      AppLog.warning('Fichiers de guide temporaires gardés', error: error);
    }
    try {
      await ref.read(epgRepositoryProvider).purge(clock());
    } catch (error, stackTrace) {
      AppLog.error(
        'Purge du guide au lancement : échec',
        error: error,
        stackTrace: stackTrace,
      );
    }
    if (!mounted) return;
    try {
      await ref
          .read(sourceRefreshControllerProvider.notifier)
          .refreshStale(untitledName: untitledName);
    } catch (error, stackTrace) {
      AppLog.error(
        'Rafraîchissement au lancement : échec',
        error: error,
        stackTrace: stackTrace,
      );
    }
    if (!mounted) return;
    try {
      // Après les sources : le guide par défaut ne sert qu'à leurs chaînes
      // sans guide propre.
      await ref.read(sourceRefreshControllerProvider.notifier).whenIdle();
      if (!mounted) return;
      await defaultGuide.start();
    } catch (error, stackTrace) {
      AppLog.error(
        'Guide par défaut au lancement : échec',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
