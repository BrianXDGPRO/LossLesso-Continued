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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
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
  /// **'Todo el contenido permanece disponible sin conexión.'**
  String get allContentAvailableOffline;

  /// No description provided for @notSongsYet.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay canciones importadas'**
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
  /// **'WAV, FLAC, ALAC, AIFF, WV, APE, MP3, AAC, M4A, OGG, OPUS, DSF y DFF.'**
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
  /// **'Azul/negro: piso de ruido o energía muy baja. Verde: energía útil en la señal. Amarillo/Naranja/Rojo: datos fuertes del rate y armónicos con mayor presencia.'**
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
  /// **'MVP heurístico v2 con detección de corte espectral FFT.'**
  String get analysisEngineSubtitle;

  /// No description provided for @spectrogramSettingsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Radix-2 FFT real + Re-FFT HD bajo demanda en zoom vectorial.'**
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
  /// **'Control de reproducción'**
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
  /// **'El formato DSF (DSD) no puede reproducirse en vivo debido a las limitaciones del motor de audio de Android, aunque sí puede ser analizado perfectamente offline.'**
  String get dsfPlaybackWarning;

  /// No description provided for @tracks.
  ///
  /// In es, this message translates to:
  /// **'Pistas'**
  String get tracks;

  /// No description provided for @avgScore.
  ///
  /// In es, this message translates to:
  /// **'Score prom.'**
  String get avgScore;

  /// No description provided for @seeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todo'**
  String get seeAll;

  /// No description provided for @deleteTrackTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar pista'**
  String get deleteTrackTitle;

  /// No description provided for @deleteTrackConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Deseas eliminar \"{title}\" de tu biblioteca local y borrar su caché?'**
  String deleteTrackConfirm(String title);

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @tracksImportedCount.
  ///
  /// In es, this message translates to:
  /// **'{count} pistas importadas'**
  String tracksImportedCount(int count);

  /// No description provided for @filesImportedCount.
  ///
  /// In es, this message translates to:
  /// **'{count} archivos importados'**
  String filesImportedCount(int count);

  /// No description provided for @multipleFiles.
  ///
  /// In es, this message translates to:
  /// **'Múltiples'**
  String get multipleFiles;

  /// No description provided for @sort.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get sort;

  /// No description provided for @sortRecent.
  ///
  /// In es, this message translates to:
  /// **'Más recientes'**
  String get sortRecent;

  /// No description provided for @sortTitle.
  ///
  /// In es, this message translates to:
  /// **'Título (A-Z)'**
  String get sortTitle;

  /// No description provided for @sortScore.
  ///
  /// In es, this message translates to:
  /// **'Mayor Score'**
  String get sortScore;

  /// No description provided for @searchLibraryHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por título, artista o formato...'**
  String get searchLibraryHint;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filterAll;

  /// No description provided for @noTracksMatchFilter.
  ///
  /// In es, this message translates to:
  /// **'No hay pistas que coincidan con el filtro.'**
  String get noTracksMatchFilter;

  /// No description provided for @duration.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get duration;

  /// No description provided for @inspectorHd.
  ///
  /// In es, this message translates to:
  /// **'Inspector HD'**
  String get inspectorHd;

  /// No description provided for @dsfConvertFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo convertir el archivo DSF.'**
  String get dsfConvertFailed;

  /// No description provided for @dsfConvertError.
  ///
  /// In es, this message translates to:
  /// **'Error al convertir DSF:'**
  String get dsfConvertError;

  /// No description provided for @paletteClassicSpek.
  ///
  /// In es, this message translates to:
  /// **'Clásico (Spek)'**
  String get paletteClassicSpek;

  /// No description provided for @paletteThermal.
  ///
  /// In es, this message translates to:
  /// **'Térmico'**
  String get paletteThermal;

  /// No description provided for @paletteViolet.
  ///
  /// In es, this message translates to:
  /// **'Violeta'**
  String get paletteViolet;

  /// No description provided for @paletteEmerald.
  ///
  /// In es, this message translates to:
  /// **'Esmeralda'**
  String get paletteEmerald;

  /// No description provided for @recalculateFft.
  ///
  /// In es, this message translates to:
  /// **'Recalcular FFT'**
  String get recalculateFft;

  /// No description provided for @confidenceShort.
  ///
  /// In es, this message translates to:
  /// **'conf.'**
  String get confidenceShort;

  /// No description provided for @showTechEvidence.
  ///
  /// In es, this message translates to:
  /// **'Ver evidencia técnica'**
  String get showTechEvidence;

  /// No description provided for @hideTechEvidence.
  ///
  /// In es, this message translates to:
  /// **'Ocultar evidencia técnica'**
  String get hideTechEvidence;

  /// No description provided for @scaleLog.
  ///
  /// In es, this message translates to:
  /// **'Escala: Log'**
  String get scaleLog;

  /// No description provided for @scaleLinear.
  ///
  /// In es, this message translates to:
  /// **'Escala: Lineal'**
  String get scaleLinear;

  /// No description provided for @scaleLogShort.
  ///
  /// In es, this message translates to:
  /// **'Log'**
  String get scaleLogShort;

  /// No description provided for @scaleLinearShort.
  ///
  /// In es, this message translates to:
  /// **'Lineal'**
  String get scaleLinearShort;

  /// No description provided for @realDbLabel.
  ///
  /// In es, this message translates to:
  /// **'Real (-120 dB)'**
  String get realDbLabel;

  /// No description provided for @contrastDbLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraste (-90 dB)'**
  String get contrastDbLabel;

  /// No description provided for @realDbShort.
  ///
  /// In es, this message translates to:
  /// **'Real (-120dB)'**
  String get realDbShort;

  /// No description provided for @contrastDbShort.
  ///
  /// In es, this message translates to:
  /// **'Contraste (-90dB)'**
  String get contrastDbShort;

  /// No description provided for @expandHd.
  ///
  /// In es, this message translates to:
  /// **'Ampliar HD'**
  String get expandHd;

  /// No description provided for @tapGraphHint.
  ///
  /// In es, this message translates to:
  /// **'Toca la gráfica para abrir el inspector HD (zoom vectorial 16x + Re-FFT sin pérdida de calidad + rotación).'**
  String get tapGraphHint;

  /// No description provided for @cutoffPrefix.
  ///
  /// In es, this message translates to:
  /// **'Corte ~'**
  String get cutoffPrefix;

  /// No description provided for @verdictReal.
  ///
  /// In es, this message translates to:
  /// **'Auténtico / Sin recorte'**
  String get verdictReal;

  /// No description provided for @verdictFake.
  ///
  /// In es, this message translates to:
  /// **'Posible Upsample / Lossy'**
  String get verdictFake;

  /// No description provided for @verdictInconclusive.
  ///
  /// In es, this message translates to:
  /// **'No concluyente'**
  String get verdictInconclusive;

  /// No description provided for @diagNoPcmSummary.
  ///
  /// In es, this message translates to:
  /// **'Análisis automático limitado: no se pudo decodificar PCM exacto.'**
  String get diagNoPcmSummary;

  /// No description provided for @diagNoPcmRealEv.
  ///
  /// In es, this message translates to:
  /// **'Archivo escaneado correctamente, pero sin decodificación PCM nativa.'**
  String get diagNoPcmRealEv;

  /// No description provided for @diagNoPcmFakeEv.
  ///
  /// In es, this message translates to:
  /// **'No se pudo validar la respuesta espectral real de frecuencia.'**
  String get diagNoPcmFakeEv;

  /// No description provided for @diagFakeSummary.
  ///
  /// In es, this message translates to:
  /// **'Corte espectral abrupto cerca de {cutoff}; patrón característico de códec con pérdida o upsample.'**
  String diagFakeSummary(String cutoff);

  /// No description provided for @diagFakeRealEv.
  ///
  /// In es, this message translates to:
  /// **'Contenido armónico sólido en la banda media audible.'**
  String get diagFakeRealEv;

  /// No description provided for @diagFakeEv1.
  ///
  /// In es, this message translates to:
  /// **'Techo espectral temprano alrededor de {cutoff}.'**
  String diagFakeEv1(String cutoff);

  /// No description provided for @diagFakeEv2.
  ///
  /// In es, this message translates to:
  /// **'Caída abrupta de energía por encima de {cutoff} (típico de MP3/AAC re-empaquetado).'**
  String diagFakeEv2(String cutoff);

  /// No description provided for @diagFakeEvHiRes.
  ///
  /// In es, this message translates to:
  /// **'Ausencia de actividad ultrasónica en contenedor Hi-Res.'**
  String get diagFakeEvHiRes;

  /// No description provided for @diagRealHiResSummary.
  ///
  /// In es, this message translates to:
  /// **'Extensión ultrasónica real hasta {cutoff} compatible con master Hi-Res.'**
  String diagRealHiResSummary(String cutoff);

  /// No description provided for @diagRealCdSummary.
  ///
  /// In es, this message translates to:
  /// **'Espectro completo hasta {cutoff} sin corte de compresión con pérdida.'**
  String diagRealCdSummary(String cutoff);

  /// No description provided for @diagRealEv1.
  ///
  /// In es, this message translates to:
  /// **'Extensión espectral continua hasta aproximadamente {cutoff}.'**
  String diagRealEv1(String cutoff);

  /// No description provided for @diagRealEv2.
  ///
  /// In es, this message translates to:
  /// **'Sin corte abrupto típico de MP3 (16 kHz) o AAC (18-19 kHz).'**
  String get diagRealEv2;

  /// No description provided for @diagRealEvHiRes.
  ///
  /// In es, this message translates to:
  /// **'Actividad real sostenida por encima de 22 kHz.'**
  String get diagRealEvHiRes;

  /// No description provided for @diagRealNoCutEv.
  ///
  /// In es, this message translates to:
  /// **'No se detecta recorte artificial temprano.'**
  String get diagRealNoCutEv;

  /// No description provided for @diagIncSummary.
  ///
  /// In es, this message translates to:
  /// **'Extensión medida hasta {cutoff}; puede tratarse de un master cálido o conversión de alta calidad.'**
  String diagIncSummary(String cutoff);

  /// No description provided for @diagIncRealEv.
  ///
  /// In es, this message translates to:
  /// **'Continuidad energética sólida hasta {cutoff}.'**
  String diagIncRealEv(String cutoff);

  /// No description provided for @diagIncFakeEv.
  ///
  /// In es, this message translates to:
  /// **'La banda superior cerca de {maxFreq} muestra atenuación gradual.'**
  String diagIncFakeEv(String maxFreq);

  /// No description provided for @guideTitle.
  ///
  /// In es, this message translates to:
  /// **'Guía rápida: ¿Real o Falso? y escala dB'**
  String get guideTitle;

  /// No description provided for @guideBody.
  ///
  /// In es, this message translates to:
  /// **'• Real (-120 dB): escala nativa de Spek sin maquillaje. Muestra toda la energía real hasta el piso de ruido.\n• -100 dB / Contraste (-90 dB): solo ocultan ruido muy débil de fondo para ver cortes bruscos más fácil (no alteran el audio).\n• Corte recto ~16 kHz: MP3 ~128 kbps (falso si dice FLAC/WAV).\n• Corte recto ~18–20 kHz: MP3 192–320 kbps o AAC.\n• Señal limpia hasta ~22 kHz: CD Lossless real (44.1 kHz).\n• Actividad real > 22–24 kHz: Hi-Res auténtico (88.2 / 96 / 192 kHz).'**
  String get guideBody;

  /// No description provided for @pinchZoomHint.
  ///
  /// In es, this message translates to:
  /// **'Pellizca para hacer zoom (hasta 8x) y desliza'**
  String get pinchZoomHint;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @inspectorTooltip.
  ///
  /// In es, this message translates to:
  /// **'Inspector Hz / dB'**
  String get inspectorTooltip;

  /// No description provided for @rotateScreen.
  ///
  /// In es, this message translates to:
  /// **'Rotar pantalla'**
  String get rotateScreen;

  /// No description provided for @exportHdPng.
  ///
  /// In es, this message translates to:
  /// **'Exportar HD PNG'**
  String get exportHdPng;

  /// No description provided for @refreshCatalog.
  ///
  /// In es, this message translates to:
  /// **'Actualizar catálogo'**
  String get refreshCatalog;

  /// No description provided for @configureServer.
  ///
  /// In es, this message translates to:
  /// **'Configurar servidor'**
  String get configureServer;

  /// No description provided for @importedOffline.
  ///
  /// In es, this message translates to:
  /// **'Importado offline: {title}'**
  String importedOffline(String title);

  /// No description provided for @navidromeHeroTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu servidor Navidrome en LossLesso'**
  String get navidromeHeroTitle;

  /// No description provided for @navidromeHeroSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Conecta tu servidor Navidrome (Subsonic / OpenSubsonic) para reproducir en calidad original (RAW), descargar pistas sin pérdida y analizar su espectrograma real.'**
  String get navidromeHeroSubtitle;

  /// No description provided for @connectNavidromeBtn.
  ///
  /// In es, this message translates to:
  /// **'Conectar servidor Navidrome'**
  String get connectNavidromeBtn;

  /// No description provided for @navidromeFeature1Title.
  ///
  /// In es, this message translates to:
  /// **'Auditoría espectral directa'**
  String get navidromeFeature1Title;

  /// No description provided for @navidromeFeature1Sub.
  ///
  /// In es, this message translates to:
  /// **'Descarga archivos sin transcodificar (download.view) y verifica si tus FLAC/Hi-Res son auténticos.'**
  String get navidromeFeature1Sub;

  /// No description provided for @navidromeFeature2Title.
  ///
  /// In es, this message translates to:
  /// **'Streaming RAW Lossless'**
  String get navidromeFeature2Title;

  /// No description provided for @navidromeFeature2Sub.
  ///
  /// In es, this message translates to:
  /// **'Reproduce álbumes, playlists y búsquedas en streaming directo sin alterar el bitrate original.'**
  String get navidromeFeature2Sub;

  /// No description provided for @navidromeFeature3Title.
  ///
  /// In es, this message translates to:
  /// **'Autenticación Subsonic segura'**
  String get navidromeFeature3Title;

  /// No description provided for @navidromeFeature3Sub.
  ///
  /// In es, this message translates to:
  /// **'Usa token MD5 + salt aleatorio (v1.16.1) compatible con HTTP local o HTTPS.'**
  String get navidromeFeature3Sub;

  /// No description provided for @navidromeSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar canciones, álbumes o artistas...'**
  String get navidromeSearchHint;

  /// No description provided for @tabRecent.
  ///
  /// In es, this message translates to:
  /// **'Recientes'**
  String get tabRecent;

  /// No description provided for @tabAlbums.
  ///
  /// In es, this message translates to:
  /// **'Álbumes'**
  String get tabAlbums;

  /// No description provided for @tabArtists.
  ///
  /// In es, this message translates to:
  /// **'Artistas'**
  String get tabArtists;

  /// No description provided for @tabPlaylists.
  ///
  /// In es, this message translates to:
  /// **'Playlists'**
  String get tabPlaylists;

  /// No description provided for @noAlbumsAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay álbumes disponibles en el servidor.'**
  String get noAlbumsAvailable;

  /// No description provided for @noArtistsAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay artistas disponibles.'**
  String get noArtistsAvailable;

  /// No description provided for @noPlaylistsAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay playlists disponibles.'**
  String get noPlaylistsAvailable;

  /// No description provided for @noSearchResults.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados para tu búsqueda.'**
  String get noSearchResults;

  /// No description provided for @albumsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} álbumes'**
  String albumsCount(int count);

  /// No description provided for @tracksCount.
  ///
  /// In es, this message translates to:
  /// **'{count} pistas'**
  String tracksCount(int count);

  /// No description provided for @songsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} canciones'**
  String songsCount(int count);

  /// No description provided for @albumsHeader.
  ///
  /// In es, this message translates to:
  /// **'Álbumes'**
  String get albumsHeader;

  /// No description provided for @songsHeader.
  ///
  /// In es, this message translates to:
  /// **'Canciones'**
  String get songsHeader;

  /// No description provided for @playRawStreamTooltip.
  ///
  /// In es, this message translates to:
  /// **'Reproducir (Raw Stream)'**
  String get playRawStreamTooltip;

  /// No description provided for @hdSpectrogramTooltip.
  ///
  /// In es, this message translates to:
  /// **'Espectrograma HD'**
  String get hdSpectrogramTooltip;

  /// No description provided for @importOfflineTooltip.
  ///
  /// In es, this message translates to:
  /// **'Importar offline'**
  String get importOfflineTooltip;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @navidromeNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'Servidor Navidrome no configurado.'**
  String get navidromeNotConfigured;

  /// No description provided for @connectNavidromeTitle.
  ///
  /// In es, this message translates to:
  /// **'Conectar Navidrome'**
  String get connectNavidromeTitle;

  /// No description provided for @serverUrlLabel.
  ///
  /// In es, this message translates to:
  /// **'URL del servidor'**
  String get serverUrlLabel;

  /// No description provided for @enterServerUrl.
  ///
  /// In es, this message translates to:
  /// **'Ingresa la URL del servidor'**
  String get enterServerUrl;

  /// No description provided for @usernameLabel.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get usernameLabel;

  /// No description provided for @enterUsername.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu usuario'**
  String get enterUsername;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @enterPassword.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu contraseña'**
  String get enterPassword;

  /// No description provided for @navidromeConnectHint.
  ///
  /// In es, this message translates to:
  /// **'Compatible con Navidrome / Subsonic / OpenSubsonic.\nEn emulador local usa http://10.0.2.2:4533'**
  String get navidromeConnectHint;

  /// No description provided for @authFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo autenticar.'**
  String get authFailed;

  /// No description provided for @disconnect.
  ///
  /// In es, this message translates to:
  /// **'Desconectar'**
  String get disconnect;

  /// No description provided for @testAndConnect.
  ///
  /// In es, this message translates to:
  /// **'Probar y conectar'**
  String get testAndConnect;

  /// No description provided for @repeat.
  ///
  /// In es, this message translates to:
  /// **'Repetir'**
  String get repeat;

  /// No description provided for @downloadAndAnalyzeHd.
  ///
  /// In es, this message translates to:
  /// **'Descargar y analizar espectrograma HD'**
  String get downloadAndAnalyzeHd;

  /// No description provided for @navidromeTrackUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Pista de Navidrome no disponible.'**
  String get navidromeTrackUnavailable;

  /// No description provided for @spectrogramHdTitle.
  ///
  /// In es, this message translates to:
  /// **'Espectrograma HD'**
  String get spectrogramHdTitle;

  /// No description provided for @spectrogramHdSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Preferencias predeterminadas del motor FFT y renderizado.'**
  String get spectrogramHdSubtitle;

  /// No description provided for @colorPalette.
  ///
  /// In es, this message translates to:
  /// **'Paleta de color'**
  String get colorPalette;

  /// No description provided for @logFreqScaleTitle.
  ///
  /// In es, this message translates to:
  /// **'Escala de frecuencia logarítmica'**
  String get logFreqScaleTitle;

  /// No description provided for @logFreqScaleSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Expande el detalle en graves y medios'**
  String get logFreqScaleSubtitle;

  /// No description provided for @spectrogramCacheTitle.
  ///
  /// In es, this message translates to:
  /// **'Caché de espectrogramas'**
  String get spectrogramCacheTitle;

  /// No description provided for @cacheUsedMb.
  ///
  /// In es, this message translates to:
  /// **'{mb} MB ocupados'**
  String cacheUsedMb(String mb);

  /// No description provided for @spectrogramCacheCleared.
  ///
  /// In es, this message translates to:
  /// **'Caché de espectrogramas limpiada'**
  String get spectrogramCacheCleared;

  /// No description provided for @clear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get clear;

  /// No description provided for @navidromeServerTitle.
  ///
  /// In es, this message translates to:
  /// **'Servidor Navidrome'**
  String get navidromeServerTitle;

  /// No description provided for @navidromeServerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Conexión OpenSubsonic / Subsonic para streaming y análisis.'**
  String get navidromeServerSubtitle;

  /// No description provided for @notConnected.
  ///
  /// In es, this message translates to:
  /// **'No conectado'**
  String get notConnected;

  /// No description provided for @userLabel.
  ///
  /// In es, this message translates to:
  /// **'Usuario: {user}'**
  String userLabel(String user);

  /// No description provided for @tapToConfigureNavidrome.
  ///
  /// In es, this message translates to:
  /// **'Toca para configurar URL y credenciales'**
  String get tapToConfigureNavidrome;

  /// No description provided for @playbackSyncLine.
  ///
  /// In es, this message translates to:
  /// **'Línea sync'**
  String get playbackSyncLine;

  /// No description provided for @playbackSyncLineTitle.
  ///
  /// In es, this message translates to:
  /// **'Línea sincronizada de reproducción'**
  String get playbackSyncLineTitle;

  /// No description provided for @playbackSyncLineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Muestra una línea traslúcida en el espectrograma donde suena la pista'**
  String get playbackSyncLineSubtitle;

  /// No description provided for @miniPlayerClose.
  ///
  /// In es, this message translates to:
  /// **'Detener y cerrar reproductor'**
  String get miniPlayerClose;

  /// No description provided for @listenTrack.
  ///
  /// In es, this message translates to:
  /// **'Escuchar'**
  String get listenTrack;

  /// No description provided for @pauseTrack.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get pauseTrack;

  /// No description provided for @openPlayer.
  ///
  /// In es, this message translates to:
  /// **'Abrir reproductor'**
  String get openPlayer;

  /// No description provided for @analyzeHdSpectrogram.
  ///
  /// In es, this message translates to:
  /// **'Analizar espectrograma HD'**
  String get analyzeHdSpectrogram;

  /// No description provided for @downloadingProgress.
  ///
  /// In es, this message translates to:
  /// **'Descargando... {percent}%'**
  String downloadingProgress(int percent);

  /// No description provided for @downloadingUntouched.
  ///
  /// In es, this message translates to:
  /// **'Descargando audio original...'**
  String get downloadingUntouched;

  /// No description provided for @downloadFailed.
  ///
  /// In es, this message translates to:
  /// **'Error al descargar'**
  String get downloadFailed;

  /// No description provided for @appLanguageTitle.
  ///
  /// In es, this message translates to:
  /// **'Idioma de la app'**
  String get appLanguageTitle;

  /// No description provided for @appLanguageSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Seguir idioma del sistema o elegir manualmente'**
  String get appLanguageSubtitle;

  /// No description provided for @langSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get langSystem;

  /// No description provided for @dynamicRangeTitle.
  ///
  /// In es, this message translates to:
  /// **'Rango dinámico predeterminado'**
  String get dynamicRangeTitle;

  /// No description provided for @fftQualityTitle.
  ///
  /// In es, this message translates to:
  /// **'Resolución del espectrograma'**
  String get fftQualityTitle;

  /// No description provided for @fftQualityHd.
  ///
  /// In es, this message translates to:
  /// **'HD Spek (1600×1024)'**
  String get fftQualityHd;

  /// No description provided for @fftQualityFast.
  ///
  /// In es, this message translates to:
  /// **'Rápido (960×512)'**
  String get fftQualityFast;

  /// No description provided for @fftWindowTitle.
  ///
  /// In es, this message translates to:
  /// **'Función de ventana FFT'**
  String get fftWindowTitle;

  /// No description provided for @showCutoffLineTitle.
  ///
  /// In es, this message translates to:
  /// **'Mostrar línea de corte'**
  String get showCutoffLineTitle;

  /// No description provided for @showCutoffLineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Muestra el marcador estimado de corte de frecuencia'**
  String get showCutoffLineSubtitle;

  /// No description provided for @playbackSettingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Reproducción'**
  String get playbackSettingsTitle;

  /// No description provided for @playbackSettingsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Comportamiento del reproductor y saltos rápidos.'**
  String get playbackSettingsSubtitle;

  /// No description provided for @autoPlayTitle.
  ///
  /// In es, this message translates to:
  /// **'Reproducir automáticamente'**
  String get autoPlayTitle;

  /// No description provided for @autoPlaySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia la reproducción al abrir una pista'**
  String get autoPlaySubtitle;

  /// No description provided for @skipIntervalTitle.
  ///
  /// In es, this message translates to:
  /// **'Intervalo de salto rápido'**
  String get skipIntervalTitle;

  /// No description provided for @localTab.
  ///
  /// In es, this message translates to:
  /// **'Local'**
  String get localTab;

  /// No description provided for @localMusicHeroTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu música local en LossLesso'**
  String get localMusicHeroTitle;

  /// No description provided for @localMusicHeroSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Selecciona opcionalmente la carpeta de música de tu dispositivo para explorar álbumes, artistas y carpetas como en Navidrome, con reproducción instantánea y análisis de espectrograma HD.'**
  String get localMusicHeroSubtitle;

  /// No description provided for @selectMusicFolderBtn.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar carpeta de música'**
  String get selectMusicFolderBtn;

  /// No description provided for @changeMusicFolderTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cambiar carpeta de música'**
  String get changeMusicFolderTooltip;

  /// No description provided for @clearMusicFolderTooltip.
  ///
  /// In es, this message translates to:
  /// **'Desvincular carpeta'**
  String get clearMusicFolderTooltip;

  /// No description provided for @rescanFolderTooltip.
  ///
  /// In es, this message translates to:
  /// **'Reescanear carpeta'**
  String get rescanFolderTooltip;

  /// No description provided for @localFeature1Title.
  ///
  /// In es, this message translates to:
  /// **'Explora como Navidrome, 100% offline'**
  String get localFeature1Title;

  /// No description provided for @localFeature1Sub.
  ///
  /// In es, this message translates to:
  /// **'Agrupa automáticamente tus archivos FLAC, WAV, MP3, ALAC y DSD en álbumes, artistas y carpetas.'**
  String get localFeature1Sub;

  /// No description provided for @localFeature2Title.
  ///
  /// In es, this message translates to:
  /// **'Reproduce directo sin duplicar archivos'**
  String get localFeature2Title;

  /// No description provided for @localFeature2Sub.
  ///
  /// In es, this message translates to:
  /// **'Escucha directo desde tu almacenamiento con reproducción en segundo plano y mini reproductor.'**
  String get localFeature2Sub;

  /// No description provided for @localFeature3Title.
  ///
  /// In es, this message translates to:
  /// **'Auditoría Spek-HD en un toque'**
  String get localFeature3Title;

  /// No description provided for @localFeature3Sub.
  ///
  /// In es, this message translates to:
  /// **'Inspecciona el espectrograma real 1600×1024 de cualquier pista local y detecta falsos upsamples al instante.'**
  String get localFeature3Sub;

  /// No description provided for @localSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar canciones, álbumes o artistas locales...'**
  String get localSearchHint;

  /// No description provided for @tabFolders.
  ///
  /// In es, this message translates to:
  /// **'Carpetas'**
  String get tabFolders;

  /// No description provided for @scanningLocalCount.
  ///
  /// In es, this message translates to:
  /// **'Escaneando audio local... ({count})'**
  String scanningLocalCount(int count);

  /// No description provided for @noLocalAudioFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron archivos de audio compatibles en esta carpeta.'**
  String get noLocalAudioFound;

  /// No description provided for @quickFoldersLabel.
  ///
  /// In es, this message translates to:
  /// **'Carpetas rápidas'**
  String get quickFoldersLabel;

  /// No description provided for @folderPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Se requiere permiso de audio/almacenamiento para leer carpetas locales.'**
  String get folderPermissionDenied;

  /// No description provided for @alreadyInLibrary.
  ///
  /// In es, this message translates to:
  /// **'Guardado en Biblioteca'**
  String get alreadyInLibrary;

  /// No description provided for @saveToLibraryTooltip.
  ///
  /// In es, this message translates to:
  /// **'Añadir a Biblioteca'**
  String get saveToLibraryTooltip;

  /// No description provided for @addedToLibrary.
  ///
  /// In es, this message translates to:
  /// **'Añadido a Biblioteca: {title}'**
  String addedToLibrary(String title);

  /// No description provided for @whyThisRatingTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Por qué esta valoración?'**
  String get whyThisRatingTitle;

  /// No description provided for @ratingPointsOf.
  ///
  /// In es, this message translates to:
  /// **'{earned} / {max} pts'**
  String ratingPointsOf(int earned, int max);

  /// No description provided for @factorFormat.
  ///
  /// In es, this message translates to:
  /// **'Formato de contenedor'**
  String get factorFormat;

  /// No description provided for @factorBitrate.
  ///
  /// In es, this message translates to:
  /// **'Bitrate'**
  String get factorBitrate;

  /// No description provided for @factorSampleRate.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia de muestreo'**
  String get factorSampleRate;

  /// No description provided for @factorBitDepth.
  ///
  /// In es, this message translates to:
  /// **'Profundidad de bits'**
  String get factorBitDepth;

  /// No description provided for @reasonFormatLossless.
  ///
  /// In es, this message translates to:
  /// **'{format} es un formato sin pérdida que conserva todas las muestras de audio.'**
  String reasonFormatLossless(String format);

  /// No description provided for @reasonFormatLossy.
  ///
  /// In es, this message translates to:
  /// **'{format} usa compresión con pérdida que descarta información de alta frecuencia.'**
  String reasonFormatLossy(String format);

  /// No description provided for @reasonBitrateLossless.
  ///
  /// In es, this message translates to:
  /// **'Bitrate alto ({kbps} kbps) acorde a audio sin compresión o sin pérdida.'**
  String reasonBitrateLossless(int kbps);

  /// No description provided for @reasonBitrateHigh.
  ///
  /// In es, this message translates to:
  /// **'Bitrate sólido ({kbps} kbps) adecuado para audio con pérdida de alta calidad.'**
  String reasonBitrateHigh(int kbps);

  /// No description provided for @reasonBitrateMedium.
  ///
  /// In es, this message translates to:
  /// **'Bitrate moderado ({kbps} kbps); mayor probabilidad de pérdida por compresión.'**
  String reasonBitrateMedium(int kbps);

  /// No description provided for @reasonBitrateLow.
  ///
  /// In es, this message translates to:
  /// **'Bitrate bajo ({kbps} kbps), provocando recorte de frecuencias y pérdida de detalle.'**
  String reasonBitrateLow(int kbps);

  /// No description provided for @reasonBitrateUnknown.
  ///
  /// In es, this message translates to:
  /// **'No se encontró metadata de bitrate o es muy bajo.'**
  String get reasonBitrateUnknown;

  /// No description provided for @reasonSampleRateHiRes.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia Hi-Res ({khz} kHz) capaz de almacenar detalle ultrasónico sobre 24 kHz.'**
  String reasonSampleRateHiRes(String khz);

  /// No description provided for @reasonSampleRateStudio.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia de estudio ({khz} kHz) con extensión limpia hasta 24 kHz.'**
  String reasonSampleRateStudio(String khz);

  /// No description provided for @reasonSampleRateCd.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia estándar calidad CD ({khz} kHz), cubriendo hasta 22.05 kHz.'**
  String reasonSampleRateCd(String khz);

  /// No description provided for @reasonSampleRateLow.
  ///
  /// In es, this message translates to:
  /// **'Inferior a calidad CD ({khz} kHz), limitando el ancho de banda agudo.'**
  String reasonSampleRateLow(String khz);

  /// No description provided for @reasonBitDepthDsd.
  ///
  /// In es, this message translates to:
  /// **'Flujo DSD 1-bit de alta tasa ({khz} kHz) con rango dinámico de estudio.'**
  String reasonBitDepthDsd(String khz);

  /// No description provided for @reasonBitDepth24.
  ///
  /// In es, this message translates to:
  /// **'Profundidad de 24 bits con amplio rango dinámico de estudio (~144 dB teóricos).'**
  String get reasonBitDepth24;

  /// No description provided for @reasonBitDepth16.
  ///
  /// In es, this message translates to:
  /// **'Profundidad estándar CD de 16 bits (~96 dB de rango dinámico).'**
  String get reasonBitDepth16;

  /// No description provided for @reasonBitDepthLow.
  ///
  /// In es, this message translates to:
  /// **'Profundidad de bits reducida o no reportada ({bits} bit).'**
  String reasonBitDepthLow(int bits);

  /// No description provided for @ratingCaveatNote.
  ///
  /// In es, this message translates to:
  /// **'Nota: esta puntuación evalúa los metadatos y el formato del archivo. Abre el Espectrograma HD para verificar visualmente que no sea un archivo reconvertido o falso.'**
  String get ratingCaveatNote;

  /// No description provided for @openHdSpectrogram.
  ///
  /// In es, this message translates to:
  /// **'Abrir Espectrograma HD'**
  String get openHdSpectrogram;

  /// No description provided for @cutoffLineChip.
  ///
  /// In es, this message translates to:
  /// **'Línea de corte'**
  String get cutoffLineChip;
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
