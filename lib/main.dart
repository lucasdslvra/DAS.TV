import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'app/providers.dart';

void main() {
  bootstrap();
  runApp(
    ProviderScope(overrides: appProviderOverrides, child: const DastvApp()),
  );
}
