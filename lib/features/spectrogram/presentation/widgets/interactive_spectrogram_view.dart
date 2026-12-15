import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../domain/fft_engine.dart';
import '../../domain/spectrogram_service.dart';
import '../spectrogram_colormap.dart';

/// Vector-crisp interactive spectrogram viewer.
///
/// - Axes, ticks, gridlines, stream header, cutoff marker, dB scale bar, and crosshair
///   are ALWAYS rendered as resolution-independent vector graphics pinned to screen edges.
/// - Pinch/double-tap zoom (1x..16x) and panning map a normalized viewport rect over
///   the spectrogram texture, and optionally trigger an on-demand HD Re-FFT region refresh
///   so even the spectrogram heatmap itself gains true FFT resolution when zoomed in.
class InteractiveSpectrogramView extends StatefulWidget {
  const InteractiveSpectrogramView({
    super.key,
    required this.result,
    required this.channelMode,
    required this.colormap,
    required this.minDb,
    required this.logFreqScale,
    required this.streamHeader,
    this.sourceFilePath,
    this.interactive = true,
    this.crosshairEnabled = false,
    this.showCutoffLine = true,
    this.cutoffPrefix = 'Cutoff ~',
    this.windowType = FftWindowType.hann,
    this.showPlaybackLine = false,
    this.playbackPositionListenable,
    this.playbackDurationSeconds,
    this.onTapPreview,
    this.onZoomChanged,
  });

  final SpectrogramResult result;

  /// 0 = Channel 1 (L), 1 = Channel 2 (R), -1 = L+R combined
  final int channelMode;
  final SpectrogramColormap colormap;
  final double minDb;
  final bool logFreqScale;
  final String streamHeader;
  final String? sourceFilePath;
  final bool interactive;
  final bool crosshairEnabled;
  final bool showCutoffLine;
  final String cutoffPrefix;
  final FftWindowType windowType;
  final bool showPlaybackLine;
  final ValueListenable<Duration>? playbackPositionListenable;
  final double? playbackDurationSeconds;
  final VoidCallback? onTapPreview;
  final ValueChanged<double>? onZoomChanged;

  @override
  State<InteractiveSpectrogramView> createState() => InteractiveSpectrogramViewState();
}

class InteractiveSpectrogramViewState extends State<InteractiveSpectrogramView> {
  ui.Image? _baseImage;
  ui.Image? _hdRegionImage;
  Rect? _hdRegionNorm; // Normalized [t0..t1] x [fBottom..fTop] in [0..1]
  SpectrogramMatrix? _hdRegionMatrix;

  // Normalized viewport inside [0..1] x [0..1]:
  // left = tStart, right = tEnd, top = freqLowNorm (0..1), bottom = freqHighNorm (0..1)
  // To keep things intuitive: _tStart/_tEnd in [0..1], _fStart/_fEnd in [0..1] where 0 = 0 Hz, 1 = Nyquist.
  double _tStart = 0.0;
  double _tEnd = 1.0;
  double _fStart = 0.0;
  double _fEnd = 1.0;

  double _gestureStartTStart = 0.0;
  double _gestureStartTEnd = 1.0;
  double _gestureStartFStart = 0.0;
  double _gestureStartFEnd = 1.0;
  Offset? _gestureStartFocalNorm;

  Offset? _crosshairNorm; // (tNorm, fNorm) inside [0..1] x [0..1]
  Offset? _lastTapDownLocal;

  bool _isRefiningHd = false;
  Timer? _hdDebounce;
  int _buildToken = 0;
  int _hdToken = 0;

  double get currentZoom {
    final tZoom = 1.0 / math.max(0.001, _tEnd - _tStart);
    final fZoom = 1.0 / math.max(0.001, _fEnd - _fStart);
    return math.max(tZoom, fZoom);
  }

  @override
  void initState() {
    super.initState();
    _rebuildBaseImage();
  }

