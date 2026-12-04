import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';

void main() {
  bootstrap();
  runApp(const ProviderScope(child: DastvApp()));
}
