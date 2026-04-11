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
  String get supportedFormatsList => 'WAV, FLAC, MP3, AAC, M4A, OGG, and DSF.';

  @override
  String get recommendationFormat =>
      'Recommendation: for real frequency spectrograms in this version, WAV PCM and DSF with high sample rate show the ultrasonic zone better.\n\nNote on .dsf format: It is 100% supported but natively slower to process because the app must interally decode to PCM on every analysis.';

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
  String get heuristic => 'Heurística';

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
  String get analysisEngineSubtitle => 'Heuristic MVP v1, prepared for TFLite.';

  @override
  String get spectrogramSettingsSubtitle =>
      'Real FFT for WAV PCM and approximate fallback for other formats.';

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
      'The DSF (DSD) format likely cannot be played live due to Android\'s native audio engine constraints, though it can still be perfectly analyzed offline.';
}
