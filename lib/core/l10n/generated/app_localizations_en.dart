// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DAStv';

  @override
  String get welcomeTitle => 'Welcome to DAStv';

  @override
  String get welcomeText =>
      'Add the playlist or account from your provider to find your channels and the programme guide.';

  @override
  String get welcomeNoContent => 'DAStv does not provide any content.';

  @override
  String get welcomeChoiceM3u => 'M3U playlist';

  @override
  String get welcomeChoiceM3uText =>
      'Paste the URL of your .m3u or .m3u8 playlist.';

  @override
  String get welcomeChoiceFile => 'Local file';

  @override
  String get welcomeChoiceFileText =>
      'Import a .m3u file saved on this computer.';

  @override
  String get welcomePasteUrl => 'Paste an M3U URL';

  @override
  String get welcomeImportFile => 'Import a .m3u file';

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
      'Connection lost. Check your network or try again.';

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

  @override
  String get actionAddSource => 'Add a source';

  @override
  String get actionBack => 'Back';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get addSourceTitle => 'Add a source';

  @override
  String get addSourceMobileTitle => 'New source';

  @override
  String get addSourceSubmit => 'Add';

  @override
  String get addSourceHeading => 'Your source';

  @override
  String get addSourceIntro => 'Your playlist stays on this device.';

  @override
  String get addSourceType => 'Source type';

  @override
  String get addSourceTypeM3u => 'M3U playlist';

  @override
  String get addSourceTypeFile => 'Local file';

  @override
  String get addSourceName => 'Source name';

  @override
  String get addSourceNameHint => 'Must be unique. Shown in the source list.';

  @override
  String get addSourceUrl => 'Playlist URL';

  @override
  String get addSourceFile => 'Playlist file';

  @override
  String get addSourceChooseFile => 'Choose a file';

  @override
  String get addSourceChangeFile => 'Change file';

  @override
  String get addSourceNoFile => '.m3u or .m3u8 file';

  @override
  String get addSourceEpg => 'Program guide (optional)';

  @override
  String get addSourceEpgPlaceholder => 'Detected from the playlist';

  @override
  String get addSourceEpgHint =>
      'The playlist\'s url-tvg address is used automatically.';

  @override
  String get addSourceAdvanced => 'Advanced options';

  @override
  String get addSourceAdvancedDetail => 'User-Agent, Referer';

  @override
  String get addSourceUserAgent => 'User-Agent';

  @override
  String get addSourceReferer => 'Referer';

  @override
  String get addSourceHeadersHint =>
      'Sent to the provider for the playlist and its channels. Leave empty to use the settings.';

  @override
  String get importProgressLabel => 'Playlist import';

  @override
  String get importDownloading => 'Downloading the playlist…';

  @override
  String importDownloaded(String size) {
    return '$size MB received';
  }

  @override
  String get importReading => 'Reading the file…';

  @override
  String get importAnalysing => 'Analysing the playlist…';

  @override
  String get importSaving => 'Saving channels…';

  @override
  String importInserting(int inserted, int total) {
    final intl.NumberFormat insertedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String insertedString = insertedNumberFormat.format(inserted);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$insertedString of $totalString channels';
  }

  @override
  String importDoneChannels(String name, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString channels imported',
      one: '1 channel imported',
    );
    return '$name: $_temp0';
  }

  @override
  String importDoneSkipped(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entries skipped',
      one: '1 entry skipped',
    );
    return '$_temp0';
  }

  @override
  String channelUntitled(String n) {
    return 'Channel $n';
  }

  @override
  String get errorUrlInvalid =>
      'Enter an address starting with http:// or https://.';

  @override
  String get errorFileMissing => 'Choose an .m3u or .m3u8 file.';

  @override
  String get errorNameTaken =>
      'This name is already in use. Choose another one.';

  @override
  String get errorUnreachable =>
      'Can\'t reach the server. Check the URL or try again.';

  @override
  String errorAccessDenied(int code) {
    return 'The server denied access to the playlist (code $code). Check the URL from your provider.';
  }

  @override
  String errorNotFound(int code) {
    return 'Playlist not found (code $code). Check the URL from your provider.';
  }

  @override
  String errorServer(int code) {
    return 'The server returned an error (code $code). Try again later.';
  }

  @override
  String get errorBadCertificate =>
      'The server\'s certificate was rejected. Check the address.';

  @override
  String get errorUnreadableFile =>
      'Can\'t read this file. Choose another one.';

  @override
  String get errorNotM3uUrl =>
      'This isn\'t an M3U playlist (no #EXTM3U header). Check the URL from your provider.';

  @override
  String get errorNotM3uFile =>
      'This isn\'t an M3U playlist (no #EXTM3U header). Check the chosen file.';

  @override
  String get errorEmpty => 'This playlist has no channels.';

  @override
  String get errorStorage => 'The import failed. Try again.';

  @override
  String channelsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString channels',
      one: '1 channel',
      zero: 'No channels',
    );
    return '$_temp0';
  }

  @override
  String get channelsAll => 'All';

  @override
  String get channelsUngrouped => 'Ungrouped';

  @override
  String get channelsGroups => 'Channel groups';

  @override
  String get channelsEmpty => 'No channels yet.';

  @override
  String get gallerySectionChips => 'Chips and segmented control';

  @override
  String get gallerySectionField => 'Field';

  @override
  String get gallerySectionProgress => 'Progress';

  @override
  String get gallerySectionToast => 'Toast';

  @override
  String get gallerySectionChannelLogo => 'Channel logo';

  @override
  String get gallerySectionChannelRow => 'Channel row';

  @override
  String get gallerySectionMobileHeader => 'Mobile header';

  @override
  String get gallerySampleProgram => 'Evening news';

  @override
  String get gallerySampleSource => 'Home';

  @override
  String get actionPlay => 'Play';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionFullscreen => 'Full screen';

  @override
  String get actionExitFullscreen => 'Exit full screen';

  @override
  String get actionMute => 'Mute';

  @override
  String get actionUnmute => 'Unmute';

  @override
  String get playerAudioAndSubtitles => 'Audio and subtitles';

  @override
  String get playerChannelsTitle => 'Channels';

  @override
  String get playerTvListHint => 'OK: watch · →: close the list';

  @override
  String get playerTvSeekHint => '← →: ±10 s · hold to go faster';

  @override
  String get playerAudio => 'Audio';

  @override
  String get playerSubtitles => 'Subtitles';

  @override
  String get playerSubtitlesOff => 'Off';

  @override
  String get playerNoAudioTracks => 'Single track';

  @override
  String get playerLive => 'Live';

  @override
  String get playerLiveBadge => 'Live';

  @override
  String get playerPreviousChannel => 'Previous channel';

  @override
  String get playerNextChannel => 'Next channel';

  @override
  String get livePreviewEmpty => 'Pick a channel to watch it here.';

  @override
  String playerReconnecting(int attempt, int total) {
    return 'Stream interrupted · reconnecting ($attempt/$total)';
  }

  @override
  String playerTrackNumber(int number) {
    return 'Track $number';
  }

  @override
  String playerLanguageName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'fr': 'French',
      'en': 'English',
      'de': 'German',
      'es': 'Spanish',
      'it': 'Italian',
      'pt': 'Portuguese',
      'nl': 'Dutch',
      'ar': 'Arabic',
      'tr': 'Turkish',
      'pl': 'Polish',
      'ru': 'Russian',
      'ja': 'Japanese',
      'zh': 'Chinese',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get gallerySectionBadge => 'Badges';

  @override
  String get gallerySectionOptionsPanel => 'Options panel';

  @override
  String get gallerySectionPlayerControls => 'Player controls';

  @override
  String get gallerySampleNew => 'New';

  @override
  String get gallerySampleUpToDate => 'Up to date';

  @override
  String get gallerySampleExpires => 'Expires in 5 d';

  @override
  String get gallerySampleError => 'Error';

  @override
  String get channelsSearch => 'Search channels';

  @override
  String get actionClearSearch => 'Clear search';

  @override
  String get channelsFavorites => 'Favorites';

  @override
  String get actionRemoveFavorite => 'Remove from favorites';

  @override
  String get channelsNoResultsTitle => 'No results';

  @override
  String channelsNoResultsText(String query) {
    return 'No channel matches “$query”.';
  }

  @override
  String get channelsFavoritesEmptyTitle => 'No favorites yet';

  @override
  String get channelsFavoritesEmptyText =>
      'Tap the heart while a channel is playing and it will show up here.';

  @override
  String channelsSearchResults(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get searchChannelsSection => 'Channels';

  @override
  String get gallerySectionSearch => 'Search';

  @override
  String get gallerySectionEmptyState => 'Empty state';

  @override
  String get gallerySampleNoContent => 'This app does not provide any content.';

  @override
  String get homeFavorites => 'Favorite channels';

  @override
  String get homeRecent => 'Recently watched';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeWatch => 'Watch';

  @override
  String homeWatchChannel(String name) {
    return 'Watch $name';
  }

  @override
  String get homeEmptyTitle => 'Your home is empty for now';

  @override
  String get homeEmptyText =>
      'Watch a channel or add it to your favorites: it will show up here.';

  @override
  String get homeShowChannels => 'Browse channels';

  @override
  String get railPrevious => 'Show previous';

  @override
  String get railNext => 'Show next';

  @override
  String get railSeeMore => 'See more';

  @override
  String get homeRecentMovies => 'Recently added movies';

  @override
  String get homeRecentSeries => 'Recently added series';

  @override
  String get devTools => 'Developer tools';

  @override
  String get gallerySectionHero => 'Hero';

  @override
  String get gallerySectionFeatureCard => 'Feature card';

  @override
  String get gallerySectionSourceCard => 'Source cards';

  @override
  String get gallerySectionRail => 'Rail and channel tiles';

  @override
  String get gallerySampleGroup => 'General';

  @override
  String get sourcesTitle => 'Sources';

  @override
  String get sourcesNote =>
      'Sources refresh at launch when their last update is more than 24 hours old. Your favourites and progress are kept.';

  @override
  String get sourcesSwipeHint =>
      'Swipe a source to the left to refresh, edit or delete it.';

  @override
  String get sourceTypeM3u => 'M3U';

  @override
  String get sourceTypeXtream => 'Xtream';

  @override
  String sourceChannelCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString channels',
      one: '1 channel',
      zero: 'no channels',
    );
    return '$_temp0';
  }

  @override
  String get sourceUpdatedJustNow => 'Updated just now';

  @override
  String sourceUpdatedMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Updated $countString min ago';
  }

  @override
  String sourceUpdatedHours(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Updated $countString h ago';
  }

  @override
  String sourceUpdatedDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Updated $countString days ago',
      one: 'Updated 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get sourceNeverUpdated => 'Never updated';

  @override
  String get sourceStatusUpToDate => 'Up to date';

  @override
  String get sourceStatusDisabled => 'Disabled';

  @override
  String get sourceStatusUpdating => 'Updating…';

  @override
  String sourceActiveLabel(String name) {
    return 'Source $name enabled';
  }

  @override
  String sourceRefreshLabel(String name) {
    return 'Refresh $name';
  }

  @override
  String sourceOptionsLabel(String name) {
    return 'Options for $name';
  }

  @override
  String get sourceActionRefresh => 'Refresh';

  @override
  String get sourceActionEdit => 'Edit';

  @override
  String get sourceActionDelete => 'Delete';

  @override
  String get sourceRefreshNow => 'Refresh now';

  @override
  String get sourceActiveRow => 'Source enabled';

  @override
  String get sourceEditRow => 'Edit source';

  @override
  String get sourceDeleteRow => 'Delete source';

  @override
  String get sourceErrorUnreachable => 'Server unreachable';

  @override
  String sourceErrorAccessDenied(int code) {
    return 'Access denied ($code)';
  }

  @override
  String sourceErrorNotFound(int code) {
    return 'Playlist not found ($code)';
  }

  @override
  String sourceErrorServer(int code) {
    return 'Server error ($code)';
  }

  @override
  String get sourceErrorBadCertificate => 'Certificate rejected';

  @override
  String get sourceErrorUnreadableFile => 'Unreadable file';

  @override
  String get sourceErrorNotM3u => 'Not an M3U playlist';

  @override
  String get sourceErrorEmpty => 'No channels';

  @override
  String get sourceErrorStorage => 'Update failed';

  @override
  String sourceDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String sourceDeleteText(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Its $countString channels, favourites and history will be removed from this device.',
      one: 'Its channel, favourites and history will be removed from this device.',
      zero: 'Its favourites and history will be removed from this device.',
    );
    return '$_temp0';
  }

  @override
  String get sourceDeleteConfirm => 'Delete source';

  @override
  String sourceDeleted(String name) {
    return '“$name” deleted';
  }

  @override
  String get editSourceTitle => 'Edit source';

  @override
  String get editSourceSave => 'Save';

  @override
  String get editSourceFileHint => 'Refresh the source to pick another file.';

  @override
  String editSourceSaved(String name) {
    return '“$name” saved';
  }

  @override
  String get gallerySectionToggle => 'Toggle';

  @override
  String get gallerySectionDialog => 'Dialog and sheet';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGroupContent => 'Content';

  @override
  String get settingsGroupPlayback => 'Playback';

  @override
  String get settingsGroupDisplay => 'Display';

  @override
  String get settingsGroupStorage => 'Storage';

  @override
  String get settingsGroupPrivacy => 'Privacy';

  @override
  String get settingsGroupStoragePrivacy => 'Storage and privacy';

  @override
  String get settingsGroupAbout => 'About';

  @override
  String get settingsSourcesSubtitle => 'M3U playlists and Xtream accounts';

  @override
  String settingsSourcesActive(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString active',
      one: '1 active',
      zero: 'none active',
    );
    return '$_temp0';
  }

  @override
  String get settingsBuffer => 'Buffer';

  @override
  String settingsBufferValue(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString s';
  }

  @override
  String get settingsBufferText =>
      'A larger buffer means fewer interruptions but a slower recovery after one. Applies from the next playback.';

  @override
  String get settingsUserAgent => 'Default User-Agent';

  @override
  String get settingsUserAgentSubtitle => 'Used when the source sets none';

  @override
  String get settingsReferer => 'Default Referer';

  @override
  String get settingsRefererNone => 'None';

  @override
  String get settingsHeaders => 'Default HTTP headers';

  @override
  String get settingsHeadersText =>
      'Sent for any source or channel that sets none.';

  @override
  String get settingsUserAgentField => 'User-Agent';

  @override
  String settingsUserAgentHint(String value) {
    return 'Empty: $value';
  }

  @override
  String get settingsRefererField => 'Referer';

  @override
  String get settingsRefererPlaceholder => 'None';

  @override
  String get settingsRefererHint => 'Empty: no Referer';

  @override
  String get settingsAudioLanguage => 'Preferred audio language';

  @override
  String get settingsAudioLanguageApp => 'App language';

  @override
  String get settingsAudioLanguageText =>
      'Track picked when playback starts, if the stream offers it.';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsImageCache => 'Image cache';

  @override
  String get settingsClearCache => 'Clear cache';

  @override
  String settingsCacheCleared(String size) {
    return '$size freed';
  }

  @override
  String get settingsCacheClearFailed =>
      'Couldn\'t clear the cache. Try again.';

  @override
  String settingsSizeMb(String value) {
    return '$value MB';
  }

  @override
  String settingsSizeKb(String value) {
    return '$value KB';
  }

  @override
  String get settingsCrashReports => 'Crash reports';

  @override
  String get settingsCrashReportsSubtitle =>
      'Off by default. Kept on this device, nothing is sent.';

  @override
  String get settingsCrashReportsView => 'View reports';

  @override
  String settingsCrashReportsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reports',
      one: '1 report',
      zero: 'none',
    );
    return '$_temp0';
  }

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Open source licences';

  @override
  String get settingsNoContent => 'DAStv provides no content.';

  @override
  String settingsNoContentWithVersion(String version) {
    return 'DAStv $version · provides no content.';
  }

  @override
  String get crashReportsTitle => 'Crash reports';

  @override
  String get crashReportsEmptyTitle => 'No reports';

  @override
  String get crashReportsEmptyText =>
      'If the app crashes, the report will appear here. It stays on this device.';

  @override
  String get crashReportsNote =>
      'The last 5 reports stay on this device, with addresses and credentials hidden. Nothing is sent without you.';

  @override
  String get crashReportTitle => 'Crash report';

  @override
  String get crashReportGitHub => 'Report on GitHub';

  @override
  String get crashReportCopy => 'Copy';

  @override
  String get crashReportCopied => 'Report copied';

  @override
  String get crashReportClose => 'Close';

  @override
  String get crashReportOpenFailed =>
      'Couldn\'t open the browser. Copy the report instead.';

  @override
  String get gallerySectionSettingsGroup => 'Settings group';

  @override
  String get settingsCheckUpdate => 'Check for updates';

  @override
  String get settingsCheckingUpdate => 'Checking…';

  @override
  String get updateAvailableTitle => 'New version available';

  @override
  String updateAvailableText(String latest, String current) {
    return 'DAStv $latest is available. You are using $current.';
  }

  @override
  String get updateOpenRelease => 'View the new version';

  @override
  String get updateLater => 'Later';

  @override
  String updateUpToDate(String version) {
    return 'DAStv is up to date (version $version).';
  }

  @override
  String get updateCheckFailed =>
      'Couldn\'t check for updates. Check your connection.';

  @override
  String get updateOpenFailed => 'Couldn\'t open the browser.';

  @override
  String get devUpdateTrial => 'Update trial (prereleases)';

  @override
  String get welcomeChoiceXtream => 'Xtream Codes account';

  @override
  String get welcomeChoiceXtreamText =>
      'Server, username and password from your provider.';

  @override
  String get addSourceTypeXtream => 'Xtream Codes';

  @override
  String get addSourceTypeM3uShort => 'M3U';

  @override
  String get addSourceTypeXtreamShort => 'Xtream';

  @override
  String get addSourceTypeFileShort => 'File';

  @override
  String get addSourceXtreamIntro =>
      'Your credentials stay on this device, in the system\'s secure vault.';

  @override
  String get addSourceXtreamIntroMobile =>
      'Your credentials stay on this phone, in the secure keychain.';

  @override
  String get addSourceServer => 'Server';

  @override
  String get addSourceUsername => 'Username';

  @override
  String get addSourcePassword => 'Password';

  @override
  String get addSourceXtreamEpgPlaceholder =>
      'Use the provider\'s guide (xmltv.php)';

  @override
  String get addSourceXtreamEpgHint =>
      'Leave empty to use the guide provided by the server.';

  @override
  String get addSourceConnect => 'Sign in';

  @override
  String get importConnecting => 'Connecting to the server…';

  @override
  String get importDownloadingChannels => 'Downloading channels…';

  @override
  String get importGuide => 'Downloading the programme guide…';

  @override
  String importDoneGuide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmes',
      one: '1 programme',
      zero: 'no programmes',
    );
    return 'guide: $_temp0';
  }

  @override
  String get importDoneGuideFailed => 'guide unavailable';

  @override
  String get errorServerInvalid =>
      'Enter the server address, for example http://provider.example:8080.';

  @override
  String get errorUsernameMissing => 'Enter the username from your provider.';

  @override
  String get errorPasswordMissing => 'Enter the password from your provider.';

  @override
  String get errorXtreamRejected =>
      'Username or password rejected by the server.';

  @override
  String get errorNotXtream =>
      'This server doesn\'t respond like an Xtream Codes server. Check the address from your provider.';

  @override
  String get errorXtreamEmpty => 'This account has no channels.';

  @override
  String get errorCredentialsMissing =>
      'This source\'s credentials are no longer on this device. Enter them again.';

  @override
  String get errorVault =>
      'Couldn\'t use the system\'s secure vault. Unlock it, then try again.';

  @override
  String get sourceErrorRejected => 'Credentials rejected';

  @override
  String get sourceErrorNotXtream => 'Unexpected server response';

  @override
  String get sourceErrorCredentialsMissing => 'Missing credentials';

  @override
  String get sourceErrorVault => 'Vault unavailable';

  @override
  String sourceMaxConnections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count connections max',
      one: '1 connection max',
    );
    return '$_temp0';
  }

  @override
  String sourceExpiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String sourceExpiredOn(String date) {
    return 'Expired $date';
  }

  @override
  String get sourceAccountExpired => 'Account expired';

  @override
  String get sourceAccountSuspended => 'Account suspended';

  @override
  String get editSourcePasswordKeep => 'Unchanged';

  @override
  String get editSourcePasswordHint =>
      'Leave empty to keep the current password.';

  @override
  String get playerFailureCredentialsMissing =>
      'This source\'s credentials are no longer on this device. Enter them again in Settings › Sources.';

  @override
  String programmeMinutes(int count) {
    return '$count min';
  }

  @override
  String programmeHours(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String programmeRemainingMinutes(int count) {
    return '$count min left';
  }

  @override
  String programmeRemainingHours(int hours, String minutes) {
    return '$hours h $minutes left';
  }

  @override
  String programmeNextOn(String channel) {
    return 'Next on $channel';
  }

  @override
  String programmeNext(String time, String title) {
    return 'Next $time · $title';
  }

  @override
  String get guideTitle => 'TV guide';

  @override
  String get guideNow => 'Now';

  @override
  String get guideYesterday => 'Yesterday';

  @override
  String get guideToday => 'Today';

  @override
  String get guideTomorrow => 'Tomorrow';

  @override
  String get guideDay => 'Day';

  @override
  String get guideNoInformation => 'No programme information';

  @override
  String get guideNoInformationShort => 'No information';

  @override
  String get guideWatch => 'Watch';

  @override
  String get guideEmptyTitle => 'No TV guide';

  @override
  String get guideEmptyText =>
      'Your sources don\'t provide a guide yet. Add an XMLTV guide address in Settings › Sources.';

  @override
  String get guideManageSources => 'Manage sources';

  @override
  String guideCellSemantics(String title, String channel, String range) {
    return '$title, $channel, $range';
  }

  @override
  String get searchProgrammesSection => 'Programmes';

  @override
  String get searchFilterAll => 'All';

  @override
  String get searchFilterChannels => 'Channels';

  @override
  String get searchFilterProgrammes => 'Programmes';

  @override
  String get sourceGuideProvider => 'Guide: provider';

  @override
  String get searchLiveBadge => 'Live';

  @override
  String programmeUntil(String time) {
    return 'until $time';
  }

  @override
  String searchProgrammeSemantics(String title, String channel, String when) {
    return '$title, $channel, $when';
  }

  @override
  String get gallerySectionEpg => 'TV guide';

  @override
  String get gallerySampleProgramNext => 'The big debate';

  @override
  String get gallerySampleProgramDoc => 'Peaks of the world';

  @override
  String get gallerySampleProgramDesc =>
      'In Nepal, a team of guides prepares the latest climb of the season.';

  @override
  String get sourceStatusUpdatingGuide => 'Updating guide…';

  @override
  String get addSourceGuideChooseFile => 'Choose a file…';

  @override
  String get addSourceGuideRemoveFile => 'Remove';

  @override
  String get addSourceGuideFileHint =>
      'This guide does not update by itself: choose the file again to refresh it.';

  @override
  String get importGuideFile => 'Reading the TV guide…';

  @override
  String get sourceGuideLocal => 'Guide: local file';

  @override
  String get sourceGuideUnreadable => 'Guide unreadable';

  @override
  String get settingsGuide => 'Programme guide';

  @override
  String get settingsGuideOn => 'Default';

  @override
  String get settingsGuideOff => 'Sources only';

  @override
  String get defaultGuideTitle => 'Default guide';

  @override
  String get defaultGuideText =>
      'A public guide, updated daily, for channels whose source has no guide. It comes from epgshare01, a third-party service that receives the device\'s IP address at each update.';

  @override
  String get defaultGuideToggleSubtitle =>
      'About 200 MB a day, while the app is open';

  @override
  String get defaultGuideUrl => 'Guide address';

  @override
  String get defaultGuideUrlHint =>
      'XMLTV file, .xml or .xml.gz. Leave empty to restore the suggested address.';

  @override
  String get defaultGuideMobileData => 'Allow mobile data';

  @override
  String get defaultGuideMobileDataSubtitle =>
      'Otherwise, the update waits for Wi-Fi';

  @override
  String get defaultGuideUpdateNow => 'Update now';

  @override
  String defaultGuideUpdating(String percent) {
    return 'Updating… $percent';
  }

  @override
  String get defaultGuideUpdatingUnknown => 'Updating…';

  @override
  String get defaultGuideWaitingWifi => 'Waiting for Wi-Fi';

  @override
  String get defaultGuideFailed => 'Last update failed';

  @override
  String get defaultGuideNever => 'Not updated yet';

  @override
  String defaultGuideProgrammes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString programmes',
      one: '1 programme',
      zero: 'no programmes',
    );
    return '$_temp0';
  }

  @override
  String get defaultGuideOfferTitle => 'Add the default guide?';

  @override
  String get defaultGuideOfferText =>
      'A public guide, updated daily, for channels whose source has no guide: about 200 MB a day, over Wi-Fi. It comes from epgshare01, a third-party service. You can change this in Settings.';

  @override
  String get defaultGuideOfferAccept => 'Turn on';

  @override
  String get defaultGuideOfferLater => 'Later';

  @override
  String get guideEnableDefault => 'Turn on the default guide';

  @override
  String get sourceGuideDefault => 'Guide: default';

  @override
  String get actionClose => 'Close';

  @override
  String get defaultGuideFailedDownload => 'Failed: guide unreachable';

  @override
  String get defaultGuideFailedInvalid => 'Failed: not an XMLTV guide';

  @override
  String get defaultGuideFailedStorage => 'Failed: could not be saved';

  @override
  String importDoneMovies(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString movies',
      one: '1 movie',
    );
    return '$_temp0';
  }

  @override
  String get moviesSearch => 'Search movies';

  @override
  String get moviesRecent => 'Recently added';

  @override
  String get moviesAll => 'All';

  @override
  String get moviesFavorites => 'Favorites';

  @override
  String get moviesUncategorized => 'Uncategorized';

  @override
  String get moviesCategories => 'Movie categories';

  @override
  String get moviesGenre => 'Genre';

  @override
  String get moviesYear => 'Year';

  @override
  String get moviesAllGenres => 'All';

  @override
  String get moviesAllYears => 'All';

  @override
  String moviesGenreFilter(String value) {
    return 'Genre: $value';
  }

  @override
  String moviesYearFilter(String value) {
    return 'Year: $value';
  }

  @override
  String moviesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString titles',
      one: '1 title',
      zero: 'No titles',
    );
    return '$_temp0';
  }

  @override
  String get moviesNoResultsTitle => 'No movies found';

  @override
  String moviesNoResultsText(String query) {
    return 'No title contains “$query”.';
  }

  @override
  String get moviesNoMatchTitle => 'No movies';

  @override
  String get moviesNoMatchText => 'Try another genre or year.';

  @override
  String get moviesNoFavoritesTitle => 'No favorite movies';

  @override
  String get moviesNoFavoritesText =>
      'Add a movie to your favorites from its page.';

  @override
  String get movieNew => 'New';

  @override
  String get movieKind => 'Movie';

  @override
  String movieDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String movieDurationHours(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String movieRating(String value) {
    return 'Rating $value';
  }

  @override
  String get movieTrailer => 'Trailer';

  @override
  String get movieTrailerFailed => 'Couldn\'t open the trailer.';

  @override
  String get movieAbout => 'About';

  @override
  String get movieDirector => 'Director';

  @override
  String get movieCast => 'Cast';

  @override
  String get movieGenre => 'Genre';

  @override
  String get movieSource => 'Source';

  @override
  String get movieSameCategory => 'In the same category';

  @override
  String get genreAction => 'Action';

  @override
  String get genreAdventure => 'Adventure';

  @override
  String get genreAnimation => 'Animation';

  @override
  String get genreComedy => 'Comedy';

  @override
  String get genreCrime => 'Crime';

  @override
  String get genreDocumentary => 'Documentary';

  @override
  String get genreDrama => 'Drama';

  @override
  String get genreFamily => 'Family';

  @override
  String get genreFantasy => 'Fantasy';

  @override
  String get genreHistory => 'History';

  @override
  String get genreHorror => 'Horror';

  @override
  String get genreMusic => 'Music';

  @override
  String get genreRomance => 'Romance';

  @override
  String get genreScienceFiction => 'Science fiction';

  @override
  String get genreThriller => 'Thriller';

  @override
  String get genreWar => 'War';

  @override
  String get genreWestern => 'Western';

  @override
  String get playerBack10 => 'Back 10 seconds';

  @override
  String get playerForward10 => 'Forward 10 seconds';

  @override
  String get playerPosition => 'Playback position';

  @override
  String playerPositionValue(String elapsed, String total) {
    return '$elapsed of $total';
  }

  @override
  String get searchFilterMovies => 'Movies';

  @override
  String get searchMoviesSection => 'Movies';

  @override
  String get settingsVodPrefixes => 'Movie and series prefixes';

  @override
  String get settingsVodPrefixesSubtitle => 'Groups kept out of live TV';

  @override
  String get settingsVodPrefixesText =>
      'M3U playlist groups starting with one of these words are filed as movies and series. Applied at the next source refresh.';

  @override
  String get settingsVodPrefixesField => 'Prefixes';

  @override
  String get settingsVodPrefixesHint =>
      'Comma-separated. Empty: the default prefixes.';

  @override
  String settingsImageCacheUsage(String used, String limit) {
    return '$used of $limit';
  }

  @override
  String get settingsImageCacheLimit => 'Cache limit';

  @override
  String get settingsImageCacheLimitText =>
      'Beyond it, the least recently seen images are deleted.';

  @override
  String settingsSizeGb(int value) {
    return '$value GB';
  }

  @override
  String get gallerySectionPoster => 'Poster';

  @override
  String get gallerySectionVodScrubber => 'VOD time bar';

  @override
  String importDoneSeries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 series',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoNextEpisode => 'Autoplay next episode';

  @override
  String get libraryCatalog => 'Catalogue';

  @override
  String get seriesSearch => 'Search series';

  @override
  String seriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 series',
      zero: 'No series',
    );
    return '$_temp0';
  }

  @override
  String get seriesAll => 'All';

  @override
  String get seriesWatched => 'Recently watched';

  @override
  String get seriesCategories => 'Series categories';

  @override
  String get seriesNoResultsTitle => 'No series found';

  @override
  String get seriesNoFavoritesTitle => 'No favourite series';

  @override
  String get seriesNoFavoritesText =>
      'Add a series to your favourites from its page.';

  @override
  String get seriesNoMatchTitle => 'No series';

  @override
  String get seriesKind => 'Series';

  @override
  String seriesSeasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seasons',
      one: '1 season',
    );
    return '$_temp0';
  }

  @override
  String seriesEpisodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
      zero: 'No episodes',
    );
    return '$_temp0';
  }

  @override
  String seriesSeenCount(int count) {
    return '$count watched';
  }

  @override
  String seriesSeason(int season) {
    return 'Season $season';
  }

  @override
  String get seriesSeasonPicker => 'Season';

  @override
  String seriesPlayEpisode(String code) {
    return 'Play $code';
  }

  @override
  String get seriesLoadingEpisodes => 'Loading episodes…';

  @override
  String get seriesNoEpisodes => 'No episodes yet.';

  @override
  String episodeNumber(int number) {
    return 'Episode $number';
  }

  @override
  String episodeListTitle(int number, String title) {
    return '$number. $title';
  }

  @override
  String episodeCode(int season, int number) {
    return 'S$season · E$number';
  }

  @override
  String get episodeSeen => 'Watched';

  @override
  String get playerEpisodes => 'Episodes';

  @override
  String upNextCountdown(int seconds) {
    return 'Next episode in $seconds s';
  }

  @override
  String get upNextPlayNow => 'Play now';

  @override
  String get searchFilterSeries => 'Series';

  @override
  String get searchMoviesAndSeriesSection => 'Movies and series';

  @override
  String get gallerySectionEpisode => 'Episode';

  @override
  String get gallerySectionUpNext => 'Up next';

  @override
  String get resumeTitle => 'Continue watching';

  @override
  String resumeAt(String time) {
    return 'Resume at $time';
  }

  @override
  String get resumeFromStart => 'From the beginning';

  @override
  String get resumePromptTitle => 'Resume playback?';

  @override
  String resumePromptText(String time, String duration) {
    return 'You stopped at $time of $duration.';
  }

  @override
  String resumePromptTextNoDuration(String time) {
    return 'You stopped at $time.';
  }

  @override
  String resumeProgress(String time, String duration) {
    return '$time of $duration';
  }

  @override
  String seriesResumeEpisode(String code) {
    return 'Resume $code';
  }

  @override
  String get resumeKindMovie => 'Movie';

  @override
  String get gallerySectionMediaCard => 'Media card';

  @override
  String get gallerySectionTvFocus => 'TV focus';

  @override
  String get galleryStateRest => 'At rest';

  @override
  String get pairingTitle => 'From your phone';

  @override
  String get pairingText =>
      'Scan the code with your camera, then paste your playlist URL or your Xtream credentials.';

  @override
  String get pairingAddressIntro =>
      'Or open this address on a device on the same Wi-Fi network';

  @override
  String get pairingCodeIntro => 'and enter the code';

  @override
  String get pairingQrLabel => 'Pairing QR code';

  @override
  String pairingCodeLabel(String code) {
    return 'Pairing code: $code';
  }

  @override
  String get pairingStarting => 'Preparing pairing…';

  @override
  String get pairingPhoneSeen => 'Phone connected. Waiting for it to send…';

  @override
  String get pairingNetworkHint =>
      'Nothing received yet. Check that your phone is on the same Wi-Fi as the TV: guest networks and some routers block traffic between devices. You can also enter the source with the remote.';

  @override
  String get pairingNoNetwork =>
      'The TV is not connected to a local network. Enter the source with the remote.';

  @override
  String get pairingUnavailable =>
      'Pairing could not start. Try again or enter the source with the remote.';

  @override
  String get pairingExpired =>
      'Pairing stopped after 5 minutes without activity.';

  @override
  String get pairingClosed =>
      'Pairing stopped after too many invalid attempts.';

  @override
  String get pairingRestart => 'Restart pairing';

  @override
  String pairingFailed(String message) {
    return 'Source refused: $message Correct it on your phone.';
  }

  @override
  String get pairingCancelledOnTv => 'The source was cancelled on the TV.';

  @override
  String get tvRemoteEntry => 'Enter with the remote';

  @override
  String get tvUsePhone => 'Use your phone instead';

  @override
  String get welcomeTvText =>
      'Add the playlist or account from your provider. The easiest way: from your phone.';

  @override
  String get addSourceTvText =>
      'Add an M3U playlist or an Xtream Codes account. The easiest way: from your phone.';

  @override
  String get addSourceTvKeyboardTip =>
      'Tip: the system keyboard opens if your remote supports it.';

  @override
  String get tvKeyboardLabel => 'Keyboard';

  @override
  String get tvKeyBackspace => 'Delete';

  @override
  String get tvKeyEnter => 'Enter';

  @override
  String get tvKeyShift => 'Shift';

  @override
  String get tvKeyShiftShort => 'SHIFT';

  @override
  String get tvKeySymbols => 'Numbers and symbols';

  @override
  String get tvKeyLetters => 'Letters';

  @override
  String get pairingPageTitle => 'Add a source to DAStv';

  @override
  String get pairingPageCodeHeading => 'Enter the TV code';

  @override
  String get pairingPageCodeText =>
      'The 6-digit code is shown on the TV screen, under the address.';

  @override
  String get pairingPageCodeField => '6-digit code';

  @override
  String get pairingPageCodeSubmit => 'Continue';

  @override
  String get pairingPageCodeWrong =>
      'This code does not match. Check the code shown on the TV.';

  @override
  String get pairingPageFormHeading => 'Add a source on the TV';

  @override
  String get pairingPageNameHint =>
      'Optional. Otherwise the TV suggests a name.';

  @override
  String get pairingPageSubmit => 'Send to the TV';

  @override
  String get pairingPageSending => 'Sending… The TV is adding the source.';

  @override
  String get pairingPageWarning =>
      'This information travels unencrypted over your Wi-Fi network. Do not send your credentials from a public Wi-Fi.';

  @override
  String get pairingPageDoneHeading => 'Source added';

  @override
  String get pairingPageDoneText =>
      'You can close this page and pick up the remote.';

  @override
  String get pairingPageRefusedHeading => 'Link expired';

  @override
  String get pairingPageRefusedText =>
      'This link is no longer valid. Scan the code shown on the TV, or open the address and enter the new code.';

  @override
  String get pairingPageBusyHeading => 'Adding in progress';

  @override
  String get pairingPageBusyText =>
      'The TV is already adding a source. Look at the TV screen.';

  @override
  String get pairingPageClosedHeading => 'Pairing stopped';

  @override
  String get pairingPageClosedText =>
      'Too many invalid attempts. Restart pairing from the TV.';

  @override
  String get tvKeySpace => 'space';

  @override
  String get tvKeyClear => 'Clear';

  @override
  String get searchTvHint => 'Results from the 2nd letter, ignoring accents.';

  @override
  String get addSourceServerHint =>
      'Address from your provider, port included.';

  @override
  String get gallerySectionTvPairing => 'TV pairing';

  @override
  String get gallerySectionTvKeyboard => 'TV keyboard';

  @override
  String get gallerySectionTvChannelPanel => 'TV channel list';

  @override
  String get channelsAllChannels => 'All channels';

  @override
  String get guideChannelsFilter => 'Guide channels';

  @override
  String get guideTvHint => 'OK to watch';

  @override
  String get guideSelectedProgramme => 'Selected programme';
}
