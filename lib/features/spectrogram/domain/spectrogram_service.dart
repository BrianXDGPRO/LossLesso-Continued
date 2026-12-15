import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'fft_engine.dart';

enum AuthenticityVerdict {
  real('real'),
  fake('fake'),
  inconclusive('inconclusive');

  const AuthenticityVerdict(this.key);
  final String key;

  static AuthenticityVerdict fromKey(String? value) {
    for (final v in AuthenticityVerdict.values) {
      if (v.key == value) return v;
    }
    return AuthenticityVerdict.inconclusive;
  }
}

/// Compact quantized spectrogram matrix.
/// Row 0 corresponds to [maxFrequencyHz] (top), Row [rows - 1] corresponds to [minFrequencyHz] (bottom).
/// Values are 0..255 representing [-120 dB .. 0 dB].
class SpectrogramMatrix {
  const SpectrogramMatrix({
    required this.bytes,
    required this.rows,
    required this.cols,
    this.minFrequencyHz = 0,
    required this.maxFrequencyHz,
  });

  final Uint8List bytes;
  final int rows;
  final int cols;
  final int minFrequencyHz;
  final int maxFrequencyHz;

  double normalizedAt(int row, int col) {
    if (row < 0 || row >= rows || col < 0 || col >= cols) return 0.0;
    return bytes[row * cols + col] / 255.0;
  }

  double dbAt(int row, int col) {
    return normalizedAt(row, col) * 120.0 - 120.0;
  }
}

class SpectrogramResult {
  const SpectrogramResult({
    required this.channelMatrices,
    required this.rows,
    required this.cols,
    required this.isRealFrequency,
    required this.description,
    required this.sampleRate,
    required this.maxFrequencyHz,
    required this.durationSeconds,
    required this.feedback,
    required this.estimatedCutoffHz,
    required this.autoVerdict,
    required this.confidence,
    required this.shortSummary,
    required this.realEvidence,
    required this.fakeEvidence,
  });

  /// Quantized 0..255 matrices (row 0 = top / maxFreq, row rows-1 = 0 Hz), length = rows * cols.
  final List<Uint8List> channelMatrices;
  final int rows;
  final int cols;
  final bool isRealFrequency;
  final String description;
  final int? sampleRate;
  final int maxFrequencyHz;
  final double durationSeconds;
  final String feedback;
  final int estimatedCutoffHz;
  final AuthenticityVerdict autoVerdict;
  final double confidence;
  final String shortSummary;
  final List<String> realEvidence;
  final List<String> fakeEvidence;

  SpectrogramMatrix channelMatrix(int index) {
    final safeIdx = index.clamp(0, channelMatrices.length - 1);
    return SpectrogramMatrix(
      bytes: channelMatrices[safeIdx],
      rows: rows,
      cols: cols,
      minFrequencyHz: 0,
      maxFrequencyHz: maxFrequencyHz,
    );
  }

  /// Serializes all channels + metadata into a compact gzip-compressed binary file.
  Uint8List encodeBinaryGzip() {
    final header = ByteData(28);
    // Magic "SPEC" + version 1
    header.setUint8(0, 0x53);
    header.setUint8(1, 0x50);
    header.setUint8(2, 0x45);
    header.setUint8(3, 0x43);
    header.setUint16(4, 1, Endian.little);
    header.setUint16(6, channelMatrices.length, Endian.little);
    header.setUint16(8, rows, Endian.little);
    header.setUint16(10, cols, Endian.little);
    header.setUint32(12, sampleRate ?? 44100, Endian.little);
    header.setUint32(16, maxFrequencyHz, Endian.little);
    header.setFloat64(20, durationSeconds, Endian.little);

    final builder = BytesBuilder(copy: false);
    builder.add(header.buffer.asUint8List());
    for (final ch in channelMatrices) {
      builder.add(ch);
    }
    return Uint8List.fromList(gzip.encode(builder.takeBytes()));
  }

  static List<Uint8List>? decodeBinaryChannels(Uint8List gzippedBytes, int expectedRows, int expectedCols) {
    try {
      final raw = Uint8List.fromList(gzip.decode(gzippedBytes));
      if (raw.length < 28) return null;
      if (raw[0] != 0x53 || raw[1] != 0x50 || raw[2] != 0x45 || raw[3] != 0x43) return null;
      final bd = ByteData.sublistView(raw);
      final version = bd.getUint16(4, Endian.little);
      if (version != 1) return null;
      final channelCount = bd.getUint16(6, Endian.little);
      final rows = bd.getUint16(8, Endian.little);
      final cols = bd.getUint16(10, Endian.little);
      if (rows != expectedRows || cols != expectedCols) return null;
      final planeSize = rows * cols;
      if (28 + channelCount * planeSize > raw.length) return null;

      final channels = <Uint8List>[];
      for (int c = 0; c < channelCount; c++) {
        final start = 28 + c * planeSize;
        channels.add(Uint8List.sublistView(raw, start, start + planeSize));
      }
      return channels;
    } catch (_) {
      return null;
    }
  }
}

class SpectrogramService {
  static const MethodChannel _decoderChannel = MethodChannel('losslesso/decoder');
  static const int defaultTimeColumns = 1600;
  static const int defaultFreqRows = 1024;
  static const int defaultWindowSize = 2048;

