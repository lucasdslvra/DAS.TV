import 'package:wakelock_plus/wakelock_plus.dart';

/// Garde l'écran allumé. Interface pour simuler `wakelock_plus` en test.
abstract interface class Wakelock {
  Future<void> setEnabled({required bool enabled});
}

/// Implémentation `wakelock_plus`.
final class WakelockPlusWakelock implements Wakelock {
  const WakelockPlusWakelock();

  @override
  Future<void> setEnabled({required bool enabled}) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } on Object {
      // Plateforme sans wakelock (ou plugin absent en test) : sans gravité,
      // la lecture continue.
    }
  }
}
