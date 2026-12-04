// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'dastv';

  @override
  String get bootPlaceholder => 'The app is under construction.';

  @override
  String get navMain => 'Main navigation';

  @override
  String get navHome => 'Home';

  @override
  String get navLive => 'Live';

  @override
  String get navGuide => 'Guide';

  @override
  String get navMovies => 'Movies';

  @override
  String get navSeries => 'Series';

  @override
  String get navLibrary => 'Library';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionSettings => 'Settings';

  @override
  String get actionAddFavorite => 'Add to favorites';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionClosePlayer => 'Close player';

  @override
  String get bootOpenGallery => 'Component gallery';

  @override
  String get galleryTitle => 'Verre gallery';

  @override
  String get galleryThemeDark => 'Dark';

  @override
  String get galleryThemeLight => 'Light';

  @override
  String get galleryTextLarge => 'Text 200%';

  @override
  String get galleryFormAuto => 'Auto';

  @override
  String get galleryFormMobile => 'Mobile';

  @override
  String get galleryFormDesktop => 'Desktop';

  @override
  String get galleryFormTv => 'TV';

  @override
  String get gallerySectionColors => 'Colors';

  @override
  String get gallerySectionTypography => 'Typography';

  @override
  String get gallerySectionButton => 'Button';

  @override
  String get gallerySectionIconButton => 'Icon button';

  @override
  String get gallerySectionNavPill => 'Desktop navigation';

  @override
  String get gallerySectionTabBar => 'Tab bar';

  @override
  String get gallerySectionIcons => 'Icons';

  @override
  String get galleryVariants => 'Variants';

  @override
  String get gallerySizes => 'Sizes';

  @override
  String get galleryStates => 'States';

  @override
  String get galleryStateFocused => 'Focused';

  @override
  String get galleryStateDisabled => 'Disabled';

  @override
  String get gallerySampleWatch => 'Watch';

  @override
  String get gallerySampleFromStart => 'From the start';

  @override
  String get gallerySampleCancel => 'Cancel';

  @override
  String get gallerySampleDeleteSource => 'Delete source';

  @override
  String get gallerySampleUseXtream => 'Use an Xtream account';

  @override
  String get gallerySampleAddSource => 'Add a source';

  @override
  String get gallerySampleTypography => 'A team of guides prepares the climb.';

  @override
  String get bootOpenPlayer => 'Playback prototype';

  @override
  String get playerProtoTitle => 'Playback prototype';

  @override
  String get playerProtoStreamHttps => 'HLS over HTTPS';

  @override
  String get playerProtoStreamHttp => 'HLS over plain HTTP';

  @override
  String get playerProtoPlay => 'Play';

  @override
  String get playerProtoStop => 'Stop';

  @override
  String get playerProtoForward => 'Forward 30 s';

  @override
  String playerProtoStatus(String status) {
    return 'Status: $status';
  }

  @override
  String playerProtoPosition(String position) {
    return 'Position: $position';
  }

  @override
  String get playerStatusIdle => 'stopped';

  @override
  String get playerStatusOpening => 'opening';

  @override
  String get playerStatusBuffering => 'buffering';

  @override
  String get playerStatusPlaying => 'playing';

  @override
  String get playerStatusPaused => 'paused';

  @override
  String playerStatusReconnecting(int attempt, int total) {
    return 'reconnecting, attempt $attempt of $total';
  }

  @override
  String get playerStatusEnded => 'ended';

  @override
  String get playerStatusFailed => 'failed';

  @override
  String get playerFailureNetwork =>
      'The stream can\'t be reached. Check the connection and try again.';

  @override
  String get playerFailureUnsupported => 'This stream format isn\'t supported.';

  @override
  String get playerFailureUnknown => 'Playback failed.';

  @override
  String get bootOpenImport => 'Import prototype';

  @override
  String get importProtoTitle => 'Import prototype';

  @override
  String get importProtoHint =>
      'Imports a generated playlist of fictitious names into a temporary database, deleted after the run. Measure frames per second in DevTools, in profile mode.';

  @override
  String importProtoRun(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Import $countString entries';
  }

  @override
  String importProtoProgress(int inserted, int total) {
    final intl.NumberFormat insertedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String insertedString = insertedNumberFormat.format(inserted);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$insertedString of $totalString channels inserted';
  }

  @override
  String importProtoCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString channels imported';
  }

  @override
  String importProtoParse(int ms) {
    final intl.NumberFormat msNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String msString = msNumberFormat.format(ms);

    return 'Parsing in an isolate: $msString ms';
  }

  @override
  String importProtoInsert(int ms) {
    final intl.NumberFormat msNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String msString = msNumberFormat.format(ms);

    return 'Insertion in batches of 500: $msString ms';
  }

  @override
  String importProtoTotal(int ms) {
    final intl.NumberFormat msNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String msString = msNumberFormat.format(ms);

    return 'Total: $msString ms';
  }

  @override
  String get importProtoFailed =>
      'The import failed. Details are in the app log.';
}
