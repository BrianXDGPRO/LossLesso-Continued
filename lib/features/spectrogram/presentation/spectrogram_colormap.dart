import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import '../domain/spectrogram_service.dart';

enum SpectrogramColormap {
  spekPro('spekPro', 'Clásico (Spek)'),
  inferno('inferno', 'Térmico'),
  magma('magma', 'Violeta'),
  viridis('viridis', 'Esmeralda');

  const SpectrogramColormap(this.key, this.label);
  final String key;
  final String label;

  static SpectrogramColormap fromKey(String? value) {
    for (final c in SpectrogramColormap.values) {
      if (c.key == value) return c;
    }
    return SpectrogramColormap.spekPro;
  }

  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case SpectrogramColormap.spekPro:
        return l10n.paletteClassicSpek;
      case SpectrogramColormap.inferno:
        return l10n.paletteThermal;
      case SpectrogramColormap.magma:
        return l10n.paletteViolet;
      case SpectrogramColormap.viridis:
        return l10n.paletteEmerald;
    }
  }
}

class SpectrogramColorEngine {
  static final Map<String, Uint8List> _lutCache = <String, Uint8List>{};

  static List<Color> gradientColors(SpectrogramColormap map) {
    switch (map) {
      case SpectrogramColormap.spekPro:
        return const [
          Color(0xFF000000), // -120 dB: pure black
          Color(0xFF02022E), // -110 dB: midnight navy
          Color(0xFF0A085C), // -100 dB: deep blue
          Color(0xFF200A82), // -90 dB: royal indigo
          Color(0xFF42088C), // -80 dB: deep violet
          Color(0xFF6D0C8A), // -70 dB: rich purple
          Color(0xFF9B1478), // -60 dB: magenta-purple
          Color(0xFFC61C4F), // -50 dB: crimson-magenta
          Color(0xFFE42B18), // -40 dB: vivid red
          Color(0xFFF77400), // -30 dB: orange
          Color(0xFFFFCA00), // -20 dB: golden yellow
          Color(0xFFFFF590), // -10 dB: pale yellow
          Color(0xFFFFFFFF), // 0 dB: pure white
        ];
      case SpectrogramColormap.inferno:
        return const [
          Color(0xFF000004),
          Color(0xFF1B0C41),
          Color(0xFF4A0C6B),
          Color(0xFF781C6D),
          Color(0xFFA52C60),
          Color(0xFFCF4446),
          Color(0xFFED6925),
          Color(0xFFFB9B06),
          Color(0xFFF7D13D),
          Color(0xFFFCFFA4),
        ];
      case SpectrogramColormap.magma:
        return const [
          Color(0xFF000004),
          Color(0xFF180F3D),
          Color(0xFF440F76),
          Color(0xFF721F81),
          Color(0xFF9E2F7F),
          Color(0xFFCD4071),
          Color(0xFFF1605D),
          Color(0xFFFD9668),
          Color(0xFFFECA8D),
          Color(0xFFFCFDBF),
        ];
      case SpectrogramColormap.viridis:
        return const [
          Color(0xFF05070B),
          Color(0xFF440154),
          Color(0xFF482878),
          Color(0xFF3E4989),
          Color(0xFF31688E),
          Color(0xFF26828E),
          Color(0xFF1F9E89),
          Color(0xFF35B779),
          Color(0xFF6ECE58),
          Color(0xFFB5DE2B),
          Color(0xFFFDE725),
        ];
    }
  }

  static Uint8List lutFor(SpectrogramColormap map) {
    return _lutCache.putIfAbsent(map.key, () => _buildLut(gradientColors(map)));
  }

  static Uint8List _buildLut(List<Color> stops) {
    final lut = Uint8List(256 * 4);
    final segments = stops.length - 1;
    for (int i = 0; i < 256; i++) {
      final t = i / 255.0;
      final scaled = t * segments;
      final idx = scaled.floor().clamp(0, segments - 1);
      final localT = scaled - idx;
      final c0 = stops[idx];
      final c1 = stops[idx + 1];

      final r = ((c0.r + (c1.r - c0.r) * localT) * 255.0).round().clamp(0, 255);
      final g = ((c0.g + (c1.g - c0.g) * localT) * 255.0).round().clamp(0, 255);
      final b = ((c0.b + (c1.b - c0.b) * localT) * 255.0).round().clamp(0, 255);

      final base = i * 4;
      lut[base] = r;
      lut[base + 1] = g;
      lut[base + 2] = b;
      lut[base + 3] = 255;
    }
    return lut;
  }

  /// Converts a quantized spectrogram matrix (or stereo mix when [secondary] != null)
  /// directly into a GPU [ui.Image] in ~5-10ms using [ui.decodeImageFromPixels].
  static Future<ui.Image> buildImage({
    required SpectrogramMatrix matrix,
    SpectrogramMatrix? secondary,
    required SpectrogramColormap colormap,
    double minDb = -120.0,
    bool logFreqScale = false,
  }) {
    final rows = matrix.rows;
    final cols = matrix.cols;
    final primaryBytes = matrix.bytes;
    final secondaryBytes = secondary?.bytes;
    final lut = lutFor(colormap);
    final rgba = Uint8List(rows * cols * 4);

    // Remap byte [0..255] (which encodes -120..0 dB) into [minDb..0 dB]
    final minByte = (((minDb + 120.0) / 120.0) * 255.0).clamp(0.0, 250.0);
    final spanByte = math.max(1.0, 255.0 - minByte);

    // Precompute source row mapping for linear vs logarithmic frequency axis
    final srcRowMap = Int32List(rows);
    final fMinHz = math.max(20.0, matrix.minFrequencyHz.toDouble());
    final fMaxHz = math.max(fMinHz + 1.0, matrix.maxFrequencyHz.toDouble());
    final linSpanHz = math.max(1.0, (matrix.maxFrequencyHz - matrix.minFrequencyHz).toDouble());

    for (int destRow = 0; destRow < rows; destRow++) {
      // destRow 0 = top (maxFreq), destRow rows-1 = bottom (minFreq)
      final yNormFromBottom = 1.0 - (destRow / math.max(1, rows - 1));
      int srcRow;
      if (logFreqScale && matrix.maxFrequencyHz > 20) {
        final freqHz = fMinHz * math.pow(fMaxHz / fMinHz, yNormFromBottom);
        final linNorm = ((freqHz - matrix.minFrequencyHz) / linSpanHz).clamp(0.0, 1.0);
        srcRow = ((1.0 - linNorm) * (rows - 1)).round().clamp(0, rows - 1);
      } else {
        srcRow = destRow;
      }
      srcRowMap[destRow] = srcRow;
    }

    for (int destRow = 0; destRow < rows; destRow++) {
      final srcRowOffset = srcRowMap[destRow] * cols;
      final destRowOffset = destRow * cols;
      for (int col = 0; col < cols; col++) {
        int val = primaryBytes[srcRowOffset + col];
        if (secondaryBytes != null) {
          final v2 = secondaryBytes[srcRowOffset + col];
          if (v2 > val) val = v2;
        }
        final remapped = (((val - minByte) / spanByte) * 255.0).round().clamp(0, 255);
        final lutIdx = remapped * 4;
        final pxIdx = (destRowOffset + col) * 4;
        rgba[pxIdx] = lut[lutIdx];
        rgba[pxIdx + 1] = lut[lutIdx + 1];
        rgba[pxIdx + 2] = lut[lutIdx + 2];
        rgba[pxIdx + 3] = 255;
      }
    }

    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      cols,
      rows,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }
}
