// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get library => 'Library';

  @override
  String get importString => 'Import';

  @override
  String get history => 'History';

  @override
  String get preferences => 'Preferences';

  @override
  String get score => 'Score';

  @override
  String get share => 'Share';

  @override
  String get audioIntelligenceOffline => 'Audio intelligence offline';

  @override
  String get homeSubtitle =>
      'Local library, fidelity analysis, spectrogram, and playback in a single organized flow.';

  @override
  String get scannedAudioFiles => 'Scanned audio files';

  @override
  String get noSongsImportedYet => 'No songs imported yet.';

  @override
  String get quickAccessLatestFiles =>
      'Quick access to the latest detected files.';

  @override
  String get importAudioToStart =>
      'Import audio to start building your visual history.';

  @override
  String get historyOnHome => 'History on home';

  @override
  String get latestAnalysisHome =>
      'Latest Analysis without leaving this screen.';

  @override
  String get noSavedAnalysisYet => 'No saved analysis yet.';

  @override
  String get seeFullHistory => 'See full history';

  @override
  String get importedFiles => 'Imported files';

  @override
  String get allContentAvailableOffline =>
      'All content remains available offline.';

  @override
  String get notSongsYet => 'No songs imported yet';

  @override
  String get importAudioToStartAnalysis =>
      'Import an audio file to start analyzing it.';

  @override
  String get analysisHistory => 'Analysis history';

  @override
  String get savedAnalysis => 'Saved analysis';

  @override
  String get checkLocalHistory =>
      'Check the local history of previously executed results.';

  @override
  String get noSavedAnalysis => 'No saved analysis';

  @override
  String get unknownTrack => 'Unknown track';

  @override
  String get importAudioFile => 'Import audio file';

  @override
  String get guidedSelection => 'Guided selection';

  @override
  String get fileCopiedToInternal =>
      'The file is copied to the internal library for offline use.';

  @override
  String get supportedFormats => 'Supported formats';

  @override
  String get supportedFormatsList =>
      'WAV, FLAC, ALAC, AIFF, WV, APE, MP3, AAC, M4A, OGG, OPUS, DSF, and DFF.';

  @override
  String get recommendationFormat =>
      'Recommendation: for real frequency spectrograms in this version, WAV PCM and DSF with high sample rate show the ultrasonic zone better.\n\nNote on .dsf format: It is 100% supported but natively slower to process because the app must internally decode to PCM on every analysis.';

  @override
  String get selectFile => 'Select file';

  @override
  String get whatHappensNext => 'What happens next';

  @override
  String get step1 => '1. The file is copied to the app\'s internal storage.';

  @override
  String get step2 => '2. It is registered in SQLite.';

  @override
  String get step3 =>
      '3. You can analyze, play, and share it without a network.';

  @override
  String get audioDetail => 'Audio Detail';

  @override
  String get songNotFound => 'Song not found';

  @override
  String get size => 'Size';

  @override
  String get localPath => 'Local path';

  @override
  String get noPngSavedYet =>
      'No spectrogram PNG saved yet. Open the spectrogram view to generate it automatically.';

  @override
  String get spectrogramPng => 'Spectrogram PNG';

  @override
  String get couldNotLoadPng => 'Could not load saved PNG.';

  @override
  String get view => 'View';

  @override
  String get download => 'Download';

  @override
  String get pngSavedToDevice => 'PNG saved to device';

  @override
  String get couldNotExportPng => 'Could not export PNG';

  @override
  String get savedPng => 'Saved PNG';

  @override
  String get latestAnalysis => 'Latest Analysis';

  @override
  String get play => 'Play';

  @override
  String get spectrogram => 'Spectrogram';

  @override
  String get mappingPcm => 'Mapping PCM...';

  @override
  String get analyze => 'Analyze';

  @override
  String get converting => 'Converting...';

  @override
  String get downloadTooltip => 'Save or Share';

  @override
  String get spectrogramOf => 'Spectrogram of';

  @override
  String get waitProcessTakesTime => 'Wait, this process takes time...';

  @override
  String get maxScale => 'Max scale:';

  @override
  String get estimatedCutoff => 'Estimated cutoff:';

  @override
  String get colorMeaningTitle => 'Legend: noise vs rate data';

  @override
  String get colorMeaningText =>
      'Blue/black: noise floor or very low energy. Green: useful energy in the signal. Yellow/Orange/Red: strong rate data and harmonics with greater presence.';

  @override
  String get couldNotGenerateSpectrogram => 'Could not generate spectrogram:';

  @override
  String get noAnalysisData => 'No analysis data.';

  @override
  String get technicalReviewLocal =>
      'Technical review of the locally performed analysis.';

  @override
  String get codec => 'Codec';

  @override
  String get heuristic => 'Heuristic';

  @override
  String get shareSummary => 'Share summary';

  @override
  String get fileMetadata => 'File metadata';

  @override
  String get titleLabel => 'Title';

  @override
  String get artistLabel => 'Artist';

  @override
  String get albumLabel => 'Album';

  @override
  String get genreLabel => 'Genre';

  @override
  String get yearLabel => 'Year';

  @override
  String get channelsLabel => 'Channels';

  @override
  String get songLabel => 'Song';

  @override
  String get formatLabel => 'Format';

  @override
  String get classificationLabel => 'Classification';

  @override
  String get analysisResult => 'Analysis result';

  @override
  String get visualTheme => 'Visual Theme';

  @override
  String get themeSubtitle => 'Interface color selector.';

  @override
  String get darkTheme => 'Dark Mode (Default)';

  @override
  String get lightTheme => 'Light Mode';

  @override
  String get bananaTheme => 'Banana Mode';

  @override
  String get oledTheme => 'OLED Mode';

  @override
  String get credits => 'Credits';

  @override
  String get creditsSubtitle => 'References and project authorship.';

  @override
  String get devAndDesign => 'Development and design';

  @override
  String get betaTester => 'Beta tester and improvements';

  @override
  String get analysisEngine => 'Analysis engine';

  @override
  String get analysisEngineSubtitle =>
      'Heuristic MVP v2 with FFT spectral cutoff detection.';

  @override
  String get spectrogramSettingsSubtitle =>
      'Real Radix-2 FFT + on-demand HD Re-FFT with lossless vector zoom.';

  @override
  String get madeWithLove => 'Made with love for audio lovers ❤️';

  @override
  String get couldNotPlay => 'Could not play:';

  @override
  String get player => 'Player';

  @override
  String get playbackControl => 'Playback control';

  @override
  String get localAudioOffline => 'Local offline audio with just_audio.';

  @override
  String get pause => 'Pause';

  @override
  String get stop => 'Stop';

  @override
  String get dsfPlaybackWarning =>
      'The DSF (DSD) format cannot be played live due to Android\'s native audio engine constraints, though it can still be perfectly analyzed offline.';

  @override
  String get tracks => 'Tracks';

  @override
  String get avgScore => 'Avg score';

  @override
  String get seeAll => 'See all';

  @override
  String get deleteTrackTitle => 'Delete track';

  @override
  String deleteTrackConfirm(String title) {
    return 'Delete \"$title\" from your local library and clear its cache?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String tracksImportedCount(int count) {
    return '$count tracks imported';
  }

  @override
  String filesImportedCount(int count) {
    return '$count files imported';
  }

  @override
  String get multipleFiles => 'Multiple';

  @override
  String get sort => 'Sort';

  @override
  String get sortRecent => 'Most recent';

  @override
  String get sortTitle => 'Title (A-Z)';

  @override
  String get sortScore => 'Highest Score';

  @override
  String get searchLibraryHint => 'Search by title, artist, or format...';

  @override
  String get filterAll => 'All';

  @override
  String get noTracksMatchFilter => 'No tracks match this filter.';

  @override
  String get duration => 'Duration';

  @override
  String get inspectorHd => 'HD Inspector';

  @override
  String get dsfConvertFailed => 'Could not convert DSF file.';

  @override
  String get dsfConvertError => 'Error converting DSF:';

  @override
  String get paletteClassicSpek => 'Classic (Spek)';

  @override
  String get paletteThermal => 'Thermal';

  @override
  String get paletteViolet => 'Violet';

  @override
  String get paletteEmerald => 'Emerald';

  @override
  String get recalculateFft => 'Recalculate FFT';

  @override
  String get confidenceShort => 'conf.';

  @override
  String get showTechEvidence => 'Show technical evidence';

  @override
  String get hideTechEvidence => 'Hide technical evidence';

  @override
  String get scaleLog => 'Scale: Log';

  @override
  String get scaleLinear => 'Scale: Linear';

  @override
  String get scaleLogShort => 'Log';

  @override
  String get scaleLinearShort => 'Linear';

  @override
  String get realDbLabel => 'Real (-120 dB)';

  @override
  String get contrastDbLabel => 'Contrast (-90 dB)';

  @override
  String get realDbShort => 'Real (-120dB)';

  @override
  String get contrastDbShort => 'Contrast (-90dB)';

  @override
  String get expandHd => 'Expand HD';

  @override
  String get tapGraphHint =>
      'Tap the graph to open the HD inspector (16x vector zoom + lossless Re-FFT + rotation).';

  @override
  String get cutoffPrefix => 'Cutoff ~';

  @override
  String get verdictReal => 'Authentic / Uncut';

  @override
  String get verdictFake => 'Possible Upsample / Lossy';

  @override
  String get verdictInconclusive => 'Inconclusive';

  @override
  String get diagNoPcmSummary =>
      'Automatic analysis limited: exact PCM decoding unavailable.';

  @override
  String get diagNoPcmRealEv =>
      'File scanned successfully, but without native PCM decoding.';

  @override
  String get diagNoPcmFakeEv =>
      'Could not validate true frequency spectral response.';

  @override
  String diagFakeSummary(String cutoff) {
    return 'Sharp spectral cutoff near $cutoff; typical pattern of lossy codec or upsample.';
  }

  @override
  String get diagFakeRealEv =>
      'Solid harmonic content in the audible mid-band.';

  @override
  String diagFakeEv1(String cutoff) {
    return 'Early spectral ceiling around $cutoff.';
  }

  @override
  String diagFakeEv2(String cutoff) {
    return 'Steep energy drop above $cutoff (typical of re-encoded MP3/AAC).';
  }

  @override
  String get diagFakeEvHiRes =>
      'No ultrasonic activity detected in Hi-Res container.';

  @override
  String diagRealHiResSummary(String cutoff) {
    return 'True ultrasonic extension up to $cutoff consistent with a Hi-Res master.';
  }

  @override
  String diagRealCdSummary(String cutoff) {
    return 'Full spectrum up to $cutoff with no lossy compression shelf.';
  }

  @override
  String diagRealEv1(String cutoff) {
    return 'Continuous spectral extension up to roughly $cutoff.';
  }

  @override
  String get diagRealEv2 =>
      'No abrupt brickwall shelf typical of MP3 (16 kHz) or AAC (18-19 kHz).';

  @override
  String get diagRealEvHiRes => 'Sustained real energy above 22 kHz.';

  @override
  String get diagRealNoCutEv => 'No early artificial cutoff detected.';

  @override
  String diagIncSummary(String cutoff) {
    return 'Measured extension up to $cutoff; may be a warm master or high-quality conversion.';
  }

  @override
  String diagIncRealEv(String cutoff) {
    return 'Solid energy continuity up to $cutoff.';
  }

  @override
  String diagIncFakeEv(String maxFreq) {
    return 'Upper band near $maxFreq shows gradual roll-off.';
  }

  @override
  String get guideTitle => 'Quick guide: Real or Fake? & dB scale';

  @override
  String get guideBody =>
      '• Real (-120 dB): native Spek scale with zero makeup. Shows all true energy down to the noise floor.\n• -100 dB / Contrast (-90 dB): simply hide very faint background noise so hard cutoffs stand out (audio is untouched).\n• Flat shelf ~16 kHz: MP3 ~128 kbps (fake if labeled FLAC/WAV).\n• Flat shelf ~18–20 kHz: MP3 192–320 kbps or AAC.\n• Clean signal up to ~22 kHz: True CD Lossless (44.1 kHz).\n• Real activity > 22–24 kHz: Authentic Hi-Res (88.2 / 96 / 192 kHz).';

  @override
  String get pinchZoomHint => 'Pinch to zoom (up to 8x) and pan';

  @override
  String get close => 'Close';

  @override
  String get inspectorTooltip => 'Hz / dB Inspector';

  @override
  String get rotateScreen => 'Rotate screen';

  @override
  String get exportHdPng => 'Export HD PNG';

  @override
  String get refreshCatalog => 'Refresh catalog';

  @override
  String get configureServer => 'Configure server';

  @override
  String importedOffline(String title) {
    return 'Imported offline: $title';
  }

  @override
  String get navidromeHeroTitle => 'Your Navidrome server in LossLesso';

  @override
  String get navidromeHeroSubtitle =>
      'Connect your Navidrome (Subsonic / OpenSubsonic) server to stream in raw lossless quality, download tracks untouched, and inspect their true spectrogram.';

  @override
  String get connectNavidromeBtn => 'Connect Navidrome server';

  @override
  String get navidromeFeature1Title => 'Direct spectral audit';

  @override
  String get navidromeFeature1Sub =>
      'Download untouched files (download.view) and verify whether your FLAC/Hi-Res tracks are authentic.';

  @override
  String get navidromeFeature2Title => 'RAW Lossless streaming';

  @override
  String get navidromeFeature2Sub =>
      'Play albums, playlists, and search results via direct stream without altering the original bitrate.';

  @override
  String get navidromeFeature3Title => 'Secure Subsonic auth';

  @override
  String get navidromeFeature3Sub =>
      'Uses salted MD5 token authentication (v1.16.1) compatible with local HTTP or HTTPS.';

  @override
  String get navidromeSearchHint => 'Search songs, albums, or artists...';

  @override
  String get tabRecent => 'Recent';

  @override
  String get tabAlbums => 'Albums';

  @override
  String get tabArtists => 'Artists';

  @override
  String get tabPlaylists => 'Playlists';

  @override
  String get noAlbumsAvailable => 'No albums available on the server.';

  @override
  String get noArtistsAvailable => 'No artists available.';

  @override
  String get noPlaylistsAvailable => 'No playlists available.';

  @override
  String get noSearchResults => 'No results found for your search.';

  @override
  String albumsCount(int count) {
    return '$count albums';
  }

  @override
  String tracksCount(int count) {
    return '$count tracks';
  }

  @override
  String songsCount(int count) {
    return '$count songs';
  }

  @override
  String get albumsHeader => 'Albums';

  @override
  String get songsHeader => 'Songs';

  @override
  String get playRawStreamTooltip => 'Play (Raw Stream)';

  @override
  String get hdSpectrogramTooltip => 'HD Spectrogram';

  @override
  String get importOfflineTooltip => 'Import offline';

  @override
  String get retry => 'Retry';

  @override
  String get navidromeNotConfigured => 'Navidrome server not configured.';

  @override
  String get connectNavidromeTitle => 'Connect Navidrome';

  @override
  String get serverUrlLabel => 'Server URL';

  @override
  String get enterServerUrl => 'Enter server URL';

  @override
  String get usernameLabel => 'Username';

  @override
  String get enterUsername => 'Enter username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get enterPassword => 'Enter password';

  @override
  String get navidromeConnectHint =>
      'Compatible with Navidrome / Subsonic / OpenSubsonic.\nOn local emulator use http://10.0.2.2:4533';

  @override
  String get authFailed => 'Authentication failed.';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get testAndConnect => 'Test & connect';

  @override
  String get repeat => 'Repeat';

  @override
  String get downloadAndAnalyzeHd => 'Download & analyze HD spectrogram';

  @override
  String get navidromeTrackUnavailable => 'Navidrome track unavailable.';

  @override
  String get spectrogramHdTitle => 'HD Spectrogram';

  @override
  String get spectrogramHdSubtitle =>
      'Default FFT engine and rendering preferences.';

  @override
  String get colorPalette => 'Color palette';

  @override
  String get logFreqScaleTitle => 'Logarithmic frequency scale';

  @override
  String get logFreqScaleSubtitle => 'Expands detail in bass and midrange';

  @override
  String get spectrogramCacheTitle => 'Spectrogram cache';

  @override
  String cacheUsedMb(String mb) {
    return '$mb MB used';
  }

  @override
  String get spectrogramCacheCleared => 'Spectrogram cache cleared';

  @override
  String get clear => 'Clear';

  @override
  String get navidromeServerTitle => 'Navidrome Server';

  @override
  String get navidromeServerSubtitle =>
      'OpenSubsonic / Subsonic connection for streaming and analysis.';

  @override
  String get notConnected => 'Not connected';

  @override
  String userLabel(String user) {
    return 'User: $user';
  }

  @override
  String get tapToConfigureNavidrome => 'Tap to configure URL and credentials';

  @override
  String get playbackSyncLine => 'Sync line';

  @override
  String get playbackSyncLineTitle => 'Synced playback line';

  @override
  String get playbackSyncLineSubtitle =>
      'Show a translucent moving line on the spectrogram while playing';

  @override
  String get miniPlayerClose => 'Stop and close player';

  @override
  String get listenTrack => 'Listen';

  @override
  String get pauseTrack => 'Pause';

  @override
  String get openPlayer => 'Open player';

  @override
  String get analyzeHdSpectrogram => 'Analyze HD spectrogram';

  @override
  String downloadingProgress(int percent) {
    return 'Downloading... $percent%';
  }

  @override
  String get downloadingUntouched => 'Downloading untouched audio...';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get appLanguageTitle => 'App language';

  @override
  String get appLanguageSubtitle => 'Follow device language or choose manually';

  @override
  String get langSystem => 'System';

  @override
  String get dynamicRangeTitle => 'Default dynamic range';

  @override
  String get fftQualityTitle => 'Spectrogram resolution';

  @override
  String get fftQualityHd => 'HD Spek (1600×1024)';

  @override
  String get fftQualityFast => 'Fast (960×512)';

  @override
  String get fftWindowTitle => 'FFT window function';

  @override
  String get showCutoffLineTitle => 'Show cutoff line';

  @override
  String get showCutoffLineSubtitle =>
      'Display estimated upper frequency cutoff marker';

  @override
  String get playbackSettingsTitle => 'Playback';

  @override
  String get playbackSettingsSubtitle =>
      'Audio player behavior and quick skip controls.';

  @override
  String get autoPlayTitle => 'Auto-play on open';

  @override
  String get autoPlaySubtitle =>
      'Start playback immediately when opening a track';

  @override
  String get skipIntervalTitle => 'Quick skip interval';

  @override
  String get localTab => 'Local';

  @override
  String get localMusicHeroTitle => 'Your local music in LossLesso';

  @override
  String get localMusicHeroSubtitle =>
      'Optionally select your device\'s music folder to browse albums, artists, and folders just like Navidrome—with instant playback and Spek-HD spectrogram analysis.';

  @override
  String get selectMusicFolderBtn => 'Select music folder';

  @override
  String get changeMusicFolderTooltip => 'Change music folder';

  @override
  String get clearMusicFolderTooltip => 'Unlink folder';

  @override
  String get rescanFolderTooltip => 'Rescan folder';

  @override
  String get localFeature1Title => 'Browse like Navidrome, 100% offline';

  @override
  String get localFeature1Sub =>
      'Automatically groups local FLAC, WAV, MP3, ALAC, and DSD files into albums, artists, and folders.';

  @override
  String get localFeature2Title => 'Play directly without copying';

  @override
  String get localFeature2Sub =>
      'Listen straight from your storage with background playback and the mini player.';

  @override
  String get localFeature3Title => 'One-tap Spek-HD audit';

  @override
  String get localFeature3Sub =>
      'Inspect any local track\'s real 1600×1024 spectrogram and detect fake upsamples instantly.';

  @override
  String get localSearchHint => 'Search local songs, albums, or artists...';

  @override
  String get tabFolders => 'Folders';

  @override
  String scanningLocalCount(int count) {
    return 'Scanning local audio... ($count)';
  }

  @override
  String get noLocalAudioFound =>
      'No supported audio files found in this folder.';

  @override
  String get quickFoldersLabel => 'Quick folders';

  @override
  String get folderPermissionDenied =>
      'Storage/audio permission is required to read local folders.';

  @override
  String get alreadyInLibrary => 'Saved in Library';

  @override
  String get saveToLibraryTooltip => 'Add to Library';

  @override
  String addedToLibrary(String title) {
    return 'Added to Library: $title';
  }

  @override
  String get whyThisRatingTitle => 'Why this rating?';

  @override
  String ratingPointsOf(int earned, int max) {
    return '$earned / $max pts';
  }

  @override
  String get factorFormat => 'Container format';

  @override
  String get factorBitrate => 'Bitrate';

  @override
  String get factorSampleRate => 'Sample rate';

  @override
  String get factorBitDepth => 'Bit depth';

  @override
  String reasonFormatLossless(String format) {
    return '$format is a lossless container that preserves every audio sample.';
  }

  @override
  String reasonFormatLossy(String format) {
    return '$format uses lossy compression that discards high-frequency audio data.';
  }

  @override
  String reasonBitrateLossless(int kbps) {
    return 'High bitrate ($kbps kbps) consistent with uncompressed or lossless audio.';
  }

  @override
  String reasonBitrateHigh(int kbps) {
    return 'Solid bitrate ($kbps kbps) suitable for high-quality lossy audio.';
  }

  @override
  String reasonBitrateMedium(int kbps) {
    return 'Moderate bitrate ($kbps kbps); compression artifacts are more likely.';
  }

  @override
  String reasonBitrateLow(int kbps) {
    return 'Low bitrate ($kbps kbps), causing noticeable frequency cutoff and detail loss.';
  }

  @override
  String get reasonBitrateUnknown =>
      'Bitrate metadata was unavailable or very low.';

  @override
  String reasonSampleRateHiRes(String khz) {
    return 'Hi-Res sample rate ($khz kHz) capable of ultrasonic detail beyond 24 kHz.';
  }

  @override
  String reasonSampleRateStudio(String khz) {
    return 'Studio-grade sample rate ($khz kHz) with clean extension up to 24 kHz.';
  }

  @override
  String reasonSampleRateCd(String khz) {
    return 'Standard CD-quality sample rate ($khz kHz), covering up to 22.05 kHz.';
  }

  @override
  String reasonSampleRateLow(String khz) {
    return 'Below CD sample rate ($khz kHz), limiting upper frequency bandwidth.';
  }

  @override
  String reasonBitDepthDsd(String khz) {
    return 'DSD 1-bit high-rate stream ($khz kHz) with studio dynamic range.';
  }

  @override
  String get reasonBitDepth24 =>
      '24-bit depth provides extended studio dynamic range (~144 dB theoretical).';

  @override
  String get reasonBitDepth16 =>
      '16-bit standard CD depth (~96 dB dynamic range).';

  @override
  String reasonBitDepthLow(int bits) {
    return 'Reduced or unreported bit depth ($bits bit).';
  }

  @override
  String get ratingCaveatNote =>
      'Note: this score evaluates file metadata and container format. Open the HD Spectrogram to visually verify it is not a transcoded or upsampled fake.';

  @override
  String get openHdSpectrogram => 'Open HD Spectrogram';

  @override
  String get cutoffLineChip => 'Cutoff line';
}
