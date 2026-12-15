import 'dart:math' as math;
import 'dart:typed_data';

enum FftWindowType {
  hann('hann'),
  blackmanHarris('blackmanHarris');

  const FftWindowType(this.key);
  final String key;

  static FftWindowType fromKey(String? value) {
    for (final w in FftWindowType.values) {
      if (w.key == value) return w;
    }
    return FftWindowType.blackmanHarris;
  }
}

/// Fast in-place Radix-2 Cooley-Tukey FFT with cached bit-reversal and twiddle tables.
class FftEngine {
  FftEngine._(this.size, this.windowType)
      : assert(size >= 2 && (size & (size - 1)) == 0, 'FFT size must be a power of 2'),
        _bitRev = _buildBitReversal(size),
        _cosTwiddle = _buildCosTwiddle(size),
        _sinTwiddle = _buildSinTwiddle(size),
        _window = _buildWindow(size, windowType) {
    var sum = 0.0;
    for (int i = 0; i < size; i++) {
      sum += _window[i];
    }
    _coherentGainHalf = sum > 0 ? sum * 0.5 : size * 0.5;
    _coherentGainFull = sum > 0 ? sum : size.toDouble();
  }

  static final Map<String, FftEngine> _cache = <String, FftEngine>{};

  factory FftEngine.forSize(int size, {FftWindowType windowType = FftWindowType.blackmanHarris}) {
    final key = '$size:${windowType.key}';
    return _cache.putIfAbsent(key, () => FftEngine._(size, windowType));
  }

  final int size;
  final FftWindowType windowType;
  final Int32List _bitRev;
  final Float64List _cosTwiddle;
  final Float64List _sinTwiddle;
  final Float64List _window;
  late final double _coherentGainHalf;
  late final double _coherentGainFull;

  static Int32List _buildBitReversal(int n) {
    final bits = (math.log(n) / math.ln2).round();
    final table = Int32List(n);
    for (int i = 0; i < n; i++) {
      int rev = 0;
      int x = i;
      for (int b = 0; b < bits; b++) {
        rev = (rev << 1) | (x & 1);
        x >>= 1;
      }
      table[i] = rev;
    }
    return table;
  }

  static Float64List _buildCosTwiddle(int n) {
    final half = n ~/ 2;
    final cosT = Float64List(half);
    for (int k = 0; k < half; k++) {
      cosT[k] = math.cos(-2.0 * math.pi * k / n);
    }
    return cosT;
  }

  static Float64List _buildSinTwiddle(int n) {
    final half = n ~/ 2;
    final sinT = Float64List(half);
    for (int k = 0; k < half; k++) {
      sinT[k] = math.sin(-2.0 * math.pi * k / n);
    }
    return sinT;
  }

  static Float64List _buildWindow(int n, FftWindowType type) {
    final w = Float64List(n);
    final denom = n > 1 ? (n - 1) : 1;
    if (type == FftWindowType.hann) {
      for (int i = 0; i < n; i++) {
        w[i] = 0.5 * (1.0 - math.cos((2.0 * math.pi * i) / denom));
      }
      return w;
    }
    // 4-term Blackman-Harris window (high sidelobe rejection > 92 dB, ideal for audio spectrograms)
    const a0 = 0.35875;
    const a1 = 0.48829;
    const a2 = 0.14128;
    const a3 = 0.01168;
    for (int i = 0; i < n; i++) {
      final phi = (2.0 * math.pi * i) / denom;
      w[i] = a0 - a1 * math.cos(phi) + a2 * math.cos(2.0 * phi) - a3 * math.cos(3.0 * phi);
    }
    return w;
  }

