import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:losslesso/core/theme/theme_provider.dart';
import 'package:losslesso/features/fidelity_analysis/domain/fidelity_analysis.dart';
import 'package:losslesso/features/spectrogram/domain/fft_engine.dart';
import 'package:losslesso/features/spectrogram/domain/spectrogram_service.dart';
import 'package:losslesso/features/spectrogram/presentation/spectrogram_colormap.dart';

void main() {
  group('FftEngine', () {
    test('detects exact peak bin and ~0 dBFS level for 1 kHz, 10 kHz, and 20 kHz sines', () {
      const sampleRate = 48000;
      const n = 2048;
      final fft = FftEngine.forSize(n, windowType: FftWindowType.blackmanHarris);
      final real = Float64List(n);
      final imag = Float64List(n);
      final outDb = Float64List(n ~/ 2 + 1);

      for (final freqHz in [1000.0, 10000.0, 20000.0]) {
        final samples = Float64List(n);
        for (int i = 0; i < n; i++) {
          samples[i] = math.sin(2.0 * math.pi * freqHz * i / sampleRate);
        }
        fft.computeMagnitudeDb(samples, real, imag, outDb);

        int peakBin = 0;
        double peakDb = -999.0;
        for (int b = 0; b < outDb.length; b++) {
          if (outDb[b] > peakDb) {
            peakDb = outDb[b];
            peakBin = b;
          }
        }
        final measuredHz = peakBin * (sampleRate / n);
        expect((measuredHz - freqHz).abs(), lessThan(40.0));
        expect(peakDb, greaterThan(-1.5));
        expect(peakDb, lessThanOrEqualTo(0.1));
      }
    });
  });

  group('SpectrogramService WAV DSP & Zoom Re-FFT', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('losslesso_dsp_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    File writeSyntheticWav({
      required String name,
      required int sampleRate,
      required double durationSec,
      required List<double> freqsHz,
    }) {
      final totalFrames = (sampleRate * durationSec).round();
      final dataSize = totalFrames * 2; // mono 16-bit
      final bytes = ByteData(44 + dataSize);

      // RIFF header
      bytes.setUint8(0, 0x52);
      bytes.setUint8(1, 0x49);
      bytes.setUint8(2, 0x46);
      bytes.setUint8(3, 0x46);
      bytes.setUint32(4, 36 + dataSize, Endian.little);
      bytes.setUint8(8, 0x57);
      bytes.setUint8(9, 0x41);
      bytes.setUint8(10, 0x56);
      bytes.setUint8(11, 0x45);

      // fmt chunk
      bytes.setUint8(12, 0x66);
      bytes.setUint8(13, 0x6D);
      bytes.setUint8(14, 0x74);
      bytes.setUint8(15, 0x20);
      bytes.setUint32(16, 16, Endian.little);
      bytes.setUint16(20, 1, Endian.little); // PCM
      bytes.setUint16(22, 1, Endian.little); // mono
      bytes.setUint32(24, sampleRate, Endian.little);
      bytes.setUint32(28, sampleRate * 2, Endian.little);
      bytes.setUint16(32, 2, Endian.little);
      bytes.setUint16(34, 16, Endian.little);

      // data chunk
      bytes.setUint8(36, 0x64);
      bytes.setUint8(37, 0x61);
      bytes.setUint8(38, 0x74);
      bytes.setUint8(39, 0x61);
      bytes.setUint32(40, dataSize, Endian.little);

      final amp = 0.7 / freqsHz.length;
      for (int i = 0; i < totalFrames; i++) {
        double v = 0.0;
        for (final f in freqsHz) {
          v += amp * math.sin(2.0 * math.pi * f * i / sampleRate);
        }
        final pcm = (v.clamp(-1.0, 1.0) * 32767.0).round();
        bytes.setInt16(44 + i * 2, pcm, Endian.little);
      }

      final file = File('${tempDir.path}/$name');
      file.writeAsBytesSync(bytes.buffer.asUint8List(), flush: true);
      return file;
    }

    test('computes exact Nyquist frequency (sampleRate / 2) for 44.1kHz and 96kHz', () async {
      final service = SpectrogramService();
      final wav44 = writeSyntheticWav(name: '44k.wav', sampleRate: 44100, durationSec: 0.4, freqsHz: [1000, 19500]);
      final wav96 = writeSyntheticWav(name: '96k.wav', sampleRate: 96000, durationSec: 0.4, freqsHz: [1000, 38000]);

      final res44 = await service.generateMatrix(wav44.path, timeColumns: 48, freqRows: 128);
      final res96 = await service.generateMatrix(wav96.path, timeColumns: 48, freqRows: 128);

      expect(res44.isRealFrequency, isTrue);
      expect(res44.maxFrequencyHz, equals(22050));
      expect(res96.isRealFrequency, isTrue);
      expect(res96.maxFrequencyHz, equals(48000));
      expect(res96.autoVerdict, equals(AuthenticityVerdict.real));
    });

    test('detects early low-pass cutoff (fake/upsample) vs full-band real WAV', () async {
      final service = SpectrogramService();
      final fakeWav = writeSyntheticWav(
        name: 'fake_15k.wav',
        sampleRate: 48000,
        durationSec: 0.5,
        freqsHz: [440, 2000, 8000, 15000],
      );
      final realWav = writeSyntheticWav(
        name: 'real_22k.wav',
        sampleRate: 48000,
        durationSec: 0.5,
        freqsHz: [440, 2000, 12000, 22000],
      );

      final fakeRes = await service.generateMatrix(fakeWav.path, timeColumns: 64, freqRows: 128);
      final realRes = await service.generateMatrix(realWav.path, timeColumns: 64, freqRows: 128);

      expect(fakeRes.estimatedCutoffHz, lessThan(17500));
      expect(fakeRes.autoVerdict, equals(AuthenticityVerdict.fake));
      expect(realRes.estimatedCutoffHz, greaterThan(20500));
      expect(realRes.autoVerdict, equals(AuthenticityVerdict.real));
    });

    test('on-demand HD region Re-FFT centers 10 kHz tone inside zoomed 8-12 kHz window', () async {
      final service = SpectrogramService();
      final wav = writeSyntheticWav(
        name: 'tone10k.wav',
        sampleRate: 48000,
        durationSec: 0.6,
        freqsHz: [10000],
      );

      // 8 kHz .. 12 kHz normalized against 24 kHz Nyquist => [8/24, 12/24] = [0.3333, 0.5]
      final region = await service.generateRegionMatrix(
        filePath: wav.path,
        timeStartNorm: 0.1,
        timeEndNorm: 0.9,
        freqStartNorm: 8000 / 24000,
        freqEndNorm: 12000 / 24000,
        targetCols: 64,
        targetRows: 128,
        windowSize: 4096,
      );

      expect(region, isNotNull);
      expect(region!.minFrequencyHz, closeTo(8000, 10));
      expect(region.maxFrequencyHz, closeTo(12000, 10));

      // Find peak row at middle column
      int peakRow = 0;
      double peakNorm = -1;
      for (int r = 0; r < region.rows; r++) {
        final v = region.normalizedAt(r, 32);
        if (v > peakNorm) {
          peakNorm = v;
          peakRow = r;
        }
      }
      // 10 kHz is exact midpoint of [8 kHz..12 kHz], so peakRow should be near rows / 2 (~64)
      expect((peakRow - 64).abs(), lessThan(5));
    });
  });

  group('Enum key serialization safety (no .name)', () {
    test('roundtrips FidelityLabel, AuthenticityVerdict, AppThemeType, SpectrogramColormap', () {
      for (final label in FidelityLabel.values) {
        expect(FidelityLabel.fromKey(label.key), equals(label));
      }
      for (final v in AuthenticityVerdict.values) {
        expect(AuthenticityVerdict.fromKey(v.key), equals(v));
      }
      for (final t in AppThemeType.values) {
        expect(AppThemeType.fromKey(t.key), equals(t));
      }
      for (final c in SpectrogramColormap.values) {
        expect(SpectrogramColormap.fromKey(c.key), equals(c));
      }
    });
  });
}
