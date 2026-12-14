import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'core/design/layout/tv_detection.dart';
import 'core/utils/low_end_device.dart';

Future<void> main() async {
  final container = await bootstrap();
  final isTv = await detectTelevision();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: DastvApp(
        isTv: isTv,
        reducedEffects: container.read(lowEndDeviceProvider),
      ),
    ),
  );
}
