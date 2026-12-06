import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import 'source_refresh_controller.dart';

/// Lance, une fois la première image affichée, le rafraîchissement en
/// arrière-plan des sources de plus de 24 h (RG4, US11). L'interface n'attend
/// pas : l'état de chaque source se lit dans l'écran Sources.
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
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
