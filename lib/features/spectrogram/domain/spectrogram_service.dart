import 'dart:io';
import 'dart:math';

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
    final bytes = await File(filePath).readAsBytes();
    if (_looksLikeWav(bytes)) {
      final wav = _decodeWav(bytes);
      if (wav != null) {
        final matrices = <List<List<double>>>[];
        for (final channelSamples in wav.channels) {
          matrices.add(await _buildFrequencyMatrixAsync(channelSamples, wav.sampleRate));
        }
        final maxFrequencyHz = wav.sampleRate > 48000 ? wav.sampleRate : wav.sampleRate ~/ 2;
        final cutoff = _estimateCutoffHz(matrices.first, maxFrequencyHz);
        final diagnosis = _autoDiagnose(matrices.first, maxFrequencyHz, true, cutoff);
        return SpectrogramResult(
          channelMatrices: matrices,
          isRealFrequency: true,
          description: 'Espectrograma real de frecuencia calculado desde PCM WAV con canales separados.',
          sampleRate: wav.sampleRate,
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
    }

    final decodedWavPath = await _decodeToTemporaryWav(filePath);
    if (decodedWavPath != null) {
      try {
        final decodedBytes = await File(decodedWavPath).readAsBytes();
        final wav = _decodeWav(decodedBytes);
        if (wav != null) {
          final matrices = <List<List<double>>>[];
          for (final channelSamples in wav.channels) {
            matrices.add(await _buildFrequencyMatrixAsync(channelSamples, wav.sampleRate));
          }
          final maxFrequencyHz = wav.sampleRate > 48000 ? wav.sampleRate : wav.sampleRate ~/ 2;
          final cutoff = _estimateCutoffHz(matrices.first, maxFrequencyHz);
          final diagnosis = _autoDiagnose(matrices.first, maxFrequencyHz, true, cutoff);
          return SpectrogramResult(
            channelMatrices: matrices,
            isRealFrequency: true,
            description: 'Espectrograma calculado desde PCM decodificado (FFmpeg) con canales separados.',
            sampleRate: wav.sampleRate,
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

    final fallback = _buildFallbackMatrix(bytes);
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

  bool _looksLikeWav(Uint8List bytes) {
    if (bytes.length < 12) return false;
    return String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' && String.fromCharCodes(bytes.sublist(8, 12)) == 'WAVE';
  }

  _WavData? _decodeWav(Uint8List bytes) {
    int offset = 12;
    int? audioFormat;
    int? channels;
    int? sampleRate;
    int? bitsPerSample;
    int dataOffset = -1;
    int dataSize = 0;

    while (offset + 8 <= bytes.length) {
      final chunkId = String.fromCharCodes(bytes.sublist(offset, offset + 4));
      final chunkSize = _readUint32(bytes, offset + 4);
      final chunkDataOffset = offset + 8;
      if (chunkId == 'fmt ') {
        audioFormat = _readUint16(bytes, chunkDataOffset);
        channels = _readUint16(bytes, chunkDataOffset + 2);
        sampleRate = _readUint32(bytes, chunkDataOffset + 4);
        bitsPerSample = _readUint16(bytes, chunkDataOffset + 14);
      } else if (chunkId == 'data') {
        dataOffset = chunkDataOffset;
        dataSize = min(chunkSize, bytes.length - chunkDataOffset);
        break;
      }
      offset = chunkDataOffset + chunkSize + (chunkSize.isOdd ? 1 : 0);
    }

    if (audioFormat != 1 || channels == null || sampleRate == null || bitsPerSample == null || dataOffset < 0) {
      return null;
    }

    final channelSamples = _decodePcmSamples(bytes, dataOffset, dataSize, channels, bitsPerSample);
    if (channelSamples.isEmpty) return null;

    return _WavData(channels: channelSamples, sampleRate: sampleRate);
  }

  List<List<double>> _decodePcmSamples(Uint8List bytes, int offset, int size, int channels, int bitsPerSample) {
    final samplesByChannel = List.generate(channels, (_) => <double>[]);
    final end = offset + size;

    if (bitsPerSample == 16) {
      for (int i = offset; i + (2 * channels) - 1 < end; i += 2 * channels) {
        for (int channel = 0; channel < channels; channel++) {
          final sampleOffset = i + channel * 2;
          final sample = _readInt16(bytes, sampleOffset) / 32768.0;
          samplesByChannel[channel].add(sample.clamp(-1.0, 1.0));
        }
      }
    } else if (bitsPerSample == 24) {
      for (int i = offset; i + (3 * channels) - 1 < end; i += 3 * channels) {
        for (int channel = 0; channel < channels; channel++) {
          final sampleOffset = i + channel * 3;
          final sample = _readInt24(bytes, sampleOffset) / 8388608.0;
          samplesByChannel[channel].add(sample.clamp(-1.0, 1.0));
        }
      }
    } else if (bitsPerSample == 32) {
      for (int i = offset; i + (4 * channels) - 1 < end; i += 4 * channels) {
        for (int channel = 0; channel < channels; channel++) {
          final sampleOffset = i + channel * 4;
          final sample = _readInt32(bytes, sampleOffset) / 2147483648.0;
          samplesByChannel[channel].add(sample.clamp(-1.0, 1.0));
        }
      }
    }

    return samplesByChannel.where((samples) => samples.isNotEmpty).toList();
  }

  Future<List<List<double>>> _buildFrequencyMatrixAsync(List<double> samples, int sampleRate) async {
    return compute(
      _buildFrequencyMatrixInIsolate,
      <String, dynamic>{'samples': samples, 'sampleRate': sampleRate},
    );
  }

  List<List<double>> _buildFallbackMatrix(Uint8List bytes) {
    const width = 128;
    const height = 96;
    final matrix = List.generate(height, (_) => List.filled(width, 0.0));

    for (int x = 0; x < width; x++) {
      final offset = ((bytes.length / width) * x).floor();
      for (int y = 0; y < height; y++) {
        final idx = min(bytes.length - 1, offset + y * 7);
        final value = bytes[idx] / 255.0;
        matrix[height - y - 1][x] = pow(value, 1.7).toDouble();
      }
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
        return 'Resultado intermedio: extensión estimada hasta $cutoffText. Conviene validar con más material de referencia.';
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
      summary: 'No se observa un patrón concluyente; la autenticidad requiere comparación con otras ediciones.',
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

  int _readInt16(Uint8List bytes, int offset) {
    final value = _readUint16(bytes, offset);
    return value >= 0x8000 ? value - 0x10000 : value;
  }

  int _readInt24(Uint8List bytes, int offset) {
    final value = bytes[offset] | (bytes[offset + 1] << 8) | (bytes[offset + 2] << 16);
    return value & 0x800000 != 0 ? value - 0x1000000 : value;
  }

  int _readInt32(Uint8List bytes, int offset) {
    final value = _readUint32(bytes, offset);
    return value & 0x80000000 != 0 ? value - 0x100000000 : value;
  }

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

class _WavData {
  const _WavData({required this.channels, required this.sampleRate});

  final List<List<double>> channels;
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

List<List<double>> _buildFrequencyMatrixInIsolate(Map<String, dynamic> payload) {
  final samples = (payload['samples'] as List).cast<double>();
  final sampleRate = payload['sampleRate'] as int;

  const timeColumns = 220;
  const windowSize = 512;
  const freqRows = 128;
  const upperRangeDb = 0.0;
  const lowerRangeDb = -120.0;

  final matrix = List.generate(freqRows, (_) => List.filled(timeColumns, 0.0));
  final trimmed = samples.length > sampleRate * 90 ? samples.sublist(0, sampleRate * 90) : samples;
  final safeSamples = trimmed.length < windowSize ? [...trimmed, ...List.filled(windowSize - trimmed.length, 0.0)] : trimmed;
  final hop = max(1, (safeSamples.length / timeColumns).floor());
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

  for (int column = 0; column < timeColumns; column++) {
    final center = min(safeSamples.length - 1, column * hop + windowSize ~/ 2);
    final start = max(0, center - windowSize ~/ 2);
    final window = List<double>.filled(windowSize, 0.0);

    for (int i = 0; i < windowSize; i++) {
      final sampleIndex = start + i;
      if (sampleIndex < safeSamples.length) {
        final windowFactor = 0.54 - 0.46 * cos((2 * pi * i) / (windowSize - 1));
        window[i] = safeSamples[sampleIndex] * windowFactor;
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

  return matrix;
}
