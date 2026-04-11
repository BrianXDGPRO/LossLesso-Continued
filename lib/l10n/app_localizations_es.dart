// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get home => 'Inicio';

  @override
  String get library => 'Biblioteca';

  @override
  String get importString => 'Importar';

  @override
  String get history => 'Historial';

  @override
  String get preferences => 'Preferencias';

  @override
  String get score => 'Score';

  @override
  String get share => 'Compartir';

  @override
  String get audioIntelligenceOffline => 'Audio intelligence offline';

  @override
  String get homeSubtitle =>
      'Biblioteca local, análisis de fidelidad, espectrograma y reproducción en un solo flujo ordenado.';

  @override
  String get scannedAudioFiles => 'Archivos de audio escaneados';

  @override
  String get noSongsImportedYet => 'Todavía no hay canciones importadas.';

  @override
  String get quickAccessLatestFiles =>
      'Acceso rápido a los últimos archivos detectados.';

  @override
  String get importAudioToStart =>
      'Importa audio para empezar a construir tu historial visual.';

  @override
  String get historyOnHome => 'Historial en inicio';

  @override
  String get latestAnalysisHome =>
      'Últimos Análisis sin salir de esta pantalla.';

  @override
  String get noSavedAnalysisYet => 'Sin análisis guardados todavía.';

  @override
  String get seeFullHistory => 'Ver historial completo';

  @override
  String get importedFiles => 'Archivos importados';

  @override
  String get allContentAvailableOffline =>
      'Todo el contenido permanece disponible sin conexion.';

  @override
  String get notSongsYet => 'Aun no hay canciones importadas';

  @override
  String get importAudioToStartAnalysis =>
      'Importa un archivo de audio para comenzar a analizarlo.';

  @override
  String get analysisHistory => 'Historial de análisis';

  @override
  String get savedAnalysis => 'Análisis guardados';

  @override
  String get checkLocalHistory =>
      'Consulta el historial local de resultados ejecutados anteriormente.';

  @override
  String get noSavedAnalysis => 'Sin análisis guardados';

  @override
  String get unknownTrack => 'Pista desconocida';

  @override
  String get importAudioFile => 'Importar archivo de audio';

  @override
  String get guidedSelection => 'Selección guiada';

  @override
  String get fileCopiedToInternal =>
      'El archivo se copia a la biblioteca interna para uso offline.';

  @override
  String get supportedFormats => 'Formatos compatibles';

  @override
  String get supportedFormatsList => 'WAV, FLAC, MP3, AAC, M4A, OGG y DSF.';

  @override
  String get recommendationFormat =>
      'Recomendación: para espectrograma real de frecuencia en esta versión, WAV PCM y DSF con sample rate alto muestran mejor la zona ultrasónica.\n\nNota sobre el formato .dsf: Es 100% compatible pero nativamente más lento de procesar debido a que la app debe decodificar internamente a PCM en cada análisis.';

  @override
  String get selectFile => 'Seleccionar archivo';

  @override
  String get whatHappensNext => 'Qué pasa después';

  @override
  String get step1 =>
      '1. Se copia el archivo al almacenamiento interno de la app.';

  @override
  String get step2 => '2. Se registra en SQLite.';

  @override
  String get step3 =>
      '3. Puedes analizarlo, reproducirlo y compartirlo sin red.';

  @override
  String get audioDetail => 'Detalle del Audio';

  @override
  String get songNotFound => 'Canción no encontrada';

  @override
  String get size => 'Tamaño';

  @override
  String get localPath => 'Ruta local';

  @override
  String get noPngSavedYet =>
      'No hay PNG de espectrograma guardado todavía. Abre la vista de espectrograma para generarlo automáticamente.';

  @override
  String get spectrogramPng => 'PNG de espectrograma';

  @override
  String get couldNotLoadPng => 'No se pudo cargar el PNG guardado.';

  @override
  String get view => 'Consultar';

  @override
  String get download => 'Descargar';

  @override
  String get pngSavedToDevice => 'PNG guardado en dispositivo';

  @override
  String get couldNotExportPng => 'No se pudo exportar el PNG';

  @override
  String get savedPng => 'PNG Guardado';

  @override
  String get latestAnalysis => 'Último Análisis';

  @override
  String get play => 'Reproducir';

  @override
  String get spectrogram => 'Espectrograma';

  @override
  String get mappingPcm => 'Mapeando PCM...';

  @override
  String get analyze => 'Analizar';

  @override
  String get converting => 'Convirtiendo...';

  @override
  String get downloadTooltip => 'Guardar o Compartir';

  @override
  String get spectrogramOf => 'Espectrograma de';

  @override
  String get waitProcessTakesTime => 'Espere, este proceso lleva tiempo...';

  @override
  String get maxScale => 'Escala máxima:';

  @override
  String get estimatedCutoff => 'Corte estimado:';

  @override
  String get colorMeaningTitle => 'Leyenda: ruido vs datos del rate';

  @override
  String get colorMeaningText =>
      'Azul/negro: piso de ruido o energia muy baja. Verde: energia util en la señal. Amarillo/Naranja/Rojo: datos fuertes del rate y armónicos con mayor presencia.';

  @override
  String get couldNotGenerateSpectrogram => 'No se pudo generar espectrograma:';

  @override
  String get noAnalysisData => 'No hay datos de análisis.';

  @override
  String get technicalReviewLocal =>
      'Resumen técnico del análisis realizado localmente.';

  @override
  String get codec => 'Codec';

  @override
  String get heuristic => 'Heurística';

  @override
  String get shareSummary => 'Compartir resumen';

  @override
  String get fileMetadata => 'Metadatos del archivo';

  @override
  String get titleLabel => 'Título';

  @override
  String get artistLabel => 'Artista';

  @override
  String get albumLabel => 'Álbum';

  @override
  String get genreLabel => 'Género';

  @override
  String get yearLabel => 'Año';

  @override
  String get channelsLabel => 'Canales';

  @override
  String get songLabel => 'Canción';

  @override
  String get formatLabel => 'Formato';

  @override
  String get classificationLabel => 'Clasificación';

  @override
  String get analysisResult => 'Resultado de análisis';

  @override
  String get visualTheme => 'Tema Visual';

  @override
  String get themeSubtitle => 'Selector de colores de la interfaz.';

  @override
  String get darkTheme => 'Modo Oscuro (Predeterminado)';

  @override
  String get lightTheme => 'Modo Claro';

  @override
  String get bananaTheme => 'Modo Banana';

  @override
  String get oledTheme => 'Modo OLED';

  @override
  String get credits => 'Créditos';

  @override
  String get creditsSubtitle => 'Referencias y autoría del proyecto.';

  @override
  String get devAndDesign => 'Desarrollo y diseño';

  @override
  String get betaTester => 'Beta tester y mejoras';

  @override
  String get analysisEngine => 'Motor de análisis';

  @override
  String get analysisEngineSubtitle =>
      'MVP heurístico v1, preparado para TFLite.';

  @override
  String get spectrogramSettingsSubtitle =>
      'FFT real para WAV PCM y fallback aproximado para otros formatos.';

  @override
  String get madeWithLove => 'Con amor y cariño para los amantes del audio ❤️';

  @override
  String get couldNotPlay => 'No se pudo reproducir:';

  @override
  String get player => 'Reproductor';

  @override
  String get playbackControl => 'Control de reproduccion';

  @override
  String get localAudioOffline => 'Audio local offline con just_audio.';

  @override
  String get pause => 'Pausar';

  @override
  String get stop => 'Detener';

  @override
  String get dsfPlaybackWarning =>
      'El formato DSF (DSD) probablemente no pueda reproducirse en vivo debido a las limitaciones del motor de audio de Android, aunque sí puede ser analizado perfectamente offline.';
}