  // Keeps decoded temp WAVs briefly so on-demand HD Region Re-FFT is instant for FLAC/MP3/AAC.
  final Map<String, String> _decodedWavCache = <String, String>{};

  Future<SpectrogramResult> generateMatrix(
    String filePath, {
    int? preferredSampleRate,
    int timeColumns = defaultTimeColumns,
    int freqRows = defaultFreqRows,
    int windowSize = defaultWindowSize,
    FftWindowType windowType = FftWindowType.hann,
  }) async {
    final directHeader = parseWavHeader(filePath);
    if (directHeader != null) {
      return _analyzeWav(
        wavPath: filePath,
        header: directHeader,
        description: 'Espectrograma FFT real (PCM WAV nativo, canales separados).',
        timeColumns: timeColumns,
        freqRows: freqRows,
        windowSize: windowSize,
        windowType: windowType,
      );
    }

    final decodedWavPath = await _getOrDecodeWav(filePath);
    if (decodedWavPath != null) {
      final decodedHeader = parseWavHeader(decodedWavPath);
      if (decodedHeader != null) {
        return _analyzeWav(
          wavPath: decodedWavPath,
          header: decodedHeader,
          description: 'Espectrograma FFT real desde PCM decodificado conservando sample rate nativo.',
          timeColumns: timeColumns,
          freqRows: freqRows,
          windowSize: windowSize,
          windowType: windowType,
        );
      }
    }

    final fallback = _buildFallbackMatrixFromFile(filePath, freqRows, timeColumns);
    final inferredSampleRate = (preferredSampleRate != null && preferredSampleRate > 0) ? preferredSampleRate : 44100;
    final maxFrequencyHz = inferredSampleRate ~/ 2;
    final cutoff = _estimateCutoffHz(fallback, freqRows, timeColumns, maxFrequencyHz);
    final diagnosis = _autoDiagnose(fallback, freqRows, timeColumns, maxFrequencyHz, false, cutoff);
    return SpectrogramResult(
      channelMatrices: [fallback],
      rows: freqRows,
      cols: timeColumns,
      isRealFrequency: false,
      description: 'No se pudo decodificar a PCM. Se muestra vista aproximada de archivo.',
      sampleRate: inferredSampleRate,
      maxFrequencyHz: maxFrequencyHz,
      durationSeconds: 60.0,
      feedback: _buildFeedback(maxFrequencyHz: maxFrequencyHz, diagnosis: diagnosis, cutoff: cutoff, isReal: false),
      estimatedCutoffHz: cutoff,
      autoVerdict: diagnosis.verdict,
      confidence: diagnosis.confidence,
      shortSummary: diagnosis.summary,
      realEvidence: diagnosis.realEvidence,
      fakeEvidence: diagnosis.fakeEvidence,
    );
  }

  /// Generates a high-resolution Re-FFT matrix strictly for the zoomed viewport
  /// [timeStartNorm..timeEndNorm] x [freqStartNorm..freqEndNorm] where freq=0 is 0 Hz and freq=1 is Nyquist.
  Future<SpectrogramMatrix?> generateRegionMatrix({
    required String filePath,
    required double timeStartNorm,
    required double timeEndNorm,
    required double freqStartNorm,
    required double freqEndNorm,
    int channelIndex = 0,
    int targetCols = 512,
    int targetRows = 384,
    int windowSize = 4096,
    FftWindowType windowType = FftWindowType.hann,
  }) async {
    String? wavPath;
    WavHeader? header = parseWavHeader(filePath);
    if (header != null) {
      wavPath = filePath;
    } else {
      wavPath = await _getOrDecodeWav(filePath);
      if (wavPath != null) {
        header = parseWavHeader(wavPath);
      }
    }
    if (wavPath == null || header == null) return null;

    final safeChannel = channelIndex.clamp(0, max(0, header.channels - 1));
    final nyquist = header.sampleRate ~/ 2;
    final tStart = timeStartNorm.clamp(0.0, 0.99);
    final tEnd = timeEndNorm.clamp(tStart + 0.005, 1.0);
    final fStart = freqStartNorm.clamp(0.0, 0.99);
    final fEnd = freqEndNorm.clamp(fStart + 0.005, 1.0);

    final bytes = await compute(
      _buildRegionMatrixInIsolate,
      <String, dynamic>{
        'filePath': wavPath,
        'dataOffset': header.dataOffset,
        'dataSize': header.dataSize,
        'channels': header.channels,
        'bitsPerSample': header.bitsPerSample,
        'audioFormat': header.audioFormat,
        'sampleRate': header.sampleRate,
        'targetChannel': safeChannel,
        'timeStartNorm': tStart,
        'timeEndNorm': tEnd,
        'freqStartNorm': fStart,
        'freqEndNorm': fEnd,
        'targetCols': targetCols,
        'targetRows': targetRows,
        'windowSize': windowSize,
        'windowType': windowType.key,
      },
    );

    return SpectrogramMatrix(
      bytes: bytes,
      rows: targetRows,
      cols: targetCols,
      minFrequencyHz: (fStart * nyquist).round(),
      maxFrequencyHz: (fEnd * nyquist).round(),
    );
  }

