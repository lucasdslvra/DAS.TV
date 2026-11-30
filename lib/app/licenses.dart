import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Déclare la licence d'Inter (SIL OFL 1.1), embarquée dans assets/fonts/,
/// pour la page des licences.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Inter'], text);
  });
}
