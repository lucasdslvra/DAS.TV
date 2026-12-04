import 'package:material_ui/material_ui.dart';

import '../features/player/data/media_kit_player_service.dart';
import 'licenses.dart';

/// Initialisation avant `runApp` : licences des polices, moteur de lecture.
void bootstrap() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  initPlayerEngine();
}
