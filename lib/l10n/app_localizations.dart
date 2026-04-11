import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @home.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get home;

  /// No description provided for @library.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca'**
  String get library;

  /// No description provided for @importString.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get importString;

  /// No description provided for @history.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get history;

  /// No description provided for @preferences.
  ///
  /// In es, this message translates to:
  /// **'Preferencias'**
  String get preferences;

  /// No description provided for @score.
  ///
  /// In es, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @share.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get share;

  /// No description provided for @audioIntelligenceOffline.
  ///
  /// In es, this message translates to:
  /// **'Audio intelligence offline'**
  String get audioIntelligenceOffline;

  /// No description provided for @homeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca local, análisis de fidelidad, espectrograma y reproducción en un solo flujo ordenado.'**
  String get homeSubtitle;

  /// No description provided for @scannedAudioFiles.
  ///
  /// In es, this message translates to:
  /// **'Archivos de audio escaneados'**
  String get scannedAudioFiles;

  /// No description provided for @noSongsImportedYet.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay canciones importadas.'**
  String get noSongsImportedYet;

  /// No description provided for @quickAccessLatestFiles.
  ///
  /// In es, this message translates to:
  /// **'Acceso rápido a los últimos archivos detectados.'**
  String get quickAccessLatestFiles;

  /// No description provided for @importAudioToStart.
  ///
  /// In es, this message translates to:
  /// **'Importa audio para empezar a construir tu historial visual.'**
  String get importAudioToStart;

  /// No description provided for @historyOnHome.
  ///
  /// In es, this message translates to:
  /// **'Historial en inicio'**
  String get historyOnHome;

  /// No description provided for @latestAnalysisHome.
  ///
  /// In es, this message translates to:
  /// **'Últimos Análisis sin salir de esta pantalla.'**
  String get latestAnalysisHome;

  /// No description provided for @noSavedAnalysisYet.
  ///
  /// In es, this message translates to:
  /// **'Sin análisis guardados todavía.'**
  String get noSavedAnalysisYet;

  /// No description provided for @seeFullHistory.
  ///
  /// In es, this message translates to:
  /// **'Ver historial completo'**
  String get seeFullHistory;

  /// No description provided for @importedFiles.
  ///
  /// In es, this message translates to:
  /// **'Archivos importados'**
  String get importedFiles;

  /// No description provided for @allContentAvailableOffline.
  ///
  /// In es, this message translates to:
  /// **'Todo el contenido permanece disponible sin conexion.'**
  String get allContentAvailableOffline;

  /// No description provided for @notSongsYet.
  ///
  /// In es, this message translates to:
  /// **'Aun no hay canciones importadas'**
  String get notSongsYet;

  /// No description provided for @importAudioToStartAnalysis.
  ///
  /// In es, this message translates to:
  /// **'Importa un archivo de audio para comenzar a analizarlo.'**
  String get importAudioToStartAnalysis;

  /// No description provided for @analysisHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial de análisis'**
  String get analysisHistory;

  /// No description provided for @savedAnalysis.
  ///
  /// In es, this message translates to:
  /// **'Análisis guardados'**
  String get savedAnalysis;

  /// No description provided for @checkLocalHistory.
  ///
  /// In es, this message translates to:
  /// **'Consulta el historial local de resultados ejecutados anteriormente.'**
  String get checkLocalHistory;

  /// No description provided for @noSavedAnalysis.
  ///
  /// In es, this message translates to:
  /// **'Sin análisis guardados'**
  String get noSavedAnalysis;

  /// No description provided for @unknownTrack.
  ///
  /// In es, this message translates to:
  /// **'Pista desconocida'**
  String get unknownTrack;

  /// No description provided for @importAudioFile.
  ///
  /// In es, this message translates to:
  /// **'Importar archivo de audio'**
  String get importAudioFile;

  /// No description provided for @guidedSelection.
  ///
  /// In es, this message translates to:
  /// **'Selección guiada'**
  String get guidedSelection;

  /// No description provided for @fileCopiedToInternal.
  ///
  /// In es, this message translates to:
  /// **'El archivo se copia a la biblioteca interna para uso offline.'**
  String get fileCopiedToInternal;

  /// No description provided for @supportedFormats.
  ///
  /// In es, this message translates to:
  /// **'Formatos compatibles'**
  String get supportedFormats;

  /// No description provided for @supportedFormatsList.
  ///
  /// In es, this message translates to:
  /// **'WAV, FLAC, MP3, AAC, M4A, OGG y DSF.'**
  String get supportedFormatsList;

  /// No description provided for @recommendationFormat.
  ///
  /// In es, this message translates to:
  /// **'Recomendación: para espectrograma real de frecuencia en esta versión, WAV PCM y DSF con sample rate alto muestran mejor la zona ultrasónica.\n\nNota sobre el formato .dsf: Es 100% compatible pero nativamente más lento de procesar debido a que la app debe decodificar internamente a PCM en cada análisis.'**
  String get recommendationFormat;

  /// No description provided for @selectFile.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar archivo'**
  String get selectFile;

  /// No description provided for @whatHappensNext.
  ///
  /// In es, this message translates to:
  /// **'Qué pasa después'**
  String get whatHappensNext;

  /// No description provided for @step1.
  ///
  /// In es, this message translates to:
  /// **'1. Se copia el archivo al almacenamiento interno de la app.'**
  String get step1;

  /// No description provided for @step2.
  ///
  /// In es, this message translates to:
  /// **'2. Se registra en SQLite.'**
  String get step2;

  /// No description provided for @step3.
  ///
  /// In es, this message translates to:
  /// **'3. Puedes analizarlo, reproducirlo y compartirlo sin red.'**
  String get step3;

  /// No description provided for @audioDetail.
  ///
  /// In es, this message translates to:
  /// **'Detalle del Audio'**
  String get audioDetail;

  /// No description provided for @songNotFound.
  ///
  /// In es, this message translates to:
  /// **'Canción no encontrada'**
  String get songNotFound;

  /// No description provided for @size.
  ///
  /// In es, this message translates to:
  /// **'Tamaño'**
  String get size;

  /// No description provided for @localPath.
  ///
  /// In es, this message translates to:
  /// **'Ruta local'**
  String get localPath;

  /// No description provided for @noPngSavedYet.
  ///
  /// In es, this message translates to:
  /// **'No hay PNG de espectrograma guardado todavía. Abre la vista de espectrograma para generarlo automáticamente.'**
  String get noPngSavedYet;

  /// No description provided for @spectrogramPng.
  ///
  /// In es, this message translates to:
  /// **'PNG de espectrograma'**
  String get spectrogramPng;

  /// No description provided for @couldNotLoadPng.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el PNG guardado.'**
  String get couldNotLoadPng;

  /// No description provided for @view.
  ///
  /// In es, this message translates to:
  /// **'Consultar'**
  String get view;

  /// No description provided for @download.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get download;

  /// No description provided for @pngSavedToDevice.
  ///
  /// In es, this message translates to:
  /// **'PNG guardado en dispositivo'**
  String get pngSavedToDevice;

  /// No description provided for @couldNotExportPng.
  ///
  /// In es, this message translates to:
  /// **'No se pudo exportar el PNG'**
  String get couldNotExportPng;

  /// No description provided for @savedPng.
  ///
  /// In es, this message translates to:
  /// **'PNG Guardado'**
  String get savedPng;

  /// No description provided for @latestAnalysis.
  ///
  /// In es, this message translates to:
  /// **'Último Análisis'**
  String get latestAnalysis;

  /// No description provided for @play.
  ///
  /// In es, this message translates to:
  /// **'Reproducir'**
  String get play;

  /// No description provided for @spectrogram.
  ///
  /// In es, this message translates to:
  /// **'Espectrograma'**
  String get spectrogram;

  /// No description provided for @mappingPcm.
  ///
  /// In es, this message translates to:
  /// **'Mapeando PCM...'**
  String get mappingPcm;

  /// No description provided for @analyze.
  ///
  /// In es, this message translates to:
  /// **'Analizar'**
  String get analyze;

  /// No description provided for @converting.
  ///
  /// In es, this message translates to:
  /// **'Convirtiendo...'**
  String get converting;

  /// No description provided for @downloadTooltip.
  ///
  /// In es, this message translates to:
  /// **'Guardar o Compartir'**
  String get downloadTooltip;

  /// No description provided for @spectrogramOf.
  ///
  /// In es, this message translates to:
  /// **'Espectrograma de'**
  String get spectrogramOf;

  /// No description provided for @waitProcessTakesTime.
  ///
  /// In es, this message translates to:
  /// **'Espere, este proceso lleva tiempo...'**
  String get waitProcessTakesTime;

  /// No description provided for @maxScale.
  ///
  /// In es, this message translates to:
  /// **'Escala máxima:'**
  String get maxScale;

  /// No description provided for @estimatedCutoff.
  ///
  /// In es, this message translates to:
  /// **'Corte estimado:'**
  String get estimatedCutoff;

  /// No description provided for @colorMeaningTitle.
  ///
  /// In es, this message translates to:
  /// **'Leyenda: ruido vs datos del rate'**
  String get colorMeaningTitle;

  /// No description provided for @colorMeaningText.
  ///
  /// In es, this message translates to:
  /// **'Azul/negro: piso de ruido o energia muy baja. Verde: energia util en la señal. Amarillo/Naranja/Rojo: datos fuertes del rate y armónicos con mayor presencia.'**
  String get colorMeaningText;

  /// No description provided for @couldNotGenerateSpectrogram.
  ///
  /// In es, this message translates to:
  /// **'No se pudo generar espectrograma:'**
  String get couldNotGenerateSpectrogram;

  /// No description provided for @noAnalysisData.
  ///
  /// In es, this message translates to:
  /// **'No hay datos de análisis.'**
  String get noAnalysisData;

  /// No description provided for @technicalReviewLocal.
  ///
  /// In es, this message translates to:
  /// **'Resumen técnico del análisis realizado localmente.'**
  String get technicalReviewLocal;

  /// No description provided for @codec.
  ///
  /// In es, this message translates to:
  /// **'Codec'**
  String get codec;

  /// No description provided for @heuristic.
  ///
  /// In es, this message translates to:
  /// **'Heurística'**
  String get heuristic;

  /// No description provided for @shareSummary.
  ///
  /// In es, this message translates to:
  /// **'Compartir resumen'**
  String get shareSummary;

  /// No description provided for @fileMetadata.
  ///
  /// In es, this message translates to:
  /// **'Metadatos del archivo'**
  String get fileMetadata;

  /// No description provided for @titleLabel.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get titleLabel;

  /// No description provided for @artistLabel.
  ///
  /// In es, this message translates to:
  /// **'Artista'**
  String get artistLabel;

  /// No description provided for @albumLabel.
  ///
  /// In es, this message translates to:
  /// **'Álbum'**
  String get albumLabel;

  /// No description provided for @genreLabel.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get genreLabel;

  /// No description provided for @yearLabel.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get yearLabel;

  /// No description provided for @channelsLabel.
  ///
  /// In es, this message translates to:
  /// **'Canales'**
  String get channelsLabel;

  /// No description provided for @songLabel.
  ///
  /// In es, this message translates to:
  /// **'Canción'**
  String get songLabel;

  /// No description provided for @formatLabel.
  ///
  /// In es, this message translates to:
  /// **'Formato'**
  String get formatLabel;

  /// No description provided for @classificationLabel.
  ///
  /// In es, this message translates to:
  /// **'Clasificación'**
  String get classificationLabel;

  /// No description provided for @analysisResult.
  ///
  /// In es, this message translates to:
  /// **'Resultado de análisis'**
  String get analysisResult;

  /// No description provided for @visualTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema Visual'**
  String get visualTheme;

  /// No description provided for @themeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Selector de colores de la interfaz.'**
  String get themeSubtitle;

  /// No description provided for @darkTheme.
  ///
  /// In es, this message translates to:
  /// **'Modo Oscuro (Predeterminado)'**
  String get darkTheme;

  /// No description provided for @lightTheme.
  ///
  /// In es, this message translates to:
  /// **'Modo Claro'**
  String get lightTheme;

  /// No description provided for @bananaTheme.
  ///
  /// In es, this message translates to:
  /// **'Modo Banana'**
  String get bananaTheme;

  /// No description provided for @oledTheme.
  ///
  /// In es, this message translates to:
  /// **'Modo OLED'**
  String get oledTheme;

  /// No description provided for @credits.
  ///
  /// In es, this message translates to:
  /// **'Créditos'**
  String get credits;

  /// No description provided for @creditsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Referencias y autoría del proyecto.'**
  String get creditsSubtitle;

  /// No description provided for @devAndDesign.
  ///
  /// In es, this message translates to:
  /// **'Desarrollo y diseño'**
  String get devAndDesign;

  /// No description provided for @betaTester.
  ///
  /// In es, this message translates to:
  /// **'Beta tester y mejoras'**
  String get betaTester;

  /// No description provided for @analysisEngine.
  ///
  /// In es, this message translates to:
  /// **'Motor de análisis'**
  String get analysisEngine;

  /// No description provided for @analysisEngineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'MVP heurístico v1, preparado para TFLite.'**
  String get analysisEngineSubtitle;

  /// No description provided for @spectrogramSettingsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'FFT real para WAV PCM y fallback aproximado para otros formatos.'**
  String get spectrogramSettingsSubtitle;

  /// No description provided for @madeWithLove.
  ///
  /// In es, this message translates to:
  /// **'Con amor y cariño para los amantes del audio ❤️'**
  String get madeWithLove;

  /// No description provided for @couldNotPlay.
  ///
  /// In es, this message translates to:
  /// **'No se pudo reproducir:'**
  String get couldNotPlay;

  /// No description provided for @player.
  ///
  /// In es, this message translates to:
  /// **'Reproductor'**
  String get player;

  /// No description provided for @playbackControl.
  ///
  /// In es, this message translates to:
  /// **'Control de reproduccion'**
  String get playbackControl;

  /// No description provided for @localAudioOffline.
  ///
  /// In es, this message translates to:
  /// **'Audio local offline con just_audio.'**
  String get localAudioOffline;

  /// No description provided for @pause.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get pause;

  /// No description provided for @stop.
  ///
  /// In es, this message translates to:
  /// **'Detener'**
  String get stop;

  /// No description provided for @dsfPlaybackWarning.
  ///
  /// In es, this message translates to:
  /// **'El formato DSF (DSD) probablemente no pueda reproducirse en vivo debido a las limitaciones del motor de audio de Android, aunque sí puede ser analizado perfectamente offline.'**
  String get dsfPlaybackWarning;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