  @override
  void didUpdateWidget(covariant InteractiveSpectrogramView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result ||
        oldWidget.channelMode != widget.channelMode ||
        oldWidget.colormap != widget.colormap ||
        oldWidget.minDb != widget.minDb ||
        oldWidget.logFreqScale != widget.logFreqScale) {
      _clearHdRegion();
      _rebuildBaseImage();
    }
    if (!widget.crosshairEnabled && _crosshairNorm != null) {
      _crosshairNorm = null;
    }
  }

  @override
  void dispose() {
    _hdDebounce?.cancel();
    _baseImage?.dispose();
    _hdRegionImage?.dispose();
    super.dispose();
  }

  void resetZoom() {
    _hdDebounce?.cancel();
    setState(() {
      _tStart = 0.0;
      _tEnd = 1.0;
      _fStart = 0.0;
      _fEnd = 1.0;
      _clearHdRegion();
    });
    widget.onZoomChanged?.call(1.0);
  }

  void zoomBy(double factor) {
    final tCenter = (_tStart + _tEnd) * 0.5;
    final fCenter = (_fStart + _fEnd) * 0.5;
    _applyZoomAround(factor, tCenter, fCenter);
  }

  Future<void> triggerHdRefinement() async {
    final path = widget.sourceFilePath;
    if (path == null || path.isEmpty || !widget.result.isRealFrequency) return;
    if (currentZoom < 1.8) return;

    final token = ++_hdToken;
    if (mounted) {
      setState(() => _isRefiningHd = true);
    }

    try {
      final service = SpectrogramService();
      final reqTStart = _tStart;
      final reqTEnd = _tEnd;
      final reqFStart = _fStart;
      final reqFEnd = _fEnd;

      final maxHz = math.max(1.0, widget.result.maxFrequencyHz.toDouble());
      final linFStart = (_axisNormToHz(reqFStart, maxHz) / maxHz).clamp(0.0, 0.99);
      final linFEnd = (_axisNormToHz(reqFEnd, maxHz) / maxHz).clamp(linFStart + 0.005, 1.0);

      final chIdx = widget.channelMode < 0 ? 0 : widget.channelMode;
      final regionMatrix = await service.generateRegionMatrix(
        filePath: path,
        timeStartNorm: reqTStart,
        timeEndNorm: reqTEnd,
        freqStartNorm: linFStart,
        freqEndNorm: linFEnd,
        channelIndex: chIdx,
        targetCols: 1024,
        targetRows: 768,
        windowSize: 4096,
        windowType: widget.windowType,
      );

      if (!mounted || token != _hdToken || regionMatrix == null) {
        if (mounted && token == _hdToken) setState(() => _isRefiningHd = false);
        return;
      }

      final img = await SpectrogramColorEngine.buildImage(
        matrix: regionMatrix,
        colormap: widget.colormap,
        minDb: widget.minDb,
        logFreqScale: widget.logFreqScale,
      );

      if (!mounted || token != _hdToken) {
        img.dispose();
        return;
      }

      _hdRegionImage?.dispose();
      setState(() {
        _hdRegionImage = img;
        _hdRegionMatrix = regionMatrix;
        _hdRegionNorm = Rect.fromLTRB(reqTStart, reqFStart, reqTEnd, reqFEnd);
        _isRefiningHd = false;
      });
    } catch (_) {
      if (mounted && token == _hdToken) {
        setState(() => _isRefiningHd = false);
      }
    }
  }

  double _axisNormToHz(double yNorm, double maxHz) {
    if (!widget.logFreqScale || maxHz <= 20) {
      return yNorm * maxHz;
    }
    return 20.0 * math.pow(math.max(21.0, maxHz) / 20.0, yNorm);
  }

  void _clearHdRegion() {
    _hdToken++;
    _hdRegionImage?.dispose();
    _hdRegionImage = null;
    _hdRegionMatrix = null;
    _hdRegionNorm = null;
    _isRefiningHd = false;
  }

  Future<void> _rebuildBaseImage() async {
    final token = ++_buildToken;
    final channels = widget.result.channelMatrices;
    if (channels.isEmpty) return;

    final primary = widget.channelMode == 1 && channels.length > 1
        ? widget.result.channelMatrix(1)
        : widget.result.channelMatrix(0);
    final secondary =
        (widget.channelMode < 0 && channels.length > 1) ? widget.result.channelMatrix(1) : null;

    final img = await SpectrogramColorEngine.buildImage(
      matrix: primary,
      secondary: secondary,
      colormap: widget.colormap,
      minDb: widget.minDb,
      logFreqScale: widget.logFreqScale,
    );

    if (!mounted || token != _buildToken) {
      img.dispose();
      return;
    }

    _baseImage?.dispose();
    setState(() {
      _baseImage = img;
    });

    if (currentZoom >= 2.2 && widget.sourceFilePath != null) {
      _scheduleHdRefinement();
    }
  }

  void _scheduleHdRefinement() {
    if (widget.sourceFilePath == null || !widget.result.isRealFrequency) return;
    _hdDebounce?.cancel();
    if (currentZoom < 2.2) return;
    _hdDebounce = Timer(const Duration(milliseconds: 380), () {
      if (mounted && currentZoom >= 2.2) {
        triggerHdRefinement();
      }
    });
  }

  Rect _plotRectFor(Size size) {
    const leftPad = 58.0;
    const rightPad = 72.0;
    const topPad = 26.0;
    const bottomPad = 26.0;
    final w = math.max(10.0, size.width - leftPad - rightPad);
    final h = math.max(10.0, size.height - topPad - bottomPad);
    return Rect.fromLTWH(leftPad, topPad, w, h);
  }

  Offset _localToNorm(Offset local, Size size) {
    final plot = _plotRectFor(size);
    final tx = ((local.dx - plot.left) / plot.width).clamp(0.0, 1.0);
    final tyFromTop = ((local.dy - plot.top) / plot.height).clamp(0.0, 1.0);
    final fy = 1.0 - tyFromTop;

    final tNorm = _tStart + tx * (_tEnd - _tStart);
    final fNorm = _fStart + fy * (_fEnd - _fStart);
    return Offset(tNorm.clamp(0.0, 1.0), fNorm.clamp(0.0, 1.0));
  }

  void _applyZoomAround(double factor, double tPivot, double fPivot) {
    final curTSpan = _tEnd - _tStart;
    final curFSpan = _fEnd - _fStart;
    final newTSpan = (curTSpan / factor).clamp(1.0 / 16.0, 1.0);
    final newFSpan = (curFSpan / factor).clamp(1.0 / 16.0, 1.0);

    final tFrac = (tPivot - _tStart) / math.max(1e-6, curTSpan);
    final fFrac = (fPivot - _fStart) / math.max(1e-6, curFSpan);

    final nTStart = (tPivot - tFrac * newTSpan).clamp(0.0, 1.0 - newTSpan);
    final nFStart = (fPivot - fFrac * newFSpan).clamp(0.0, 1.0 - newFSpan);

    setState(() {
      _tStart = nTStart;
      _tEnd = nTStart + newTSpan;
      _fStart = nFStart;
      _fEnd = nFStart + newFSpan;
      if (newTSpan > 0.99 && newFSpan > 0.99) {
        _clearHdRegion();
      }
    });
    widget.onZoomChanged?.call(currentZoom);
    _scheduleHdRefinement();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final plotRect = _plotRectFor(size);

        final painter = CustomPaint(
          size: size,
          painter: _VectorSpectrogramPainter(
            baseImage: _baseImage,
            hdRegionImage: _hdRegionImage,
            hdRegionNorm: _hdRegionNorm,
            result: widget.result,
            colormap: widget.colormap,
            minDb: widget.minDb,
            logFreqScale: widget.logFreqScale,
            streamHeader: widget.streamHeader,
            tStart: _tStart,
            tEnd: _tEnd,
            fStart: _fStart,
            fEnd: _fEnd,
            showCutoffLine: widget.showCutoffLine,
            cutoffPrefix: widget.cutoffPrefix,
            showPlaybackLine: widget.showPlaybackLine,
            playbackPositionListenable: widget.playbackPositionListenable,
            playbackDurationSeconds: widget.playbackDurationSeconds,
            crosshairNorm: _crosshairNorm,
            channelMode: widget.channelMode,
            hdRegionMatrix: _hdRegionMatrix,
          ),
        );

        if (!widget.interactive) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTapPreview,
            child: Stack(
              children: [
                painter,
                if (_baseImage == null)
                  const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            _lastTapDownLocal = details.localPosition;
            if (widget.crosshairEnabled && plotRect.contains(details.localPosition)) {
              setState(() {
                _crosshairNorm = _localToNorm(details.localPosition, size);
              });
            }
          },
          onDoubleTap: () {
            if (currentZoom > 1.3) {
              resetZoom();
            } else {
              final norm = _lastTapDownLocal != null
                  ? _localToNorm(_lastTapDownLocal!, size)
                  : const Offset(0.5, 0.5);
              _applyZoomAround(3.0, norm.dx, norm.dy);
            }
          },
          onScaleStart: (details) {
            if (widget.crosshairEnabled && details.pointerCount == 1) {
              setState(() {
                _crosshairNorm = _localToNorm(details.localFocalPoint, size);
              });
              return;
            }
            _gestureStartTStart = _tStart;
            _gestureStartTEnd = _tEnd;
            _gestureStartFStart = _fStart;
            _gestureStartFEnd = _fEnd;
            _gestureStartFocalNorm = _localToNorm(details.localFocalPoint, size);
          },
          onScaleUpdate: (details) {
            if (widget.crosshairEnabled && details.pointerCount == 1) {
              setState(() {
                _crosshairNorm = _localToNorm(details.localFocalPoint, size);
              });
              return;
            }

            final pivot = _gestureStartFocalNorm ?? const Offset(0.5, 0.5);
            final startTSpan = _gestureStartTEnd - _gestureStartTStart;
            final startFSpan = _gestureStartFEnd - _gestureStartFStart;

            final newTSpan = (startTSpan / details.scale).clamp(1.0 / 16.0, 1.0);
            final newFSpan = (startFSpan / details.scale).clamp(1.0 / 16.0, 1.0);

            // Compute current focal position in plot normalized [0..1]
            final txPlot = ((details.localFocalPoint.dx - plotRect.left) / plotRect.width).clamp(0.0, 1.0);
            final fyPlot = 1.0 - ((details.localFocalPoint.dy - plotRect.top) / plotRect.height).clamp(0.0, 1.0);

            final nTStart = (pivot.dx - txPlot * newTSpan).clamp(0.0, 1.0 - newTSpan);
            final nFStart = (pivot.dy - fyPlot * newFSpan).clamp(0.0, 1.0 - newFSpan);

            setState(() {
              _tStart = nTStart;
              _tEnd = nTStart + newTSpan;
              _fStart = nFStart;
              _fEnd = nFStart + newFSpan;
            });
            widget.onZoomChanged?.call(currentZoom);
          },
          onScaleEnd: (_) {
            if (currentZoom >= 2.2) {
              _scheduleHdRefinement();
            } else if (currentZoom <= 1.05 && _hdRegionImage != null) {
              setState(_clearHdRegion);
            }
          },
          child: Stack(
            children: [
              painter,
              if (_baseImage == null)
                const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              if (_isRefiningHd)
                Positioned(
                  top: 30,
                  right: 72,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.6)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 11,
                          height: 11,
                          child: CircularProgressIndicator(strokeWidth: 1.8, color: Colors.tealAccent),
                        ),
                        SizedBox(width: 6),
                        Text('Re-FFT HD...', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _VectorSpectrogramPainter extends CustomPainter {
  const _VectorSpectrogramPainter({
    required this.baseImage,
    required this.hdRegionImage,
    required this.hdRegionNorm,
    required this.result,
    required this.colormap,
    required this.minDb,
    required this.logFreqScale,
    required this.streamHeader,
    required this.tStart,
    required this.tEnd,
    required this.fStart,
    required this.fEnd,
    required this.showCutoffLine,
    required this.cutoffPrefix,
    required this.showPlaybackLine,
    required this.playbackPositionListenable,
    required this.playbackDurationSeconds,
    required this.crosshairNorm,
    required this.channelMode,
    required this.hdRegionMatrix,
  }) : super(repaint: showPlaybackLine ? playbackPositionListenable : null);

  final ui.Image? baseImage;
  final ui.Image? hdRegionImage;
  final Rect? hdRegionNorm;
  final SpectrogramResult result;
  final SpectrogramColormap colormap;
  final double minDb;
  final bool logFreqScale;
  final String streamHeader;
  final double tStart;
  final double tEnd;
  final double fStart;
  final double fEnd;
  final bool showCutoffLine;
  final String cutoffPrefix;
  final bool showPlaybackLine;
  final ValueListenable<Duration>? playbackPositionListenable;
  final double? playbackDurationSeconds;
  final Offset? crosshairNorm;
  final int channelMode;
  final SpectrogramMatrix? hdRegionMatrix;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 58.0;
    const rightPad = 72.0;
    const topPad = 26.0;
    const bottomPad = 26.0;

    final plotWidth = math.max(10.0, size.width - leftPad - rightPad);
    final plotHeight = math.max(10.0, size.height - topPad - bottomPad);

    // Background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF04060A),
    );

    canvas.save();
    canvas.translate(leftPad, topPad);

    final plotRect = Rect.fromLTWH(0, 0, plotWidth, plotHeight);
    canvas.drawRect(plotRect, Paint()..color = const Color(0xFF000000));

    // Draw GPU-accelerated spectrogram image clipped cleanly to plotRect
    canvas.save();
    canvas.clipRect(plotRect);
    if (baseImage != null) {
      final imgW = baseImage!.width.toDouble();
      final imgH = baseImage!.height.toDouble();

      // Convert visible viewport [tStart..tEnd] x [fStart..fEnd] to image srcRect
      final srcLeft = tStart * imgW;
      final srcRight = tEnd * imgW;
      final srcTop = (1.0 - fEnd) * imgH;
      final srcBottom = (1.0 - fStart) * imgH;

      final srcRect = Rect.fromLTRB(
        srcLeft.clamp(0.0, imgW - 1),
        srcTop.clamp(0.0, imgH - 1),
        srcRight.clamp(srcLeft + 0.5, imgW),
        srcBottom.clamp(srcTop + 0.5, imgH),
      );
      canvas.drawImageRect(
        baseImage!,
        srcRect,
        plotRect,
        Paint()..filterQuality = FilterQuality.low,
      );
    }

    // Overlay HD Re-FFT region image if it intersects the current viewport
    if (hdRegionImage != null && hdRegionNorm != null) {
      final r = hdRegionNorm!;
      final dstLeft = ((r.left - tStart) / (tEnd - tStart)) * plotWidth;
      final dstRight = ((r.right - tStart) / (tEnd - tStart)) * plotWidth;
      final dstTop = (1.0 - (r.bottom - fStart) / (fEnd - fStart)) * plotHeight;
      final dstBottom = (1.0 - (r.top - fStart) / (fEnd - fStart)) * plotHeight;

      final dstRect = Rect.fromLTRB(dstLeft, dstTop, dstRight, dstBottom);
      if (dstRect.overlaps(plotRect)) {
        final srcRect = Rect.fromLTWH(
          0,
          0,
          hdRegionImage!.width.toDouble(),
          hdRegionImage!.height.toDouble(),
        );
        canvas.drawImageRect(
          hdRegionImage!,
          srcRect,
          dstRect,
          Paint()..filterQuality = FilterQuality.low,
        );
      }
    }

    final freqTicks = _computeFreqTicks(plotHeight);
    final timeTicks = _computeTimeTicks(plotWidth);

    // Cutoff line indicator
    if (showCutoffLine && result.estimatedCutoffHz > 0) {
      final cutoffY = _hzToPlotY(result.estimatedCutoffHz.toDouble(), plotHeight);
      if (cutoffY >= 2 && cutoffY <= plotHeight - 2) {
        _drawDashedHorizontalLine(
          canvas,
          cutoffY,
          plotWidth,
          Paint()
            ..color = const Color(0xFF00E5C3).withValues(alpha: 0.8)
            ..strokeWidth = 1.2,
        );
        _drawLabel(
          canvas,
          Offset(plotWidth - 6, math.max(4.0, cutoffY - 14)),
          '$cutoffPrefix${_formatHzShort(result.estimatedCutoffHz.toDouble())}',
          const TextStyle(
            color: Color(0xFF00E5C3),
            fontSize: 10,
            fontWeight: FontWeight.w700,
            shadows: [Shadow(color: Colors.black, blurRadius: 4)],
          ),
          alignRight: true,
        );
      }
    }

    // Translucent synced playback cursor line
    if (showPlaybackLine && playbackPositionListenable != null) {
      final posSec = playbackPositionListenable!.value.inMilliseconds / 1000.0;
      final totalSec = (playbackDurationSeconds != null && playbackDurationSeconds! > 0.1)
          ? playbackDurationSeconds!
          : math.max(0.1, result.durationSeconds);
      final tNorm = (posSec / totalSec).clamp(0.0, 1.0);
      final px = ((tNorm - tStart) / math.max(1e-6, tEnd - tStart)) * plotWidth;
      if (px >= 0 && px <= plotWidth) {
        // Subtle soft glow behind hairline so colors remain completely readable
        canvas.drawLine(
          Offset(px, 0),
          Offset(px, plotHeight),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.10)
            ..strokeWidth = 5.0,
        );
        // Translucent crisp vertical playhead hairline
        canvas.drawLine(
          Offset(px, 0),
          Offset(px, plotHeight),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.48)
            ..strokeWidth = 1.4,
        );
        // Small top notch triangle
        final notch = Path()
          ..moveTo(px - 4, 0)
          ..lineTo(px + 4, 0)
          ..lineTo(px, 5)
          ..close();
        canvas.drawPath(notch, Paint()..color = Colors.white.withValues(alpha: 0.68));

        // Translucent timestamp badge near top
        final timeLabel = _formatTime(posSec);
        final tp = TextPainter(
          text: TextSpan(
            text: timeLabel,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final badgeW = tp.width + 10;
        final badgeX = (px + 6 + badgeW <= plotWidth)
            ? px + 6
            : math.max(4.0, px - badgeW - 6);
        final badgeRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(badgeX, 6, badgeW, 15),
          const Radius.circular(4),
        );
        canvas.drawRRect(badgeRect, Paint()..color = Colors.black.withValues(alpha: 0.42));
        tp.paint(canvas, Offset(badgeX + 5, 7.5));
      }
    }

    // Crosshair inspector overlay
    if (crosshairNorm != null) {
      final cx = ((crosshairNorm!.dx - tStart) / (tEnd - tStart)) * plotWidth;
      final cy = (1.0 - (crosshairNorm!.dy - fStart) / (fEnd - fStart)) * plotHeight;
      if (cx >= 0 && cx <= plotWidth && cy >= 0 && cy <= plotHeight) {
        final crossPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..strokeWidth = 1.0;
        canvas.drawLine(Offset(cx, 0), Offset(cx, plotHeight), crossPaint);
        canvas.drawLine(Offset(0, cy), Offset(plotWidth, cy), crossPaint);
        canvas.drawCircle(Offset(cx, cy), 4.0, Paint()..color = const Color(0xFF00E5C3));

        final timeSec = crosshairNorm!.dx * result.durationSeconds;
        final freqHz = _axisNormToHz(crosshairNorm!.dy);
        final db = _sampleDbAt(crosshairNorm!.dx, crosshairNorm!.dy, freqHz);
        final readout = '${_formatTime(timeSec, precise: true)}  •  ${_formatHzDetailed(freqHz)}  •  ${db.toStringAsFixed(1)} dB';

        final boxLeft = cx > plotWidth * 0.52 ? math.max(4.0, cx - 196.0) : math.min(plotWidth - 196.0, cx + 8.0);
        final boxTop = cy < 32 ? cy + 8.0 : cy - 26.0;
        final pill = RRect.fromRectAndRadius(
          Rect.fromLTWH(boxLeft, boxTop, 190, 20),
          const Radius.circular(6),
        );
        canvas.drawRRect(pill, Paint()..color = Colors.black.withValues(alpha: 0.84));
        canvas.drawRRect(
          pill,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = const Color(0xFF00E5C3),
        );
        _drawLabel(
          canvas,
          Offset(boxLeft + 8, boxTop + 3.5),
          readout,
          const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
        );
      }
    }

    canvas.restore(); // End plot clip

    // Crisp vector plot border
    canvas.drawRect(
      plotRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = Colors.white30,
    );

    // Y-axis crisp vector labels
    const axisStyle = TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w500);
    for (final hz in freqTicks) {
      final y = _hzToPlotY(hz, plotHeight);
      if (y >= -2 && y <= plotHeight + 2) {
        canvas.drawLine(Offset(-4, y), Offset(0, y), Paint()..color = Colors.white54..strokeWidth = 0.8);
        _drawLabel(canvas, Offset(-7, y - 6), _formatHzShort(hz), axisStyle, alignRight: true);
      }
    }

    // X-axis crisp vector labels
    final showDecis = (tEnd - tStart) * result.durationSeconds < 12.0;
    for (final sec in timeTicks) {
      final x = _secToPlotX(sec, plotWidth);
      if (x >= -2 && x <= plotWidth + 2) {
        canvas.drawLine(Offset(x, plotHeight), Offset(x, plotHeight + 4), Paint()..color = Colors.white54..strokeWidth = 0.8);
        _drawLabel(
          canvas,
          Offset(x, plotHeight + 6),
          _formatTime(sec, precise: showDecis),
          axisStyle,
          center: true,
        );
      }
    }

    // Crisp vector stream header
    _drawLabel(
      canvas,
      Offset(plotWidth / 2, -19),
      streamHeader,
      const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
      center: true,
    );

    // dB scale bar on the right
    _drawDbScale(canvas, plotWidth, plotHeight);

    canvas.restore();
  }

  double _hzToAxisNorm(double hz) {
    final maxHz = math.max(1.0, result.maxFrequencyHz.toDouble());
    if (!logFreqScale || maxHz <= 20) {
      return (hz / maxHz).clamp(0.0, 1.0);
    }
    final clampedHz = math.max(20.0, hz);
    return (math.log(clampedHz / 20.0) / math.log(math.max(21.0, maxHz) / 20.0)).clamp(0.0, 1.0);
  }

  double _axisNormToHz(double yNorm) {
    final maxHz = math.max(1.0, result.maxFrequencyHz.toDouble());
    if (!logFreqScale || maxHz <= 20) {
      return yNorm * maxHz;
    }
    return 20.0 * math.pow(math.max(21.0, maxHz) / 20.0, yNorm);
  }

  double _hzToPlotY(double hz, double plotHeight) {
    final fNorm = _hzToAxisNorm(hz);
    final fracInView = (fNorm - fStart) / math.max(1e-6, fEnd - fStart);
    return plotHeight * (1.0 - fracInView);
  }

  double _secToPlotX(double sec, double plotWidth) {
    final dur = math.max(0.1, result.durationSeconds);
    final tNorm = (sec / dur).clamp(0.0, 1.0);
    final fracInView = (tNorm - tStart) / math.max(1e-6, tEnd - tStart);
    return plotWidth * fracInView;
  }

  List<double> _computeFreqTicks(double plotHeight) {
    final minViewHz = _axisNormToHz(fStart);
    final maxViewHz = _axisNormToHz(fEnd);

    if (logFreqScale && result.maxFrequencyHz > 20) {
      const candidates = <double>[
        30, 50, 100, 200, 500, 1000, 2000, 4000, 8000, 12000, 16000, 20000, 30000, 40000, 60000, 80000
      ];
      return candidates.where((hz) => hz >= minViewHz && hz <= maxViewHz).toList();
    }

    final span = math.max(100.0, maxViewHz - minViewHz);
    final maxTicks = math.max(5, (plotHeight / 26).floor());

    const niceSteps = <double>[100, 250, 500, 1000, 2000, 2500, 5000, 10000, 20000, 25000, 50000];
    double step = niceSteps.last;
    for (final s in niceSteps) {
      if (span / s <= maxTicks) {
        step = s;
        break;
      }
    }

    final firstTick = (minViewHz / step).ceil() * step;
    final ticks = <double>[];
    for (double hz = firstTick; hz <= maxViewHz + 0.1; hz += step) {
      ticks.add(hz);
    }
    return ticks;
  }

  List<double> _computeTimeTicks(double plotWidth) {
    final dur = math.max(0.5, result.durationSeconds);
    final minSec = tStart * dur;
    final maxSec = tEnd * dur;
    final span = math.max(0.2, maxSec - minSec);
    final maxTicks = math.max(5, (plotWidth / 90).floor());

    const niceSteps = <double>[0.5, 1, 2, 5, 10, 15, 20, 30, 40, 60, 120, 300, 600];
    double step = niceSteps.last;
    for (final s in niceSteps) {
      if (span / s <= maxTicks) {
        step = s;
        break;
      }
    }

    final firstTick = (minSec / step).ceil() * step;
    final ticks = <double>[];
    for (double sec = firstTick; sec <= maxSec + 0.01; sec += step) {
      ticks.add(sec);
    }
    return ticks;
  }

  double _sampleDbAt(double tNorm, double axisFNorm, double freqHz) {
    if (hdRegionMatrix != null && hdRegionNorm != null) {
      final r = hdRegionNorm!;
      if (tNorm >= r.left && tNorm <= r.right && axisFNorm >= r.top && axisFNorm <= r.bottom) {
        final col = (((tNorm - r.left) / (r.right - r.left)) * (hdRegionMatrix!.cols - 1))
            .round()
            .clamp(0, hdRegionMatrix!.cols - 1);
        final linSpan = math.max(1.0, (hdRegionMatrix!.maxFrequencyHz - hdRegionMatrix!.minFrequencyHz).toDouble());
        final linFrac = ((freqHz - hdRegionMatrix!.minFrequencyHz) / linSpan).clamp(0.0, 1.0);
        final rowFromBottom = (linFrac * (hdRegionMatrix!.rows - 1)).round().clamp(0, hdRegionMatrix!.rows - 1);
        return hdRegionMatrix!.dbAt(hdRegionMatrix!.rows - 1 - rowFromBottom, col);
      }
    }

    final chIdx = channelMode < 0 ? 0 : channelMode;
    final mat = result.channelMatrix(chIdx);
    final col = (tNorm * (mat.cols - 1)).round().clamp(0, mat.cols - 1);
    final linNorm = (freqHz / math.max(1, result.maxFrequencyHz)).clamp(0.0, 1.0);
    final rowFromBottom = (linNorm * (mat.rows - 1)).round().clamp(0, mat.rows - 1);
    return mat.dbAt(mat.rows - 1 - rowFromBottom, col);
  }

  void _drawDashedHorizontalLine(Canvas canvas, double y, double width, Paint paint) {
    const dash = 6.0;
    const gap = 4.0;
    double x = 0;
    while (x < width) {
      final x2 = math.min(width, x + dash);
      canvas.drawLine(Offset(x, y), Offset(x2, y), paint);
      x += dash + gap;
    }
  }

  void _drawDbScale(Canvas canvas, double plotWidth, double plotHeight) {
    const barX = 10.0;
    const barW = 11.0;
    final rect = Rect.fromLTWH(plotWidth + barX, 0, barW, plotHeight);
    final gradient = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: SpectrogramColorEngine.gradientColors(colormap),
    );
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
    canvas.drawRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = Colors.white38,
    );

    const dbStyle = TextStyle(color: Colors.white70, fontSize: 9.5);
    final minDbInt = minDb.round();
    final step = plotHeight >= 280 ? 10 : (minDbInt <= -110 ? 20 : 15);
    for (int db = 0; db >= minDbInt; db -= step) {
      final t = (db - minDbInt) / math.max(1, 0 - minDbInt);
      final y = plotHeight - (t * plotHeight);
      canvas.drawLine(
        Offset(plotWidth + barX + barW + 2, y),
        Offset(plotWidth + barX + barW + 5, y),
        Paint()
          ..color = Colors.white60
          ..strokeWidth = 0.6,
      );
      _drawLabel(canvas, Offset(plotWidth + barX + barW + 7, y - 5), '$db dB', dbStyle);
    }
  }

  void _drawLabel(
    Canvas canvas,
    Offset offset,
    String text,
    TextStyle style, {
    bool alignRight = false,
    bool center = false,
  }) {
    final span = TextSpan(text: text, style: style);
    final painter = TextPainter(text: span, textDirection: TextDirection.ltr)..layout();
    final dx = center
        ? offset.dx - (painter.width / 2)
        : (alignRight ? offset.dx - painter.width : offset.dx);
    painter.paint(canvas, Offset(dx, offset.dy));
  }

  String _formatHzShort(double hz) {
    if (hz >= 1000) {
      final khz = hz / 1000.0;
      return khz == khz.roundToDouble() ? '${khz.round()} kHz' : '${khz.toStringAsFixed(1)} kHz';
    }
    return '${hz.round()} Hz';
  }

  String _formatHzDetailed(double hz) {
    if (hz >= 1000) return '${(hz / 1000.0).toStringAsFixed(2)} kHz';
    return '${hz.round()} Hz';
  }

  String _formatTime(double seconds, {bool precise = false}) {
    final totalSec = seconds.floor();
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    if (precise) {
      final tenths = ((seconds - totalSec) * 10).floor().clamp(0, 9);
      return '$m:${s.toString().padLeft(2, '0')}.$tenths';
    }
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  bool shouldRepaint(covariant _VectorSpectrogramPainter old) {
    return old.baseImage != baseImage ||
        old.hdRegionImage != hdRegionImage ||
        old.hdRegionNorm != hdRegionNorm ||
        old.colormap != colormap ||
        old.minDb != minDb ||
        old.logFreqScale != logFreqScale ||
        old.streamHeader != streamHeader ||
        old.tStart != tStart ||
        old.tEnd != tEnd ||
        old.fStart != fStart ||
        old.fEnd != fEnd ||
        old.showCutoffLine != showCutoffLine ||
        old.cutoffPrefix != cutoffPrefix ||
        old.showPlaybackLine != showPlaybackLine ||
        old.playbackPositionListenable != playbackPositionListenable ||
        old.playbackDurationSeconds != playbackDurationSeconds ||
        old.crosshairNorm != crosshairNorm ||
        old.channelMode != channelMode;
  }
}
