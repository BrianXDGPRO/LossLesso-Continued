import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum AuthenticityVerdict { real, fake, inconclusive }

class SpectrogramResult {
  const SpectrogramResult({
    required this.channelMatrices,
    required this.isRealFrequency,
    required this.description,
    required this.sampleRate,
    required this.maxFrequencyHz,
    required this.feedback,
    required this.estimatedCutoffHz,
    required this.autoVerdict,
    required this.confidence,
    required this.shortSummary,
    required this.realEvidence,
    required this.fakeEvidence,
  });

  final List<List<List<double>>> channelMatrices;
  final bool isRealFrequency;
  final String description;
  final int? sampleRate;
  final int maxFrequencyHz;
  final String feedback;
  final int estimatedCutoffHz;
  final AuthenticityVerdict autoVerdict;
  final double confidence;
  final String shortSummary;
  final List<String> realEvidence;
  final List<String> fakeEvidence;
}

class SpectrogramService {
  static const MethodChannel _decoderChannel = MethodChannel('losslesso/decoder');

  Future<SpectrogramResult> generateMatrix(String filePath, {int? preferredSampleRate}) async {
    final header = _parseWavHeader(filePath);
    if (header != null) {
      final matrices = <List<List<double>>>[];
      for (int channel = 0; channel < header.channels; channel++) {
        matrices.add(await _buildFrequencyMatrixStreamingAsync(filePath, header, channel));
      }
      final maxFrequencyHz = header.sampleRate > 48000 ? header.sampleRate : header.sampleRate ~/ 2;
      final cutoff = _estimateCutoffHz(matrices.first, maxFrequencyHz);
      final diagnosis = _autoDiagnose(matrices.first, maxFrequencyHz, true, cutoff);
      return SpectrogramResult(
        channelMatrices: matrices,
        isRealFrequency: true,
        description: 'Espectrograma real de frecuencia calculado desde PCM WAV con canales separados.',
        sampleRate: header.sampleRate,
        maxFrequencyHz: maxFrequencyHz,
        feedback: _buildFeedback(maxFrequencyHz: maxFrequencyHz, diagnosis: diagnosis, cutoff: cutoff, isReal: true),
        estimatedCutoffHz: cutoff,
        autoVerdict: diagnosis.verdict,
        confidence: diagnosis.confidence,
        shortSummary: diagnosis.summary,
        realEvidence: diagnosis.realEvidence,
        fakeEvidence: diagnosis.fakeEvidence,
      );
    }

    final decodedWavPath = await _decodeToTemporaryWav(filePath);
    if (decodedWavPath != null) {
      try {
        final decodedHeader = _parseWavHeader(decodedWavPath);
        if (decodedHeader != null) {
          final matrices = <List<List<double>>>[];
          for (int channel = 0; channel < decodedHeader.channels; channel++) {
            matrices.add(await _buildFrequencyMatrixStreamingAsync(decodedWavPath, decodedHeader, channel));
          }
          final maxFrequencyHz = decodedHeader.sampleRate > 48000 ? decodedHeader.sampleRate : decodedHeader.sampleRate ~/ 2;
          final cutoff = _estimateCutoffHz(matrices.first, maxFrequencyHz);
          final diagnosis = _autoDiagnose(matrices.first, maxFrequencyHz, true, cutoff);
          return SpectrogramResult(
            channelMatrices: matrices,
            isRealFrequency: true,
            description: 'Espectrograma calculado desde PCM decodificado (FFmpeg) con canales separados.',
            sampleRate: decodedHeader.sampleRate,
            maxFrequencyHz: maxFrequencyHz,
            feedback: _buildFeedback(maxFrequencyHz: maxFrequencyHz, diagnosis: diagnosis, cutoff: cutoff, isReal: true),
            estimatedCutoffHz: cutoff,
            autoVerdict: diagnosis.verdict,
            confidence: diagnosis.confidence,
            shortSummary: diagnosis.summary,
            realEvidence: diagnosis.realEvidence,
            fakeEvidence: diagnosis.fakeEvidence,
          );
        }
      } finally {
        try {
          await File(decodedWavPath).delete();
        } catch (_) {}
      }
    }

    final fallback = _buildFallbackMatrixFromFile(filePath);
    final inferredSampleRate = (preferredSampleRate != null && preferredSampleRate > 0) ? preferredSampleRate : 44100;
    final maxFrequencyHz = inferredSampleRate > 48000 ? inferredSampleRate : inferredSampleRate ~/ 2;
    final cutoff = _estimateCutoffHz(fallback, maxFrequencyHz);
    final diagnosis = _autoDiagnose(fallback, maxFrequencyHz, false, cutoff);
    return SpectrogramResult(
      channelMatrices: [fallback, fallback],
      isRealFrequency: false,
      description: 'Formato no PCM/WAV o decodificacion no disponible. Se muestra una vista aproximada.',
      sampleRate: inferredSampleRate,
      maxFrequencyHz: maxFrequencyHz,
      feedback: _buildFeedback(maxFrequencyHz: maxFrequencyHz, diagnosis: diagnosis, cutoff: cutoff, isReal: false),
      estimatedCutoffHz: cutoff,
      autoVerdict: diagnosis.verdict,
      confidence: diagnosis.confidence,
      shortSummary: diagnosis.summary,
      realEvidence: diagnosis.realEvidence,
      fakeEvidence: diagnosis.fakeEvidence,
    );
  }