  /// Applies the window to [samples] (length <= [size]) into [real], zeroes [imag],
  /// runs the in-place Radix-2 FFT, and writes power in dB [-120..0] into [outDb] (length size ~/ 2 + 1).
  void computeMagnitudeDb(
    Float64List samples,
    Float64List real,
    Float64List imag,
    Float64List outDb, {
    double minDb = -120.0,
    double maxDb = 0.0,
  }) {
    final len = samples.length < size ? samples.length : size;
    for (int i = 0; i < size; i++) {
      final rev = _bitRev[i];
      if (rev < len) {
        real[i] = samples[rev] * _window[rev];
      } else {
        real[i] = 0.0;
      }
      imag[i] = 0.0;
    }

    fftInPlace(real, imag);

    final half = size ~/ 2;
    final normHalfSq = _coherentGainHalf * _coherentGainHalf;
    final normFullSq = _coherentGainFull * _coherentGainFull;
    const eps = 1e-14;
    final ln10Inv10 = 10.0 / math.ln10;

    // Bin 0 (DC)
    final p0 = ((real[0] * real[0]) + (imag[0] * imag[0])) / normFullSq;
    outDb[0] = (ln10Inv10 * math.log(p0 > eps ? p0 : eps)).clamp(minDb, maxDb);

    // Bins 1 .. N/2
    for (int k = 1; k <= half; k++) {
      final r = real[k];
      final im = imag[k];
      final norm = k == half ? normFullSq : normHalfSq;
      final power = ((r * r) + (im * im)) / norm;
      final db = ln10Inv10 * math.log(power > eps ? power : eps);
      outDb[k] = db < minDb ? minDb : (db > maxDb ? maxDb : db);
    }
  }

  /// Windows [samples], runs Radix-2 FFT, and adds normalized linear power into [powerAccum] (length size ~/ 2 + 1).
  /// Uses full-window energy normalization (`_coherentGainFull^2`, matching two-sided STFT / Spek tonal balance).
  void accumulatePowerLinear(
    Float64List samples,
    Float64List real,
    Float64List imag,
    Float64List powerAccum,
  ) {
    final len = samples.length < size ? samples.length : size;
    for (int i = 0; i < size; i++) {
      final rev = _bitRev[i];
      if (rev < len) {
        real[i] = samples[rev] * _window[rev];
      } else {
        real[i] = 0.0;
      }
      imag[i] = 0.0;
    }

    fftInPlace(real, imag);

    final half = size ~/ 2;
    final normFullSq = _coherentGainFull * _coherentGainFull;
    for (int k = 0; k <= half; k++) {
      final r = real[k];
      final im = imag[k];
      powerAccum[k] += ((r * r) + (im * im)) / normFullSq;
    }
  }

  /// In-place Radix-2 Cooley-Tukey FFT on bit-reversed input arrays [real] and [imag] of length [size].
  void fftInPlace(Float64List real, Float64List imag) {
    for (int stageSize = 2; stageSize <= size; stageSize <<= 1) {
      final halfStage = stageSize >> 1;
      final twiddleStep = size ~/ stageSize;

      for (int groupStart = 0; groupStart < size; groupStart += stageSize) {
        int twiddleIdx = 0;
        for (int pair = 0; pair < halfStage; pair++) {
          final evenIdx = groupStart + pair;
          final oddIdx = evenIdx + halfStage;

          final cosW = _cosTwiddle[twiddleIdx];
          final sinW = _sinTwiddle[twiddleIdx];

          final oddR = real[oddIdx];
          final oddI = imag[oddIdx];

          final tReal = oddR * cosW - oddI * sinW;
          final tImag = oddR * sinW + oddI * cosW;

          final evenR = real[evenIdx];
          final evenI = imag[evenIdx];

          real[evenIdx] = evenR + tReal;
          imag[evenIdx] = evenI + tImag;
          real[oddIdx] = evenR - tReal;
          imag[oddIdx] = evenI - tImag;

          twiddleIdx += twiddleStep;
        }
      }
    }
  }

  /// Convenience method for direct (non-bit-reversed) input arrays.
  void transform(Float64List real, Float64List imag) {
    final tmpR = Float64List(size);
    final tmpI = Float64List(size);
    for (int i = 0; i < size; i++) {
      final rev = _bitRev[i];
      tmpR[i] = real[rev];
      tmpI[i] = imag[rev];
    }
    real.setAll(0, tmpR);
    imag.setAll(0, tmpI);
    fftInPlace(real, imag);
  }
}
