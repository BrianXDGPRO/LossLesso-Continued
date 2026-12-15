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
      'Todo el contenido permanece disponible sin conexión.';

  @override
  String get notSongsYet => 'Aún no hay canciones importadas';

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
  String get supportedFormatsList =>
      'WAV, FLAC, ALAC, AIFF, WV, APE, MP3, AAC, M4A, OGG, OPUS, DSF y DFF.';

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
      'Azul/negro: piso de ruido o energía muy baja. Verde: energía útil en la señal. Amarillo/Naranja/Rojo: datos fuertes del rate y armónicos con mayor presencia.';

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
      'MVP heurístico v2 con detección de corte espectral FFT.';

  @override
  String get spectrogramSettingsSubtitle =>
      'Radix-2 FFT real + Re-FFT HD bajo demanda en zoom vectorial.';

  @override
  String get madeWithLove => 'Con amor y cariño para los amantes del audio ❤️';

  @override
  String get couldNotPlay => 'No se pudo reproducir:';

  @override
  String get player => 'Reproductor';

  @override
  String get playbackControl => 'Control de reproducción';

  @override
  String get localAudioOffline => 'Audio local offline con just_audio.';

  @override
  String get pause => 'Pausar';

  @override
  String get stop => 'Detener';

  @override
  String get dsfPlaybackWarning =>
      'El formato DSF (DSD) no puede reproducirse en vivo debido a las limitaciones del motor de audio de Android, aunque sí puede ser analizado perfectamente offline.';

  @override
  String get tracks => 'Pistas';

  @override
  String get avgScore => 'Score prom.';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get deleteTrackTitle => 'Eliminar pista';

  @override
  String deleteTrackConfirm(String title) {
    return '¿Deseas eliminar \"$title\" de tu biblioteca local y borrar su caché?';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String tracksImportedCount(int count) {
    return '$count pistas importadas';
  }

  @override
  String filesImportedCount(int count) {
    return '$count archivos importados';
  }

  @override
  String get multipleFiles => 'Múltiples';

  @override
  String get sort => 'Ordenar';

  @override
  String get sortRecent => 'Más recientes';

  @override
  String get sortTitle => 'Título (A-Z)';

  @override
  String get sortScore => 'Mayor Score';

  @override
  String get searchLibraryHint => 'Buscar por título, artista o formato...';

  @override
  String get filterAll => 'Todos';

  @override
  String get noTracksMatchFilter =>
      'No hay pistas que coincidan con el filtro.';

  @override
  String get duration => 'Duración';

  @override
  String get inspectorHd => 'Inspector HD';

  @override
  String get dsfConvertFailed => 'No se pudo convertir el archivo DSF.';

  @override
  String get dsfConvertError => 'Error al convertir DSF:';

  @override
  String get paletteClassicSpek => 'Clásico (Spek)';

  @override
  String get paletteThermal => 'Térmico';

  @override
  String get paletteViolet => 'Violeta';

  @override
  String get paletteEmerald => 'Esmeralda';

  @override
  String get recalculateFft => 'Recalcular FFT';

  @override
  String get confidenceShort => 'conf.';

  @override
  String get showTechEvidence => 'Ver evidencia técnica';

  @override
  String get hideTechEvidence => 'Ocultar evidencia técnica';

  @override
  String get scaleLog => 'Escala: Log';

  @override
  String get scaleLinear => 'Escala: Lineal';

  @override
  String get scaleLogShort => 'Log';

  @override
  String get scaleLinearShort => 'Lineal';

  @override
  String get realDbLabel => 'Real (-120 dB)';

  @override
  String get contrastDbLabel => 'Contraste (-90 dB)';

  @override
  String get realDbShort => 'Real (-120dB)';

  @override
  String get contrastDbShort => 'Contraste (-90dB)';

  @override
  String get expandHd => 'Ampliar HD';

  @override
  String get tapGraphHint =>
      'Toca la gráfica para abrir el inspector HD (zoom vectorial 16x + Re-FFT sin pérdida de calidad + rotación).';

  @override
  String get cutoffPrefix => 'Corte ~';

  @override
  String get verdictReal => 'Auténtico / Sin recorte';

  @override
  String get verdictFake => 'Posible Upsample / Lossy';

  @override
  String get verdictInconclusive => 'No concluyente';

  @override
  String get diagNoPcmSummary =>
      'Análisis automático limitado: no se pudo decodificar PCM exacto.';

  @override
  String get diagNoPcmRealEv =>
      'Archivo escaneado correctamente, pero sin decodificación PCM nativa.';

  @override
  String get diagNoPcmFakeEv =>
      'No se pudo validar la respuesta espectral real de frecuencia.';

  @override
  String diagFakeSummary(String cutoff) {
    return 'Corte espectral abrupto cerca de $cutoff; patrón característico de códec con pérdida o upsample.';
  }

  @override
  String get diagFakeRealEv =>
      'Contenido armónico sólido en la banda media audible.';

  @override
  String diagFakeEv1(String cutoff) {
    return 'Techo espectral temprano alrededor de $cutoff.';
  }

  @override
  String diagFakeEv2(String cutoff) {
    return 'Caída abrupta de energía por encima de $cutoff (típico de MP3/AAC re-empaquetado).';
  }

  @override
  String get diagFakeEvHiRes =>
      'Ausencia de actividad ultrasónica en contenedor Hi-Res.';

  @override
  String diagRealHiResSummary(String cutoff) {
    return 'Extensión ultrasónica real hasta $cutoff compatible con master Hi-Res.';
  }

  @override
  String diagRealCdSummary(String cutoff) {
    return 'Espectro completo hasta $cutoff sin corte de compresión con pérdida.';
  }

  @override
  String diagRealEv1(String cutoff) {
    return 'Extensión espectral continua hasta aproximadamente $cutoff.';
  }

  @override
  String get diagRealEv2 =>
      'Sin corte abrupto típico de MP3 (16 kHz) o AAC (18-19 kHz).';

  @override
  String get diagRealEvHiRes =>
      'Actividad real sostenida por encima de 22 kHz.';

  @override
  String get diagRealNoCutEv => 'No se detecta recorte artificial temprano.';

  @override
  String diagIncSummary(String cutoff) {
    return 'Extensión medida hasta $cutoff; puede tratarse de un master cálido o conversión de alta calidad.';
  }

  @override
  String diagIncRealEv(String cutoff) {
    return 'Continuidad energética sólida hasta $cutoff.';
  }

  @override
  String diagIncFakeEv(String maxFreq) {
    return 'La banda superior cerca de $maxFreq muestra atenuación gradual.';
  }

  @override
  String get guideTitle => 'Guía rápida: ¿Real o Falso? y escala dB';

  @override
  String get guideBody =>
      '• Real (-120 dB): escala nativa de Spek sin maquillaje. Muestra toda la energía real hasta el piso de ruido.\n• -100 dB / Contraste (-90 dB): solo ocultan ruido muy débil de fondo para ver cortes bruscos más fácil (no alteran el audio).\n• Corte recto ~16 kHz: MP3 ~128 kbps (falso si dice FLAC/WAV).\n• Corte recto ~18–20 kHz: MP3 192–320 kbps o AAC.\n• Señal limpia hasta ~22 kHz: CD Lossless real (44.1 kHz).\n• Actividad real > 22–24 kHz: Hi-Res auténtico (88.2 / 96 / 192 kHz).';

  @override
  String get pinchZoomHint => 'Pellizca para hacer zoom (hasta 8x) y desliza';

  @override
  String get close => 'Cerrar';

  @override
  String get inspectorTooltip => 'Inspector Hz / dB';

  @override
  String get rotateScreen => 'Rotar pantalla';

  @override
  String get exportHdPng => 'Exportar HD PNG';

  @override
  String get refreshCatalog => 'Actualizar catálogo';

  @override
  String get configureServer => 'Configurar servidor';

  @override
  String importedOffline(String title) {
    return 'Importado offline: $title';
  }

  @override
  String get navidromeHeroTitle => 'Tu servidor Navidrome en LossLesso';

  @override
  String get navidromeHeroSubtitle =>
      'Conecta tu servidor Navidrome (Subsonic / OpenSubsonic) para reproducir en calidad original (RAW), descargar pistas sin pérdida y analizar su espectrograma real.';

  @override
  String get connectNavidromeBtn => 'Conectar servidor Navidrome';

  @override
  String get navidromeFeature1Title => 'Auditoría espectral directa';

  @override
  String get navidromeFeature1Sub =>
      'Descarga archivos sin transcodificar (download.view) y verifica si tus FLAC/Hi-Res son auténticos.';

  @override
  String get navidromeFeature2Title => 'Streaming RAW Lossless';

  @override
  String get navidromeFeature2Sub =>
      'Reproduce álbumes, playlists y búsquedas en streaming directo sin alterar el bitrate original.';

  @override
  String get navidromeFeature3Title => 'Autenticación Subsonic segura';

  @override
  String get navidromeFeature3Sub =>
      'Usa token MD5 + salt aleatorio (v1.16.1) compatible con HTTP local o HTTPS.';

  @override
  String get navidromeSearchHint => 'Buscar canciones, álbumes o artistas...';

  @override
  String get tabRecent => 'Recientes';

  @override
  String get tabAlbums => 'Álbumes';

  @override
  String get tabArtists => 'Artistas';

  @override
  String get tabPlaylists => 'Playlists';

  @override
  String get noAlbumsAvailable => 'No hay álbumes disponibles en el servidor.';

  @override
  String get noArtistsAvailable => 'No hay artistas disponibles.';

  @override
  String get noPlaylistsAvailable => 'No hay playlists disponibles.';

  @override
  String get noSearchResults => 'Sin resultados para tu búsqueda.';

  @override
  String albumsCount(int count) {
    return '$count álbumes';
  }

  @override
  String tracksCount(int count) {
    return '$count pistas';
  }

  @override
  String songsCount(int count) {
    return '$count canciones';
  }

  @override
  String get albumsHeader => 'Álbumes';

  @override
  String get songsHeader => 'Canciones';

  @override
  String get playRawStreamTooltip => 'Reproducir (Raw Stream)';

  @override
  String get hdSpectrogramTooltip => 'Espectrograma HD';

  @override
  String get importOfflineTooltip => 'Importar offline';

  @override
  String get retry => 'Reintentar';

  @override
  String get navidromeNotConfigured => 'Servidor Navidrome no configurado.';

  @override
  String get connectNavidromeTitle => 'Conectar Navidrome';

  @override
  String get serverUrlLabel => 'URL del servidor';

  @override
  String get enterServerUrl => 'Ingresa la URL del servidor';

  @override
  String get usernameLabel => 'Usuario';

  @override
  String get enterUsername => 'Ingresa tu usuario';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get enterPassword => 'Ingresa tu contraseña';

  @override
  String get navidromeConnectHint =>
      'Compatible con Navidrome / Subsonic / OpenSubsonic.\nEn emulador local usa http://10.0.2.2:4533';

  @override
  String get authFailed => 'No se pudo autenticar.';

  @override
  String get disconnect => 'Desconectar';

  @override
  String get testAndConnect => 'Probar y conectar';

  @override
  String get repeat => 'Repetir';

  @override
  String get downloadAndAnalyzeHd => 'Descargar y analizar espectrograma HD';

  @override
  String get navidromeTrackUnavailable => 'Pista de Navidrome no disponible.';

  @override
  String get spectrogramHdTitle => 'Espectrograma HD';

  @override
  String get spectrogramHdSubtitle =>
      'Preferencias predeterminadas del motor FFT y renderizado.';

  @override
  String get colorPalette => 'Paleta de color';

  @override
  String get logFreqScaleTitle => 'Escala de frecuencia logarítmica';

  @override
  String get logFreqScaleSubtitle => 'Expande el detalle en graves y medios';

  @override
  String get spectrogramCacheTitle => 'Caché de espectrogramas';

  @override
  String cacheUsedMb(String mb) {
    return '$mb MB ocupados';
  }

  @override
  String get spectrogramCacheCleared => 'Caché de espectrogramas limpiada';

  @override
  String get clear => 'Limpiar';

  @override
  String get navidromeServerTitle => 'Servidor Navidrome';

  @override
  String get navidromeServerSubtitle =>
      'Conexión OpenSubsonic / Subsonic para streaming y análisis.';

  @override
  String get notConnected => 'No conectado';

  @override
  String userLabel(String user) {
    return 'Usuario: $user';
  }

  @override
  String get tapToConfigureNavidrome =>
      'Toca para configurar URL y credenciales';

  @override
  String get playbackSyncLine => 'Línea sync';

  @override
  String get playbackSyncLineTitle => 'Línea sincronizada de reproducción';

  @override
  String get playbackSyncLineSubtitle =>
      'Muestra una línea traslúcida en el espectrograma donde suena la pista';

  @override
  String get miniPlayerClose => 'Detener y cerrar reproductor';

  @override
  String get listenTrack => 'Escuchar';

  @override
  String get pauseTrack => 'Pausar';

  @override
  String get openPlayer => 'Abrir reproductor';

  @override
  String get analyzeHdSpectrogram => 'Analizar espectrograma HD';

  @override
  String downloadingProgress(int percent) {
    return 'Descargando... $percent%';
  }

  @override
  String get downloadingUntouched => 'Descargando audio original...';

  @override
  String get downloadFailed => 'Error al descargar';

  @override
  String get appLanguageTitle => 'Idioma de la app';

  @override
  String get appLanguageSubtitle =>
      'Seguir idioma del sistema o elegir manualmente';

  @override
  String get langSystem => 'Sistema';

  @override
  String get dynamicRangeTitle => 'Rango dinámico predeterminado';

  @override
  String get fftQualityTitle => 'Resolución del espectrograma';

  @override
  String get fftQualityHd => 'HD Spek (1600×1024)';

  @override
  String get fftQualityFast => 'Rápido (960×512)';

  @override
  String get fftWindowTitle => 'Función de ventana FFT';

  @override
  String get showCutoffLineTitle => 'Mostrar línea de corte';

  @override
  String get showCutoffLineSubtitle =>
      'Muestra el marcador estimado de corte de frecuencia';

  @override
  String get playbackSettingsTitle => 'Reproducción';

  @override
  String get playbackSettingsSubtitle =>
      'Comportamiento del reproductor y saltos rápidos.';

  @override
  String get autoPlayTitle => 'Reproducir automáticamente';

  @override
  String get autoPlaySubtitle => 'Inicia la reproducción al abrir una pista';

  @override
  String get skipIntervalTitle => 'Intervalo de salto rápido';

  @override
  String get localTab => 'Local';

  @override
  String get localMusicHeroTitle => 'Tu música local en LossLesso';

  @override
  String get localMusicHeroSubtitle =>
      'Selecciona opcionalmente la carpeta de música de tu dispositivo para explorar álbumes, artistas y carpetas como en Navidrome, con reproducción instantánea y análisis de espectrograma HD.';

  @override
  String get selectMusicFolderBtn => 'Seleccionar carpeta de música';

  @override
  String get changeMusicFolderTooltip => 'Cambiar carpeta de música';

  @override
  String get clearMusicFolderTooltip => 'Desvincular carpeta';

  @override
  String get rescanFolderTooltip => 'Reescanear carpeta';

  @override
  String get localFeature1Title => 'Explora como Navidrome, 100% offline';

  @override
  String get localFeature1Sub =>
      'Agrupa automáticamente tus archivos FLAC, WAV, MP3, ALAC y DSD en álbumes, artistas y carpetas.';

  @override
  String get localFeature2Title => 'Reproduce directo sin duplicar archivos';

  @override
  String get localFeature2Sub =>
      'Escucha directo desde tu almacenamiento con reproducción en segundo plano y mini reproductor.';

  @override
  String get localFeature3Title => 'Auditoría Spek-HD en un toque';

  @override
  String get localFeature3Sub =>
      'Inspecciona el espectrograma real 1600×1024 de cualquier pista local y detecta falsos upsamples al instante.';

  @override
  String get localSearchHint =>
      'Buscar canciones, álbumes o artistas locales...';

  @override
  String get tabFolders => 'Carpetas';

  @override
  String scanningLocalCount(int count) {
    return 'Escaneando audio local... ($count)';
  }

  @override
  String get noLocalAudioFound =>
      'No se encontraron archivos de audio compatibles en esta carpeta.';

  @override
  String get quickFoldersLabel => 'Carpetas rápidas';

  @override
  String get folderPermissionDenied =>
      'Se requiere permiso de audio/almacenamiento para leer carpetas locales.';

  @override
  String get alreadyInLibrary => 'Guardado en Biblioteca';

  @override
  String get saveToLibraryTooltip => 'Añadir a Biblioteca';

  @override
  String addedToLibrary(String title) {
    return 'Añadido a Biblioteca: $title';
  }

  @override
  String get whyThisRatingTitle => '¿Por qué esta valoración?';

  @override
  String ratingPointsOf(int earned, int max) {
    return '$earned / $max pts';
  }

  @override
  String get factorFormat => 'Formato de contenedor';

  @override
  String get factorBitrate => 'Bitrate';

  @override
  String get factorSampleRate => 'Frecuencia de muestreo';

  @override
  String get factorBitDepth => 'Profundidad de bits';

  @override
  String reasonFormatLossless(String format) {
    return '$format es un formato sin pérdida que conserva todas las muestras de audio.';
  }

  @override
  String reasonFormatLossy(String format) {
    return '$format usa compresión con pérdida que descarta información de alta frecuencia.';
  }

  @override
  String reasonBitrateLossless(int kbps) {
    return 'Bitrate alto ($kbps kbps) acorde a audio sin compresión o sin pérdida.';
  }

  @override
  String reasonBitrateHigh(int kbps) {
    return 'Bitrate sólido ($kbps kbps) adecuado para audio con pérdida de alta calidad.';
  }

  @override
  String reasonBitrateMedium(int kbps) {
    return 'Bitrate moderado ($kbps kbps); mayor probabilidad de pérdida por compresión.';
  }

  @override
  String reasonBitrateLow(int kbps) {
    return 'Bitrate bajo ($kbps kbps), provocando recorte de frecuencias y pérdida de detalle.';
  }

  @override
  String get reasonBitrateUnknown =>
      'No se encontró metadata de bitrate o es muy bajo.';

  @override
  String reasonSampleRateHiRes(String khz) {
    return 'Frecuencia Hi-Res ($khz kHz) capaz de almacenar detalle ultrasónico sobre 24 kHz.';
  }

  @override
  String reasonSampleRateStudio(String khz) {
    return 'Frecuencia de estudio ($khz kHz) con extensión limpia hasta 24 kHz.';
  }

  @override
  String reasonSampleRateCd(String khz) {
    return 'Frecuencia estándar calidad CD ($khz kHz), cubriendo hasta 22.05 kHz.';
  }

  @override
  String reasonSampleRateLow(String khz) {
    return 'Inferior a calidad CD ($khz kHz), limitando el ancho de banda agudo.';
  }

  @override
  String reasonBitDepthDsd(String khz) {
    return 'Flujo DSD 1-bit de alta tasa ($khz kHz) con rango dinámico de estudio.';
  }

  @override
  String get reasonBitDepth24 =>
      'Profundidad de 24 bits con amplio rango dinámico de estudio (~144 dB teóricos).';

  @override
  String get reasonBitDepth16 =>
      'Profundidad estándar CD de 16 bits (~96 dB de rango dinámico).';

  @override
  String reasonBitDepthLow(int bits) {
    return 'Profundidad de bits reducida o no reportada ($bits bit).';
  }

  @override
  String get ratingCaveatNote =>
      'Nota: esta puntuación evalúa los metadatos y el formato del archivo. Abre el Espectrograma HD para verificar visualmente que no sea un archivo reconvertido o falso.';

  @override
  String get openHdSpectrogram => 'Abrir Espectrograma HD';

  @override
  String get cutoffLineChip => 'Línea de corte';
}