  Future<SpectrogramResult> _analyzeWav({
    required String wavPath,
    required WavHeader header,
    required String description,
    required int timeColumns,
    required int freqRows,
    required int windowSize,
    required FftWindowType windowType,
  }) async {
    final channelsToAnalyze = min(2, max(1, header.channels));
    final matrices = await compute(
      _buildMultiChannelSpectrogramInIsolate,
      <String, dynamic>{
        'filePath': wavPath,
        'dataOffset': header.dataOffset,
        'dataSize': header.dataSize,
        'channels': header.channels,
        'channelsToAnalyze': channelsToAnalyze,
        'bitsPerSample': header.bitsPerSample,
        'audioFormat': header.audioFormat,
        'sampleRate': header.sampleRate,
        'timeColumns': timeColumns,
        'freqRows': freqRows,
        'windowSize': windowSize,
        'windowType': windowType.key,
      },
    );

    final bytesPerSample = max(1, header.bitsPerSample ~/ 8);
    final frameSize = max(1, header.channels * bytesPerSample);
    final totalFrames = header.dataSize ~/ frameSize;
    final durationSeconds = totalFrames / max(1, header.sampleRate);

    // Nyquist frequency is always sampleRate / 2 for real PCM signals.
    final maxFrequencyHz = header.sampleRate ~/ 2;
    final primaryMatrix = matrices.first;
    final cutoff = _estimateCutoffHz(primaryMatrix, freqRows, timeColumns, maxFrequencyHz);
    final diagnosis = _autoDiagnose(primaryMatrix, freqRows, timeColumns, maxFrequencyHz, true, cutoff);

    return SpectrogramResult(
      channelMatrices: matrices,
      rows: freqRows,
      cols: timeColumns,
      isRealFrequency: true,
      description: description,
      sampleRate: header.sampleRate,
      maxFrequencyHz: maxFrequencyHz,
      durationSeconds: durationSeconds > 0 ? durationSeconds : 1.0,
      feedback: _buildFeedback(maxFrequencyHz: maxFrequencyHz, diagnosis: diagnosis, cutoff: cutoff, isReal: true),
      estimatedCutoffHz: cutoff,
      autoVerdict: diagnosis.verdict,
      confidence: diagnosis.confidence,
      shortSummary: diagnosis.summary,
      realEvidence: diagnosis.realEvidence,
      fakeEvidence: diagnosis.fakeEvidence,
    );
  }

  Future<String?> _getOrDecodeWav(String filePath) async {
    final cached = _decodedWavCache[filePath];
    if (cached != null && await File(cached).exists()) {
      return cached;
    }

    // Prefer FFmpegKit first so Hi-Res FLAC/ALAC/AIFF/WV/APE keep native sample rate & 24-bit precision.
    final ffmpegPath = await _decodeWithFfmpeg(filePath);
    if (ffmpegPath != null) {
      _putDecodedCache(filePath, ffmpegPath);
      return ffmpegPath;
    }

    final platformPath = await _decodeWithPlatformChannel(filePath);
    if (platformPath != null) {
      _putDecodedCache(filePath, platformPath);
      return platformPath;
    }

    return null;
  }

  void _putDecodedCache(String sourcePath, String wavPath) {
    if (_decodedWavCache.length >= 2) {
      final oldestKey = _decodedWavCache.keys.first;
      final oldestPath = _decodedWavCache.remove(oldestKey);
      if (oldestPath != null && oldestPath != wavPath) {
        try {
          File(oldestPath).delete();
        } catch (_) {}
      }
    }
    _decodedWavCache[sourcePath] = wavPath;
  }