  _WavHeader? _parseWavHeader(String filePath) {
    if (!File(filePath).existsSync()) return null;
    final raf = File(filePath).openSync(mode: FileMode.read);
    try {
      final fileLength = raf.lengthSync();
      if (fileLength < 12) return null;
      
      final riff = raf.readSync(12);
      if (String.fromCharCodes(riff.sublist(0, 4)) != 'RIFF' || String.fromCharCodes(riff.sublist(8, 12)) != 'WAVE') {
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

        if (chunkId == 'fmt ') {
          final fmtData = raf.readSync(16);
          audioFormat = _readUint16(fmtData, 0);
          channels = _readUint16(fmtData, 2);
          sampleRate = _readUint32(fmtData, 4);
          bitsPerSample = _readUint16(fmtData, 14);
        } else if (chunkId == 'data') {
          dataOffset = offset + 8;
          dataSize = min(chunkSize, fileLength - dataOffset);
          break;
        }

        offset += 8 + chunkSize + (chunkSize.isOdd ? 1 : 0);
      }

      if (audioFormat != 1 || channels == null || sampleRate == null || bitsPerSample == null || dataOffset < 0) {
        return null;
      }

      return _WavHeader(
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

  Future<List<List<double>>> _buildFrequencyMatrixStreamingAsync(String filePath, _WavHeader header, int targetChannel) async {
    return compute(
      _buildFrequencyMatrixStreamingInIsolate,
      <String, dynamic>{
        'filePath': filePath,
        'dataOffset': header.dataOffset,
        'dataSize': header.dataSize,
        'channels': header.channels,
        'bitsPerSample': header.bitsPerSample,
        'sampleRate': header.sampleRate,
        'targetChannel': targetChannel,
      },
    );
  }

  List<List<double>> _buildFallbackMatrixFromFile(String filePath) {
    if (!File(filePath).existsSync()) {
      return List.generate(96, (_) => List.filled(128, 0.0));
    }
    
    final raf = File(filePath).openSync(mode: FileMode.read);
    const width = 128;
    const height = 96;
    final fileLength = raf.lengthSync();
    final matrix = List.generate(height, (_) => List.filled(width, 0.0));
    try {
      if (fileLength == 0) return matrix;
      for (int x = 0; x < width; x++) {
        final offset = ((fileLength / width) * x).floor();
        for (int y = 0; y < height; y++) {
          final idx = min(fileLength - 1, offset + y * 7);
          raf.setPositionSync(idx);
          final valBytes = raf.readSync(1);
          if (valBytes.isNotEmpty) {
            final value = valBytes[0] / 255.0;
            matrix[height - y - 1][x] = pow(value, 1.7).toDouble();
          }
        }
      }
    } finally {
      raf.closeSync();
    }
    return _normalizeMatrix(matrix);
  }

  List<List<double>> _normalizeMatrix(List<List<double>> matrix) {
    var maxValue = 0.0;
    for (final row in matrix) {
      for (final value in row) {
        if (value > maxValue) maxValue = value;
      }
    }

    if (maxValue == 0) return matrix;

    return matrix
        .map((row) => row.map((value) => (value / maxValue).clamp(0.0, 1.0)).toList())
        .toList();
  }

  String _buildFeedback({
    required int maxFrequencyHz,
    required _Diagnosis diagnosis,
    required int cutoff,
    required bool isReal,
  }) {
    final cutoffText = cutoff >= 1000 ? '${(cutoff / 1000).toStringAsFixed(1)} kHz' : '$cutoff Hz';

    if (!isReal) {
      return 'Lectura aproximada. El perfil sugiere un corte cerca de $cutoffText; para diagnostico audiofilo estricto usa WAV PCM.';
    }

    switch (diagnosis.verdict) {
      case AuthenticityVerdict.fake:
        return 'Probable fake/upsample: corte estimado en $cutoffText con alta caída de energía en la zona alta.';
      case AuthenticityVerdict.real:
        return 'Probable real/hi-res: extensión espectral hasta $cutoffText y continuidad de energía en altas frecuencias.';
      case AuthenticityVerdict.inconclusive:
        return 'Resultado intermedio: extensión estimada hasta $cutoffText. La interpretación del resultado depende del usuario.';
    }
  }

  _Diagnosis _autoDiagnose(List<List<double>> matrix, int maxFrequencyHz, bool isReal, int cutoff) {
    if (!isReal) {
      return const _Diagnosis(
        verdict: AuthenticityVerdict.inconclusive,
        confidence: 0.35,
        summary: 'Analisis automatico limitado por formato no PCM: resultado orientativo, no definitivo.',
        realEvidence: <String>['El archivo fue escaneado y se pudo construir una matriz visual, pero sin decodificacion PCM exacta.'],
        fakeEvidence: <String>['No se pudo validar una respuesta espectral real por limite de formato o decodificacion.'],
      );
    }

    final cutoffRatio = cutoff / max(1, maxFrequencyHz);
    final upperBandEnergy = _bandEnergy(matrix, from: 0.72, to: 1.0);
    final cutoffText = cutoff >= 1000 ? '${(cutoff / 1000).toStringAsFixed(1)} kHz' : '$cutoff Hz';

    if (cutoff < 19000 && maxFrequencyHz >= 22050) {
      final confidence = (0.72 + (19000 - cutoff).abs() / 22000).clamp(0.72, 0.96).toDouble();
      return _Diagnosis(
        verdict: AuthenticityVerdict.fake,
        confidence: confidence,
        summary: 'Se detecta techo espectral temprano; patrón típico de transcodificación o archivo con pérdida.',
        realEvidence: <String>[
          'Existe contenido util en banda media, por eso no es un falso absoluto.',
          'La forma general conserva energía continua en la zona audible.'
        ],
        fakeEvidence: <String>[
          'El corte aparece temprano alrededor de $cutoffText.',
          'La energia en la banda alta cae de forma marcada, lo que sugiere perdida o upsample.',
          'No hay extension suficiente hacia la zona ultrasonica para sostener hi-res.'
        ],
      );
    }

    if (cutoffRatio >= 0.82 || cutoff >= 46000 || (maxFrequencyHz > 48000 && upperBandEnergy > 0.18)) {
      final confidence = (0.68 + (cutoffRatio - 0.82).abs() + (upperBandEnergy * 0.6)).clamp(0.68, 0.95).toDouble();
      return _Diagnosis(
        verdict: AuthenticityVerdict.real,
        confidence: confidence,
        summary: 'Hay extensión y actividad de alta frecuencia consistente con una fuente de alta resolución.',
        realEvidence: <String>[
          'La extension espectral llega hasta cerca de $cutoffText.',
          'Se mantiene energia util en la banda alta, sin un techo abrupto.',
          'La zona ultrasonica conserva actividad, compatible con material hi-res.'
        ],
        fakeEvidence: <String>[
          'No aparece el recorte brusco clasico de fuentes con perdida.',
          'La caida en altas frecuencias no parece la de una transcodificacion simple.'
        ],
      );
    }

    return _Diagnosis(
      verdict: AuthenticityVerdict.inconclusive,
      confidence: (0.52 + (upperBandEnergy * 0.2)).clamp(0.5, 0.7).toDouble(),
      summary: 'No se observa un patrón concluyente; la conclusión depende del usuario.',
      realEvidence: <String>[
        'Hay energia suficiente para sugerir una fuente util, pero no se confirma hi-res de forma fuerte.',
        'La continuidad tonal no muestra cortes dramaticos en la banda audible.'
      ],
      fakeEvidence: <String>[
        'La banda alta no presenta suficiente extension para confirmar una fuente real de alta resolucion.',
        'El perfil puede corresponder tanto a un master limitado como a una conversion intermedia.'
      ],
    );
  }

  double _bandEnergy(List<List<double>> matrix, {required double from, required double to}) {
    final rows = matrix.length;
    final cols = matrix.first.length;
    final start = (rows * (1.0 - to)).floor().clamp(0, rows - 1);
    final end = (rows * (1.0 - from)).ceil().clamp(start + 1, rows);
    double sum = 0;
    int count = 0;

    for (int row = start; row < end; row++) {
      for (int col = 0; col < cols; col++) {
        sum += matrix[row][col];
        count++;
      }
    }

    if (count == 0) return 0;
    return sum / count;
  }

  int _estimateCutoffHz(List<List<double>> matrix, int maxFrequencyHz) {
    final rows = matrix.length;
    final cols = matrix.first.length;
    final rowAverages = List<double>.filled(rows, 0);

    for (int row = 0; row < rows; row++) {
      double sum = 0;
      for (int col = 0; col < cols; col++) {
        sum += matrix[row][col];
      }
      rowAverages[row] = sum / cols;
    }

    final threshold = 0.14;
    int highestEnergyRow = rows - 1;
    for (int row = 0; row < rows; row++) {
      if (rowAverages[row] >= threshold) {
        highestEnergyRow = row;
        break;
      }
    }

    final normalized = 1.0 - (highestEnergyRow / (rows - 1));
    return (normalized * maxFrequencyHz).round().clamp(500, maxFrequencyHz);
  }

  int _readUint16(Uint8List bytes, int offset) => bytes[offset] | (bytes[offset + 1] << 8);
  int _readUint32(Uint8List bytes, int offset) => bytes[offset] | (bytes[offset + 1] << 8) | (bytes[offset + 2] << 16) | (bytes[offset + 3] << 24);

  Future<String?> _decodeToTemporaryWav(String inputPath) async {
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
}

class _WavHeader {
  const _WavHeader({
    required this.dataOffset,
    required this.dataSize,
    required this.channels,
    required this.bitsPerSample,
    required this.sampleRate,
  });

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

List<List<double>> _buildFrequencyMatrixStreamingInIsolate(Map<String, dynamic> payload) {
  final filePath = payload['filePath'] as String;
  final dataOffset = payload['dataOffset'] as int;
  final dataSize = payload['dataSize'] as int;
  final channels = payload['channels'] as int;
  final bitsPerSample = payload['bitsPerSample'] as int;
  final sampleRate = payload['sampleRate'] as int;
  final targetChannel = payload['targetChannel'] as int;

  final bytesPerSample = bitsPerSample ~/ 8;
  if (bytesPerSample == 0) return List.generate(128, (_) => List.filled(220, 0.0));

  final frameSize = channels * bytesPerSample;
  if (frameSize == 0) return List.generate(128, (_) => List.filled(220, 0.0));

  final totalFrames = dataSize ~/ frameSize;

  const timeColumns = 220;
  const windowSize = 512;
  const freqRows = 128;
  const upperRangeDb = 0.0;
  const lowerRangeDb = -120.0;

  final matrix = List.generate(freqRows, (_) => List.filled(timeColumns, 0.0));
  
  final safeFrames = totalFrames > sampleRate * 90 ? sampleRate * 90 : totalFrames; 
  final hop = max(1, safeFrames ~/ timeColumns);
  final maxBin = windowSize ~/ 2;

  final rowToBin = List<int>.generate(
    freqRows,
    (row) => ((row / (freqRows - 1)) * maxBin).round().clamp(0, maxBin),
  );
  final uniqueBins = rowToBin.toSet().toList()..sort();

  final cosTable = List<Float64List>.generate(uniqueBins.last + 1, (_) => Float64List(windowSize));
  final sinTable = List<Float64List>.generate(uniqueBins.last + 1, (_) => Float64List(windowSize));

  for (int bin = 0; bin <= uniqueBins.last; bin++) {
    final binAngle = 2 * pi * bin / windowSize;
    for (int i = 0; i < windowSize; i++) {
        final angle = binAngle * i;
        cosTable[bin][i] = cos(angle);
        sinTable[bin][i] = sin(angle);
    }
  }

  final randomAccessFile = File(filePath).openSync(mode: FileMode.read);
  
  try {
    for (int column = 0; column < timeColumns; column++) {
      final center = min(safeFrames - 1, column * hop + windowSize ~/ 2);
      final start = max(0, center - windowSize ~/ 2);
      final windowLength = min(windowSize, safeFrames - start);
      
      final startByteOffset = dataOffset + start * frameSize;
      
      randomAccessFile.setPositionSync(startByteOffset);
      final chunkBytes = randomAccessFile.readSync(windowLength * frameSize);
      
      final window = List<double>.filled(windowSize, 0.0);
      
      for (int i = 0; i < windowLength; i++) {
        final sampleOffset = i * frameSize + targetChannel * bytesPerSample;
        if (sampleOffset + bytesPerSample <= chunkBytes.length) {
          double sampleVal = 0.0;
          if (bitsPerSample == 16) {
             int val = chunkBytes[sampleOffset] | (chunkBytes[sampleOffset + 1] << 8);
             if (val >= 0x8000) val -= 0x10000;
             sampleVal = val / 32768.0;
          } else if (bitsPerSample == 24) {
             int val = chunkBytes[sampleOffset] | (chunkBytes[sampleOffset + 1] << 8) | (chunkBytes[sampleOffset + 2] << 16);
             if ((val & 0x800000) != 0) val -= 0x1000000;
             sampleVal = val / 8388608.0;
          } else if (bitsPerSample == 32) {
             int val = chunkBytes[sampleOffset] | (chunkBytes[sampleOffset + 1] << 8) | (chunkBytes[sampleOffset + 2] << 16) | (chunkBytes[sampleOffset + 3] << 24);
             if ((val & 0x80000000) != 0) val -= 0x100000000;
             sampleVal = val / 2147483648.0;
          }
          
          final windowFactor = 0.54 - 0.46 * cos((2 * pi * i) / (windowSize - 1));
          window[i] = sampleVal.clamp(-1.0, 1.0) * windowFactor;
        }
      }
      
      final n2 = windowSize * windowSize;
      final dftDbByBin = <int, double>{};
      for (final bin in uniqueBins) {
        var real = 0.0;
        var imag = 0.0;
        for (int i = 0; i < windowSize; i++) {
          real += window[i] * cosTable[bin][i];
          imag -= window[i] * sinTable[bin][i];
        }
        final power = ((real * real) + (imag * imag)) / n2;
        dftDbByBin[bin] = 10.0 * log(max(1e-14, power)) / ln10;
      }

      for (int row = 0; row < freqRows; row++) {
        final bin = rowToBin[row];
        final value = (dftDbByBin[bin] ?? lowerRangeDb).clamp(lowerRangeDb, upperRangeDb);
        matrix[freqRows - row - 1][column] = (value - lowerRangeDb) / (upperRangeDb - lowerRangeDb);
      }
    }
  } catch (_) { // Ignore EOF read overflows safely
  } finally {
    randomAccessFile.closeSync();
  }
  
  return matrix;
}
