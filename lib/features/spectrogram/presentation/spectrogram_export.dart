import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../domain/spectrogram_service.dart';
import 'spectrogram_colormap.dart';

class SpectrogramPngExporter {
  /// Renders a crisp high-resolution vector+heatmap PNG (default 2400x1200) for sharing/export.
  static Future<Uint8List> renderPngBytes({
    required SpectrogramResult result,
    required int channelMode,
    required SpectrogramColormap colormap,
    required double minDb,
    required bool logFreqScale,
    required String streamHeader,
    int width = 2400,
    int height = 1200,
  }) async {
    final channels = result.channelMatrices;
    if (channels.isEmpty) return Uint8List(0);

    final primary = channelMode == 1 && channels.length > 1
        ? result.channelMatrix(1)
        : result.channelMatrix(0);
    final secondary =
        (channelMode < 0 && channels.length > 1) ? result.channelMatrix(1) : null;

    final texture = await SpectrogramColorEngine.buildImage(
      matrix: primary,
      secondary: secondary,
      colormap: colormap,
      minDb: minDb,
      logFreqScale: logFreqScale,
    );

    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final w = width.toDouble();
      final h = height.toDouble();

      const leftPad = 120.0;
      const rightPad = 152.0;
      const topPad = 64.0;
      const bottomPad = 64.0;
      final plotW = w - leftPad - rightPad;
      final plotH = h - topPad - bottomPad;

      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFF04060A));
      canvas.save();
      canvas.translate(leftPad, topPad);

      final plotRect = Rect.fromLTWH(0, 0, plotW, plotH);
      canvas.drawRect(plotRect, Paint()..color = Colors.black);
      canvas.drawImageRect(
        texture,
        Rect.fromLTWH(0, 0, texture.width.toDouble(), texture.height.toDouble()),
        plotRect,
        Paint()..filterQuality = FilterQuality.low,
      );

      final tickPaint = Paint()
        ..color = Colors.white60
        ..strokeWidth = 1.4;

      final maxHz = result.maxFrequencyHz;
      int step = 2000;
      if (maxHz >= 44000) step = 5000;
      if (maxHz >= 88000) step = 10000;
      final freqTicks = <int>[];
      for (int hz = 0; hz <= maxHz; hz += step) {
        freqTicks.add(hz);
      }
      if (freqTicks.isEmpty || (maxHz - freqTicks.last) >= (step * 0.45)) {
        freqTicks.add(maxHz);
      }

      const labelStyle = TextStyle(color: Colors.white70, fontSize: 22, fontWeight: FontWeight.w500);
      for (final hz in freqTicks) {
        final y = plotH - (hz / maxHz) * plotH;
        canvas.drawLine(Offset(-8, y), Offset(0, y), tickPaint);
        final label = hz >= 1000
            ? (hz % 1000 == 0 ? '${hz ~/ 1000} kHz' : '${(hz / 1000).toStringAsFixed(1)} kHz')
            : '$hz Hz';
        _drawLabel(canvas, Offset(-14, y - 12), label, labelStyle, alignRight: true);
      }

      const timeTicks = 10;
      for (int i = 0; i <= timeTicks; i++) {
        final x = plotW * (i / timeTicks);
        canvas.drawLine(Offset(x, plotH), Offset(x, plotH + 8), tickPaint);
        final sec = (result.durationSeconds * (i / timeTicks)).round();
        final m = sec ~/ 60;
        final s = sec % 60;
        _drawLabel(canvas, Offset(x, plotH + 14), '$m:${s.toString().padLeft(2, '0')}', labelStyle, center: true);
      }

      canvas.drawRect(
        plotRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = Colors.white38,
      );

      _drawLabel(
        canvas,
        Offset(plotW / 2, -44),
        streamHeader,
        const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
        center: true,
      );

      // dB Scale bar
      const barX = 20.0;
      const barW = 24.0;
      final barRect = Rect.fromLTWH(plotW + barX, 0, barW, plotH);
      final gradient = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: SpectrogramColorEngine.gradientColors(colormap),
      );
      canvas.drawRect(barRect, Paint()..shader = gradient.createShader(barRect));
      canvas.drawRect(
        barRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Colors.white38,
      );

      final minDbInt = minDb.round();
      for (int db = 0; db >= minDbInt; db -= 10) {
        final t = (db - minDbInt) / (0 - minDbInt);
        final y = plotH - t * plotH;
        _drawLabel(canvas, Offset(plotW + barX + barW + 10, y - 12), '$db dB', labelStyle);
      }

      canvas.restore();
      final picture = recorder.endRecording();
      final outImg = await picture.toImage(width, height);
      try {
        final byteData = await outImg.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) return Uint8List(0);
        return byteData.buffer.asUint8List();
      } finally {
        outImg.dispose();
        picture.dispose();
      }
    } finally {
      texture.dispose();
    }
  }

  static void _drawLabel(
    Canvas canvas,
    Offset offset,
    String text,
    TextStyle style, {
    bool alignRight = false,
    bool center = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = center
        ? offset.dx - tp.width / 2
        : (alignRight ? offset.dx - tp.width : offset.dx);
    tp.paint(canvas, Offset(dx, offset.dy));
  }
}