  Future<void> clearDecodedCache() async {
    for (final wavPath in _decodedWavCache.values) {
      try {
        final f = File(wavPath);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    _decodedWavCache.clear();
  }

  Future<String?> _decodeWithFfmpeg(String inputPath) async {
    try {
      if (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS) return null;
      final tempDir = await getTemporaryDirectory();
      final outPath = p.join(tempDir.path, 'spek_ff_${DateTime.now().microsecondsSinceEpoch}.wav');
      final escapedInput = inputPath.replaceAll('"', '\\"');
      final escapedOut = outPath.replaceAll('"', '\\"');
      final ext = p.extension(inputPath).replaceAll('.', '').toLowerCase();
      final isLossless = ext == 'flac' || ext == 'alac' || ext == 'aiff' || ext == 'aif' || ext == 'wv' || ext == 'ape';
      final codec = isLossless ? 'pcm_s24le' : 'pcm_s16le';

      final command = '-y -i "$escapedInput" -vn -c:a $codec "$escapedOut"';
      final session = await FFmpegKit.execute(command);
      final rc = await session.getReturnCode();
      if (ReturnCode.isSuccess(rc)) {
        final f = File(outPath);
        if (await f.exists() && await f.length() > 44) {
          return outPath;
        }
      }
      try {
        final f = File(outPath);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    } catch (_) {}
    return null;
  }

  Future<String?> _decodeWithPlatformChannel(String inputPath) async {
    if (!Platform.isAndroid) return null;
    try {
      final path = await _decoderChannel.invokeMethod<String>('decodeToWav', <String, dynamic>{
        'inputPath': inputPath,
      });
      if (path != null && path.isNotEmpty && await File(path).exists()) {
        return path;
      }
    } catch (_) {}
    return null;
  }

  /// Parses RIFF/WAVE header including PCM (format 1), IEEE Float (format 3), and WAVE_FORMAT_EXTENSIBLE (0xFFFE).
  static WavHeader? parseWavHeader(String filePath) {
    final file = File(filePath);
    if (!file.existsSync()) return null;
    final raf = file.openSync(mode: FileMode.read);
    try {
      final fileLength = raf.lengthSync();
      if (fileLength < 44) return null;

      final riff = raf.readSync(12);
      if (String.fromCharCodes(riff.sublist(0, 4)) != 'RIFF' ||
          String.fromCharCodes(riff.sublist(8, 12)) != 'WAVE') {
        return null;
      }

      int offset = 12;
      int? audioFormat;
      int? channels;
      int? sampleRate;
      int? bitsPerSample;
      int dataOffset = -1;
      int dataSize = 0;

      while (offset + 8 <= fileLength) {
        raf.setPositionSync(offset);
        final chunkHeader = raf.readSync(8);
        if (chunkHeader.length < 8) break;

        final chunkId = String.fromCharCodes(chunkHeader.sublist(0, 4));
        final chunkSize = _readUint32(chunkHeader, 4);

        if (chunkId == 'fmt ' && chunkSize >= 16) {
          final readLen = min(chunkSize, 40);
          final fmtData = raf.readSync(readLen);
          if (fmtData.length >= 16) {
            audioFormat = _readUint16(fmtData, 0);
            channels = _readUint16(fmtData, 2);
            sampleRate = _readUint32(fmtData, 4);
            bitsPerSample = _readUint16(fmtData, 14);
            // WAVE_FORMAT_EXTENSIBLE (0xFFFE): subformat tag at bytes 24..25
            if (audioFormat == 0xFFFE && fmtData.length >= 26) {
              audioFormat = _readUint16(fmtData, 24);
            }
          }
        } else if (chunkId == 'data') {
          dataOffset = offset + 8;
          dataSize = min(chunkSize, fileLength - dataOffset);
          break;
        }

        if (chunkSize == 0 && offset > 12) break;
        offset += 8 + chunkSize + (chunkSize.isOdd ? 1 : 0);
      }

      final validFormat = audioFormat == 1 || audioFormat == 3;
      if (!validFormat || channels == null || sampleRate == null || bitsPerSample == null || dataOffset < 0) {
        return null;
      }
      if (channels <= 0 || sampleRate <= 0 || bitsPerSample <= 0) return null;

      return WavHeader(
        audioFormat: audioFormat!,
        dataOffset: dataOffset,
        dataSize: dataSize,
        channels: channels,
        bitsPerSample: bitsPerSample,
        sampleRate: sampleRate,
      );
    } catch (_) {
      return null;
    } finally {
      raf.closeSync();
    }
  }

  Uint8List _buildFallbackMatrixFromFile(String filePath, int rows, int cols) {
    final matrix = Uint8List(rows * cols);
    final file = File(filePath);
    if (!file.existsSync()) return matrix;

    final raf = file.openSync(mode: FileMode.read);
    try {
      final fileLength = raf.lengthSync();
      if (fileLength == 0) return matrix;
      for (int x = 0; x < cols; x++) {
        final offset = ((fileLength / cols) * x).floor();
        for (int y = 0; y < rows; y++) {
          final idx = min(fileLength - 1, offset + y * 5);
          raf.setPositionSync(idx);
          final valBytes = raf.readSync(1);
          if (valBytes.isNotEmpty) {
            final value = pow(valBytes[0] / 255.0, 1.7).toDouble().clamp(0.0, 1.0);
            matrix[(rows - y - 1) * cols + x] = (value * 255.0).round();
          }
        }
      }
    } finally {
      raf.closeSync();
    }
    return matrix;
  }

  /// Estimates spectral cutoff using the 90th percentile energy per frequency row,
  /// making it robust to quiet intros/outros and transient noise.
  int _estimateCutoffHz(Uint8List matrix, int rows, int cols, int maxFrequencyHz) {
    final rowP90 = List<double>.filled(rows, 0.0);
    final colValues = List<int>.filled(cols, 0);
    final p90Idx = (cols * 0.90).floor().clamp(0, cols - 1);

    for (int row = 0; row < rows; row++) {
      final rowOffset = row * cols;
      for (int col = 0; col < cols; col++) {
        colValues[col] = matrix[rowOffset + col];
      }
      colValues.sort();
      rowP90[row] = colValues[p90Idx] / 255.0;
    }

    // Active threshold (~-93.6 dB = (120-93.6)/120 = 0.22)
    const threshold = 0.22;
    int highestActiveRow = rows - 1;
    // Require at least 2 consecutive rows above threshold to avoid single-bin spurious peaks
    for (int row = 0; row < rows - 1; row++) {
      if (rowP90[row] >= threshold && rowP90[row + 1] >= threshold * 0.85) {
        highestActiveRow = row;
        break;
      }
    }

    final normalized = 1.0 - (highestActiveRow / max(1, rows - 1));
    return (normalized * maxFrequencyHz).round().clamp(500, maxFrequencyHz);
  }

  double _bandEnergy(Uint8List matrix, int rows, int cols, {required double from, required double to}) {
    final start = (rows * (1.0 - to)).floor().clamp(0, rows - 1);
    final end = (rows * (1.0 - from)).ceil().clamp(start + 1, rows);
    double sum = 0;
    int count = 0;

    for (int row = start; row < end; row++) {
      final rowOffset = row * cols;
      for (int col = 0; col < cols; col++) {
        sum += matrix[rowOffset + col] / 255.0;
        count++;
      }
    }

    return count == 0 ? 0.0 : sum / count;
  }

  _Diagnosis _autoDiagnose(
    Uint8List matrix,
    int rows,
    int cols,
    int maxFrequencyHz,
    bool isReal,
    int cutoff,
  ) {
    if (!isReal) {
      return const _Diagnosis(
        verdict: AuthenticityVerdict.inconclusive,
        confidence: 0.35,
        summary: 'Análisis automático limitado: no se pudo decodificar PCM exacto.',
        realEvidence: <String>['Archivo escaneado correctamente, pero sin decodificación PCM nativa.'],
        fakeEvidence: <String>['No se pudo validar la respuesta espectral real de frecuencia.'],
      );
    }

    final cutoffRatio = cutoff / max(1, maxFrequencyHz);
    final upperBandEnergy = _bandEnergy(matrix, rows, cols, from: 0.72, to: 1.0);
    final midBandEnergy = _bandEnergy(matrix, rows, cols, from: 0.20, to: 0.60);
    final cutoffText = cutoff >= 1000 ? '${(cutoff / 1000).toStringAsFixed(1)} kHz' : '$cutoff Hz';

    if (cutoff < 18500 && maxFrequencyHz >= 21000) {
      final confidence = (0.74 + (19500 - cutoff) / 22000).clamp(0.74, 0.96).toDouble();
      return _Diagnosis(
        verdict: AuthenticityVerdict.fake,
        confidence: confidence,
        summary: 'Corte espectral abrupto cerca de $cutoffText; patrón característico de códec con pérdida o upsample.',
        realEvidence: <String>[
          if (midBandEnergy > 0.25) 'Contenido armónico sólido en la banda media audible.',
        ],
        fakeEvidence: <String>[
          'Techo espectral temprano alrededor de $cutoffText.',
          'Caída abrupta de energía por encima de $cutoffText (típico de MP3/AAC re-empaquetado).',
          if (maxFrequencyHz > 24000) 'Ausencia de actividad ultrasónica en contenedor Hi-Res.',
        ],
      );
    }

    if (cutoffRatio >= 0.84 || cutoff >= 30000 || (maxFrequencyHz > 24000 && upperBandEnergy > 0.22)) {
      final confidence = (0.72 + (cutoffRatio - 0.80).abs() * 0.5 + (upperBandEnergy * 0.4)).clamp(0.70, 0.96).toDouble();
      return _Diagnosis(
        verdict: AuthenticityVerdict.real,
        confidence: confidence,
        summary: maxFrequencyHz > 24000
            ? 'Extensión ultrasónica real hasta $cutoffText compatible con master Hi-Res.'
            : 'Espectro completo hasta $cutoffText sin corte de compresión con pérdida.',
        realEvidence: <String>[
          'Extensión espectral continua hasta aproximadamente $cutoffText.',
          'Sin brickwall low-pass típico de MP3 (16 kHz) o AAC (18-19 kHz).',
          if (maxFrequencyHz > 24000) 'Actividad real sostenida por encima de 22 kHz.',
        ],
        fakeEvidence: const <String>[
          'No se detecta recorte artificial temprano.',
        ],
      );
    }

    return _Diagnosis(
      verdict: AuthenticityVerdict.inconclusive,
      confidence: (0.55 + (upperBandEnergy * 0.2)).clamp(0.50, 0.72).toDouble(),
      summary: 'Extensión medida hasta $cutoffText; puede tratarse de un master cálido o conversión de alta calidad.',
      realEvidence: <String>[
        'Continuidad energética sólida hasta $cutoffText.',
      ],
      fakeEvidence: <String>[
        'La banda superior cerca de ${(maxFrequencyHz / 1000).toStringAsFixed(1)} kHz muestra atenuación gradual.',
      ],
    );
  }

  String _buildFeedback({
    required int maxFrequencyHz,
    required _Diagnosis diagnosis,
    required int cutoff,
    required bool isReal,
  }) {
    final cutoffText = cutoff >= 1000 ? '${(cutoff / 1000).toStringAsFixed(1)} kHz' : '$cutoff Hz';
    if (!isReal) {
      return 'Lectura aproximada cerca de $cutoffText. Para diagnóstico audiófilo estricto se requiere decodificación PCM.';
    }
    switch (diagnosis.verdict) {
      case AuthenticityVerdict.fake:
        return 'Posible upsample / lossy: corte detectado alrededor de $cutoffText.';
      case AuthenticityVerdict.real:
        return 'Fuente íntegra: extensión espectral verificada hasta $cutoffText.';
      case AuthenticityVerdict.inconclusive:
        return 'Perfil intermedio con límite útil cerca de $cutoffText.';
    }
  }

  static int _readUint16(Uint8List bytes, int offset) => bytes[offset] | (bytes[offset + 1] << 8);
  static int _readUint32(Uint8List bytes, int offset) =>
      bytes[offset] | (bytes[offset + 1] << 8) | (bytes[offset + 2] << 16) | (bytes[offset + 3] << 24);
}

class WavHeader {
  const WavHeader({
    required this.audioFormat,
    required this.dataOffset,
    required this.dataSize,
    required this.channels,
    required this.bitsPerSample,
    required this.sampleRate,
  });

  final int audioFormat;
  final int dataOffset;
  final int dataSize;
  final int channels;
  final int bitsPerSample;
  final int sampleRate;
}

class _Diagnosis {
  const _Diagnosis({
    required this.verdict,
    required this.confidence,
    required this.summary,
    required this.realEvidence,
    required this.fakeEvidence,
  });

  final AuthenticityVerdict verdict;
  final double confidence;
  final String summary;
  final List<String> realEvidence;
  final List<String> fakeEvidence;
}

/// Computes all channels (up to 2) in a single pass of disk reads using Radix-2 Cooley-Tukey FFT.
List<Uint8List> _buildMultiChannelSpectrogramInIsolate(Map<String, dynamic> payload) {
  final filePath = payload['filePath'] as String;
  final dataOffset = payload['dataOffset'] as int;
  final dataSize = payload['dataSize'] as int;
  final channels = payload['channels'] as int;
  final channelsToAnalyze = payload['channelsToAnalyze'] as int;
  final bitsPerSample = payload['bitsPerSample'] as int;
  final audioFormat = payload['audioFormat'] as int;
  final timeColumns = payload['timeColumns'] as int;
  final freqRows = payload['freqRows'] as int;
  final windowSize = payload['windowSize'] as int;
  final windowType = payload['windowType'] != null
      ? FftWindowType.fromKey(payload['windowType'] as String?)
      : FftWindowType.hann;

  final bytesPerSample = bitsPerSample ~/ 8;
  if (bytesPerSample == 0 || channels <= 0) {
    return List.generate(channelsToAnalyze, (_) => Uint8List(freqRows * timeColumns));
  }

  final frameSize = channels * bytesPerSample;
  final totalFrames = dataSize ~/ frameSize;
  if (totalFrames <= 0) {
    return List.generate(channelsToAnalyze, (_) => Uint8List(freqRows * timeColumns));
  }

  final fft = FftEngine.forSize(windowSize, windowType: windowType);
  final maxBin = windowSize ~/ 2;
  final outMatrices = List<Uint8List>.generate(channelsToAnalyze, (_) => Uint8List(freqRows * timeColumns));

  final sampleBuffers = List<Float64List>.generate(channelsToAnalyze, (_) => Float64List(windowSize));
  final powerAccums = List<Float64List>.generate(channelsToAnalyze, (_) => Float64List(maxBin + 1));
  final fftReal = Float64List(windowSize);
  final fftImag = Float64List(windowSize);
  final dftDb = Float64List(maxBin + 1);

  final chunkBuffer = Uint8List(windowSize * frameSize);
  final raf = File(filePath).openSync(mode: FileMode.read);

  try {
    final usableFrames = max(1, totalFrames - windowSize);
    final framesPerCol = totalFrames / max(1, timeColumns);
    final subFrames = framesPerCol >= windowSize * 2.5 ? 3 : (framesPerCol >= windowSize * 1.4 ? 2 : 1);
    final ln10Inv10 = 10.0 / ln10;

    for (int col = 0; col < timeColumns; col++) {
      for (int ch = 0; ch < channelsToAnalyze; ch++) {
        powerAccums[ch].fillRange(0, maxBin + 1, 0.0);
      }

      if (subFrames == 1) {
        final start = timeColumns > 1 ? ((col * usableFrames) ~/ (timeColumns - 1)) : 0;
        final windowLength = min(windowSize, totalFrames - start);
        raf.setPositionSync(dataOffset + start * frameSize);
        final bytesRead = raf.readIntoSync(chunkBuffer, 0, windowLength * frameSize);
        final validFrames = bytesRead ~/ frameSize;

        _decodeInterleavedFrames(
          chunkBuffer: chunkBuffer,
          validFrames: validFrames,
          windowSize: windowSize,
          frameSize: frameSize,
          channels: channels,
          channelsToAnalyze: channelsToAnalyze,
          bytesPerSample: bytesPerSample,
          bitsPerSample: bitsPerSample,
          audioFormat: audioFormat,
          outSamples: sampleBuffers,
        );
        for (int ch = 0; ch < channelsToAnalyze; ch++) {
          fft.accumulatePowerLinear(sampleBuffers[ch], fftReal, fftImag, powerAccums[ch]);
        }
      } else {
        final colSpanStart = (col * totalFrames / timeColumns).floor();
        final colSpanEnd = ((col + 1) * totalFrames / timeColumns).ceil().clamp(colSpanStart + 1, totalFrames);
        final span = colSpanEnd - colSpanStart;
        for (int sf = 0; sf < subFrames; sf++) {
          final center = colSpanStart + (((sf + 0.5) / subFrames) * span).floor();
          final maxStart = max(0, totalFrames - windowSize);
          final start = (center - windowSize ~/ 2).clamp(0, maxStart);
          final windowLength = min(windowSize, totalFrames - start);
          raf.setPositionSync(dataOffset + start * frameSize);
          final bytesRead = raf.readIntoSync(chunkBuffer, 0, windowLength * frameSize);
          final validFrames = bytesRead ~/ frameSize;

          _decodeInterleavedFrames(
            chunkBuffer: chunkBuffer,
            validFrames: validFrames,
            windowSize: windowSize,
            frameSize: frameSize,
            channels: channels,
            channelsToAnalyze: channelsToAnalyze,
            bytesPerSample: bytesPerSample,
            bitsPerSample: bitsPerSample,
            audioFormat: audioFormat,
            outSamples: sampleBuffers,
          );
          for (int ch = 0; ch < channelsToAnalyze; ch++) {
            fft.accumulatePowerLinear(sampleBuffers[ch], fftReal, fftImag, powerAccums[ch]);
          }
        }
      }

      for (int ch = 0; ch < channelsToAnalyze; ch++) {
        final accum = powerAccums[ch];
        for (int b = 0; b <= maxBin; b++) {
          final meanPower = accum[b] / subFrames;
          final db = ln10Inv10 * log(meanPower > 1e-14 ? meanPower : 1e-14);
          dftDb[b] = db < -120.0 ? -120.0 : (db > 0.0 ? 0.0 : db);
        }
        final dest = outMatrices[ch];

        if (freqRows == maxBin) {
          for (int row = 0; row < freqRows; row++) {
            final db = dftDb[row + 1];
            final norm = ((db + 120.0) / 120.0).clamp(0.0, 1.0);
            dest[(freqRows - 1 - row) * timeColumns + col] = (norm * 255.0).round();
          }
        } else {
          for (int row = 0; row < freqRows; row++) {
            final binLow = ((row / freqRows) * maxBin).floor().clamp(0, maxBin);
            final binHigh = (((row + 1) / freqRows) * maxBin).floor().clamp(binLow, maxBin);
            double peakDb = dftDb[binLow];
            for (int b = binLow + 1; b <= binHigh; b++) {
              if (dftDb[b] > peakDb) peakDb = dftDb[b];
            }
            final norm = ((peakDb + 120.0) / 120.0).clamp(0.0, 1.0);
            dest[(freqRows - 1 - row) * timeColumns + col] = (norm * 255.0).round();
          }
        }
      }
    }
  } catch (_) {
  } finally {
    raf.closeSync();
  }

  return outMatrices;
}

/// High-resolution STFT strictly within a zoomed time & frequency region.
Uint8List _buildRegionMatrixInIsolate(Map<String, dynamic> payload) {
  final filePath = payload['filePath'] as String;
  final dataOffset = payload['dataOffset'] as int;
  final dataSize = payload['dataSize'] as int;
  final channels = payload['channels'] as int;
  final bitsPerSample = payload['bitsPerSample'] as int;
  final audioFormat = payload['audioFormat'] as int;
  final targetChannel = payload['targetChannel'] as int;
  final timeStartNorm = payload['timeStartNorm'] as double;
  final timeEndNorm = payload['timeEndNorm'] as double;
  final freqStartNorm = payload['freqStartNorm'] as double;
  final freqEndNorm = payload['freqEndNorm'] as double;
  final cols = payload['targetCols'] as int;
  final rows = payload['targetRows'] as int;
  final windowSize = payload['windowSize'] as int;
  final windowType = payload['windowType'] != null
      ? FftWindowType.fromKey(payload['windowType'] as String?)
      : FftWindowType.hann;

  final out = Uint8List(rows * cols);
  final bytesPerSample = bitsPerSample ~/ 8;
  if (bytesPerSample == 0 || channels <= 0) return out;

  final frameSize = channels * bytesPerSample;
  final totalFrames = dataSize ~/ frameSize;
  if (totalFrames <= 0) return out;

  final startFrame = (timeStartNorm * totalFrames).floor().clamp(0, max(0, totalFrames - 1));
  final endFrame = (timeEndNorm * totalFrames).ceil().clamp(startFrame + 1, totalFrames);
  final regionFrames = endFrame - startFrame;

  final fft = FftEngine.forSize(windowSize, windowType: windowType);
  final maxBin = windowSize ~/ 2;
  final sampleBuf = Float64List(windowSize);
  final powerAccum = Float64List(maxBin + 1);
  final fftReal = Float64List(windowSize);
  final fftImag = Float64List(windowSize);
  final dftDb = Float64List(maxBin + 1);
  final chunkBuffer = Uint8List(windowSize * frameSize);

  final raf = File(filePath).openSync(mode: FileMode.read);
  try {
    final framesPerCol = regionFrames / max(1, cols);
    final subFrames = framesPerCol >= windowSize * 2.5 ? 3 : (framesPerCol >= windowSize * 1.4 ? 2 : 1);
    final ln10Inv10 = 10.0 / ln10;

    for (int col = 0; col < cols; col++) {
      powerAccum.fillRange(0, maxBin + 1, 0.0);
      final colSpanStart = startFrame + (col * regionFrames / cols).floor();
      final colSpanEnd = (startFrame + ((col + 1) * regionFrames / cols).ceil()).clamp(colSpanStart + 1, totalFrames);
      final span = colSpanEnd - colSpanStart;

      for (int sf = 0; sf < subFrames; sf++) {
        final center = colSpanStart + (((sf + 0.5) / subFrames) * span).floor();
        final winStart = (center - windowSize ~/ 2).clamp(0, max(0, totalFrames - 1)).toInt();
        final winLen = min(windowSize, totalFrames - winStart);
        raf.setPositionSync(dataOffset + winStart * frameSize);
        final bytesRead = raf.readIntoSync(chunkBuffer, 0, winLen * frameSize);
        final validFrames = bytesRead ~/ frameSize;

        _decodeSingleChannelFrames(
          chunkBuffer: chunkBuffer,
          validFrames: validFrames,
          windowSize: windowSize,
          frameSize: frameSize,
          targetChannel: targetChannel,
          bytesPerSample: bytesPerSample,
          bitsPerSample: bitsPerSample,
          audioFormat: audioFormat,
          outSamples: sampleBuf,
        );

        fft.accumulatePowerLinear(sampleBuf, fftReal, fftImag, powerAccum);
      }

      for (int b = 0; b <= maxBin; b++) {
        final meanPower = powerAccum[b] / subFrames;
        final db = ln10Inv10 * log(meanPower > 1e-14 ? meanPower : 1e-14);
        dftDb[b] = db < -120.0 ? -120.0 : (db > 0.0 ? 0.0 : db);
      }

      for (int row = 0; row < rows; row++) {
        final fLow = freqStartNorm + (row / rows) * (freqEndNorm - freqStartNorm);
        final fHigh = freqStartNorm + ((row + 1) / rows) * (freqEndNorm - freqStartNorm);
        final binLow = (fLow * maxBin).floor().clamp(0, maxBin);
        final binHigh = (fHigh * maxBin).floor().clamp(binLow, maxBin);

        double peakDb;
        if (binLow == binHigh) {
          // Linear interpolation between bins for ultra-smooth zoomed resolution
          final exactBin = (fLow * maxBin).clamp(0.0, maxBin.toDouble());
          final b0 = exactBin.floor();
          final b1 = min(maxBin, b0 + 1);
          final frac = exactBin - b0;
          peakDb = dftDb[b0] * (1.0 - frac) + dftDb[b1] * frac;
        } else {
          peakDb = dftDb[binLow];
          for (int b = binLow + 1; b <= binHigh; b++) {
            if (dftDb[b] > peakDb) peakDb = dftDb[b];
          }
        }
        final norm = ((peakDb + 120.0) / 120.0).clamp(0.0, 1.0);
        out[(rows - 1 - row) * cols + col] = (norm * 255.0).round();
      }
    }
  } catch (_) {
  } finally {
    raf.closeSync();
  }
  return out;
}

void _decodeInterleavedFrames({
  required Uint8List chunkBuffer,
  required int validFrames,
  required int windowSize,
  required int frameSize,
  required int channels,
  required int channelsToAnalyze,
  required int bytesPerSample,
  required int bitsPerSample,
  required int audioFormat,
  required List<Float64List> outSamples,
}) {
  final bd = ByteData.sublistView(chunkBuffer);
  for (int ch = 0; ch < channelsToAnalyze; ch++) {
    outSamples[ch].fillRange(validFrames, windowSize, 0.0);
  }
  for (int i = 0; i < validFrames; i++) {
    final frameOffset = i * frameSize;
    for (int ch = 0; ch < channelsToAnalyze; ch++) {
      final sampleOffset = frameOffset + ch * bytesPerSample;
      outSamples[ch][i] = _decodeSample(chunkBuffer, bd, sampleOffset, bitsPerSample, audioFormat);
    }
  }
}

void _decodeSingleChannelFrames({
  required Uint8List chunkBuffer,
  required int validFrames,
  required int windowSize,
  required int frameSize,
  required int targetChannel,
  required int bytesPerSample,
  required int bitsPerSample,
  required int audioFormat,
  required Float64List outSamples,
}) {
  final bd = ByteData.sublistView(chunkBuffer);
  outSamples.fillRange(validFrames, windowSize, 0.0);
  for (int i = 0; i < validFrames; i++) {
    final sampleOffset = i * frameSize + targetChannel * bytesPerSample;
    outSamples[i] = _decodeSample(chunkBuffer, bd, sampleOffset, bitsPerSample, audioFormat);
  }
}

double _decodeSample(Uint8List bytes, ByteData bd, int offset, int bitsPerSample, int audioFormat) {
  if (audioFormat == 3 && bitsPerSample == 32) {
    return bd.getFloat32(offset, Endian.little).clamp(-1.0, 1.0);
  }
  if (bitsPerSample == 16) {
    return bd.getInt16(offset, Endian.little) / 32768.0;
  }
  if (bitsPerSample == 24) {
    int val = bytes[offset] | (bytes[offset + 1] << 8) | (bytes[offset + 2] << 16);
    if ((val & 0x800000) != 0) val -= 0x1000000;
    return val / 8388608.0;
  }
  if (bitsPerSample == 32) {
    return bd.getInt32(offset, Endian.little) / 2147483648.0;
  }
  if (bitsPerSample == 8) {
    return (bytes[offset] - 128) / 128.0;
  }
  return 0.0;
}
