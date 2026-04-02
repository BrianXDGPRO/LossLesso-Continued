import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../../library/domain/entities/song.dart';
import '../../../library/presentation/providers/library_controller.dart';
import '../../domain/spectrogram_service.dart';

class SpectrogramPage extends ConsumerStatefulWidget {
  const SpectrogramPage({super.key, required this.songId});

  final String songId;

  @override
  ConsumerState<SpectrogramPage> createState() => _SpectrogramPageState();
}

class _SpectrogramPageState extends ConsumerState<SpectrogramPage> {
  List<List<List<double>>>? _channels;
  Song? _song;
  String? _description;
  String? _feedback;
  String? _shortSummary;
  List<String> _realEvidence = const [];
  List<String> _fakeEvidence = const [];
  int? _maxFrequencyHz;
  int? _estimatedCutoffHz;
  double? _confidence;
  AuthenticityVerdict? _autoVerdict;
  String? _error;
  _ManualValidation _manualValidation = _ManualValidation.auto;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final state = ref.read(libraryControllerProvider);
      final song = state.songs.where((s) => s.id == widget.songId).first;
      final result = await ref
          .read(spectrogramServiceProvider)
          .generateMatrix(song.filePath, preferredSampleRate: song.sampleRate);
      if (mounted) {
        setState(() {
          _song = song;
          _channels = result.channelMatrices;
          _description = result.description;
          _feedback = result.feedback;
          _shortSummary = result.shortSummary;
          _maxFrequencyHz = result.maxFrequencyHz;
          _estimatedCutoffHz = result.estimatedCutoffHz;
          _confidence = result.confidence;
          _autoVerdict = result.autoVerdict;
          _realEvidence = result.realEvidence;
          _fakeEvidence = result.fakeEvidence;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'No se pudo generar espectrograma: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final panelHeight = (size.height * 0.30).clamp(280.0, 380.0);

    return AppScaffold(
      title: 'Espectrograma',
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0F14), Color(0xFF111824)],
          ),
        ),
        child: _error != null
            ? Center(child: Text(_error!))
            : _channels == null
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const PremiumSectionHeader(
                          title: 'Espectrograma audiofilo',
                          subtitle: 'Vista vertical de frecuencia con zoom y diagnostico explicativo.',
                        ),
                        const SizedBox(height: 10),
                        if (_description != null) ...[
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_description!, style: const TextStyle(color: Colors.white70)),
                                  if (_maxFrequencyHz != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      'Escala maxima: ${_formatFrequency(_maxFrequencyHz!)} • Corte estimado: ${_formatFrequency(_estimatedCutoffHz ?? 0)}',
                                      style: const TextStyle(color: Colors.white54),
                                    ),
                                  ],
                                  if (_shortSummary != null) ...[
                                    const SizedBox(height: 6),
                                    Text(_shortSummary!, style: const TextStyle(color: Colors.white70)),
                                  ],
                                  if (_feedback != null) ...[
                                    const SizedBox(height: 6),
                                    Text(_feedback!, style: const TextStyle(color: Colors.white60)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        _ValidationPanel(
                          autoVerdict: _autoVerdict,
                          confidence: _confidence,
                          realEvidence: _realEvidence,
                          fakeEvidence: _fakeEvidence,
                          manualValidation: _manualValidation,
                          onChanged: (value) => setState(() => _manualValidation = value),
                        ),
                        const SizedBox(height: 16),
                        _SpectrogramPanel(
                          height: panelHeight,
                          title: 'Channel 1',
                          streamLabel: _buildStreamLabel(0),
                          streamHeader: _buildSpekHeader(0),
                          durationSeconds: ((_song?.durationMs ?? 60000) / 1000).clamp(1, 24 * 3600).toDouble(),
                          matrix: _channels!.first,
                          maxFrequencyHz: _maxFrequencyHz ?? 20000,
                          onTap: () => _openZoom(context, title: 'Channel 1', streamLabel: _buildStreamLabel(0), matrix: _channels!.first),
                        ),
                        const SizedBox(height: 14),
                        _SpectrogramPanel(
                          height: panelHeight,
                          title: _channels!.length > 1 ? 'Channel 2' : 'Channel 1',
                          streamLabel: _buildStreamLabel(_channels!.length > 1 ? 1 : 0),
                          streamHeader: _buildSpekHeader(_channels!.length > 1 ? 1 : 0),
                          durationSeconds: ((_song?.durationMs ?? 60000) / 1000).clamp(1, 24 * 3600).toDouble(),
                          matrix: _channels!.length > 1 ? _channels![1] : _channels!.first,
                          maxFrequencyHz: _maxFrequencyHz ?? 20000,
                          onTap: () => _openZoom(
                            context,
                            title: _channels!.length > 1 ? 'Channel 2' : 'Channel 1',
                            streamLabel: _buildStreamLabel(_channels!.length > 1 ? 1 : 0),
                            matrix: _channels!.length > 1 ? _channels![1] : _channels!.first,
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Future<void> _openZoom(
    BuildContext context, {
    required String title,
    required String streamLabel,
    required List<List<double>> matrix,
  }) async {
    final maxFrequencyHz = _maxFrequencyHz ?? 20000;
    final durationSeconds = ((_song?.durationMs ?? 60000) / 1000).clamp(1, 24 * 3600).toDouble();
    final streamHeader = _buildSpekHeader(title.contains('2') ? 1 : 0);

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.all(12),
          backgroundColor: const Color(0xFF05070B),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                            const SizedBox(height: 2),
                            Text('Toca con dos dedos para ampliar y deslizar', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(Icons.close),
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(streamLabel, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ClipRect(
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 5,
                      boundaryMargin: const EdgeInsets.all(96),
                      panEnabled: true,
                      scaleEnabled: true,
                      child: SizedBox(
                        width: 1400,
                        height: 1000,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: RepaintBoundary(
                            child: _SpectrogramSnapshotView(
                              matrix: matrix,
                              maxFrequencyHz: maxFrequencyHz,
                              durationSeconds: durationSeconds,
                              streamHeader: streamHeader,
                              width: 2000,
                              height: 1400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _buildStreamLabel(int index) {
    final song = _song;
    if (song == null) return 'Stream ${index + 1}';
    final sr = song.sampleRate ?? (_maxFrequencyHz != null ? (_maxFrequencyHz! * 2) : 44100);
    final bitrate = ((song.bitrate ?? 0) / 1000).round();
    final channels = song.channels ?? 2;
    final format = song.format.toUpperCase();
    return 'Stream ${index + 1}/$channels • $format • ${bitrate > 0 ? '$bitrate kbps' : 'sin bitrate'} • $sr Hz';
  }

  String _buildSpekHeader(int index) {
    final song = _song;
    if (song == null) {
      return 'Stream ${index + 1} (L+R) Audio, 44.1 kHz, 16 bit, 2 ch';
    }
    final sampleRate = song.sampleRate ?? 44100;
    final bitDepth = song.bitDepth ?? 16;
    final channels = song.channels ?? 2;
    final side = channels > 1 ? 'L+R' : 'Mono';
    final sampleRateKhz = (sampleRate / 1000).toStringAsFixed(1);
    return 'Stream ${index + 1} ($side) Audio, $sampleRateKhz kHz, $bitDepth bit, $channels ch';
  }
}

enum _ManualValidation { auto, real, fake }

class _ValidationPanel extends StatelessWidget {
  const _ValidationPanel({
    required this.autoVerdict,
    required this.confidence,
    required this.realEvidence,
    required this.fakeEvidence,
    required this.manualValidation,
    required this.onChanged,
  });

  final AuthenticityVerdict? autoVerdict;
  final double? confidence;
  final List<String> realEvidence;
  final List<String> fakeEvidence;
  final _ManualValidation manualValidation;
  final ValueChanged<_ManualValidation> onChanged;

  @override
  Widget build(BuildContext context) {
    final auto = _verdictLabel(autoVerdict ?? AuthenticityVerdict.inconclusive);
    final conf = ((confidence ?? 0) * 100).clamp(0, 100).toStringAsFixed(0);
    final resolved = switch (manualValidation) {
      _ManualValidation.auto => 'Automatico ($auto)',
      _ManualValidation.real => 'Manual: REAL',
      _ManualValidation.fake => 'Manual: FAKE',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Diagnostico automatico: $auto • Confianza $conf%', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _EvidenceBlock(
              title: 'Por que parece REAL',
              icon: Icons.check_circle_outline,
              color: const Color(0xFF4FD1C5),
              items: realEvidence,
            ),
            const SizedBox(height: 10),
            _EvidenceBlock(
              title: 'Por que podria ser FAKE',
              icon: Icons.error_outline,
              color: const Color(0xFFFF9A5A),
              items: fakeEvidence,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Usar automático'),
                  selected: manualValidation == _ManualValidation.auto,
                  onSelected: (_) => onChanged(_ManualValidation.auto),
                ),
                ChoiceChip(
                  label: const Text('Marcar REAL'),
                  selected: manualValidation == _ManualValidation.real,
                  onSelected: (_) => onChanged(_ManualValidation.real),
                ),
                ChoiceChip(
                  label: const Text('Marcar FAKE'),
                  selected: manualValidation == _ManualValidation.fake,
                  onSelected: (_) => onChanged(_ManualValidation.fake),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Resultado final: $resolved', style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  String _verdictLabel(AuthenticityVerdict verdict) {
    return switch (verdict) {
      AuthenticityVerdict.real => 'REAL',
      AuthenticityVerdict.fake => 'FAKE',
      AuthenticityVerdict.inconclusive => 'INCONCLUSO',
    };
  }
}

class _EvidenceBlock extends StatelessWidget {
  const _EvidenceBlock({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $item', style: const TextStyle(color: Colors.white70, height: 1.3)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpectrogramPanel extends StatelessWidget {
  const _SpectrogramPanel({
    required this.height,
    required this.title,
    required this.streamLabel,
    required this.streamHeader,
    required this.durationSeconds,
    required this.matrix,
    required this.maxFrequencyHz,
    required this.onTap,
  });

  final double height;
  final String title;
  final String streamLabel;
  final String streamHeader;
  final double durationSeconds;
  final List<List<double>> matrix;
  final int maxFrequencyHz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          child: Container(
            color: const Color(0xFF05070B),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(streamLabel, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                          ],
                        ),
                      ),
                      const Icon(Icons.zoom_in, color: Colors.white54, size: 18),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: RepaintBoundary(
                      child: _SpectrogramSnapshotView(
                        matrix: matrix,
                        maxFrequencyHz: maxFrequencyHz,
                        durationSeconds: durationSeconds,
                        streamHeader: streamHeader,
                        width: 980,
                        height: 420,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class _VerticalSpectrogramPainter extends CustomPainter {
  static final Expando<ui.Picture> _pictureCache = Expando<ui.Picture>('spekPlotPicture');

  _VerticalSpectrogramPainter(
    this.matrix,
    this.maxFrequencyHz, {
    required this.durationSeconds,
    required this.streamHeader,
  }) {
    _loadOrBuildPicture();
  }

  final List<List<double>> matrix;
  final int maxFrequencyHz;
  final double durationSeconds;
  final String streamHeader;
  late ui.Picture _plotPicture;
  late int _plotRows;
  late int _plotCols;

  void _loadOrBuildPicture() {
    final cached = _pictureCache[matrix];
    if (cached != null) {
      _plotRows = matrix.length;
      _plotCols = matrix.first.length;
      _plotPicture = cached;
      return;
    }

    _plotRows = matrix.length;
    _plotCols = matrix.first.length;
    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder);
    final w = _plotCols.toDouble();
    final h = _plotRows.toDouble();

    c.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFF000000));

    final corePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (int col = 0; col < _plotCols; col++) {
      final x = col + 0.5;
      for (int row = 0; row < _plotRows; row++) {
        final amp = _smoothValue(row, col).clamp(0.0, 1.0);
        if (amp < 0.035) continue;

        final y = (_plotRows - row - 1).toDouble();
        final halfLen = (0.25 + (amp * 0.95)).clamp(0.25, 1.35);
        final color = _frequencyColor(amp);

        glowPaint
          ..strokeWidth = 0.95
          ..color = color.withValues(alpha: (0.18 + amp * 0.34).clamp(0.0, 1.0));
        c.drawLine(Offset(x, y - halfLen), Offset(x, y + halfLen), glowPaint);

        corePaint
          ..strokeWidth = 0.62
          ..color = color.withValues(alpha: (0.28 + amp * 0.62).clamp(0.0, 1.0));
        c.drawLine(Offset(x, y - (halfLen * 0.85)), Offset(x, y + (halfLen * 0.85)), corePaint);
      }
    }

    _plotPicture = recorder.endRecording();
    _pictureCache[matrix] = _plotPicture;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 48.0;
    const rightPad = 74.0;
    const topPad = 30.0;
    const bottomPad = 30.0;

    final plotWidth = size.width - leftPad - rightPad;
    final plotHeight = size.height - topPad - bottomPad;

    canvas.save();
    canvas.translate(leftPad, topPad);

    // Pure black background (Spek style)
    canvas.drawRect(
      Rect.fromLTWH(0, 0, plotWidth, plotHeight),
      Paint()..color = const Color(0xFF000000),
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 0.5;

    // Horizontal grid (frequency markers)
    for (int i = 0; i <= 5; i++) {
      final y = plotHeight - (plotHeight * i / 5);
      canvas.drawLine(Offset(0, y), Offset(plotWidth, y), gridPaint);
    }

    // Vertical grid (time markers)
    for (int i = 0; i <= 4; i++) {
      final x = plotWidth * i / 4;
      canvas.drawLine(Offset(x, 0), Offset(x, plotHeight), gridPaint);
    }

    // Draw pre-rendered spectrogram snapshot (optimized, capture-like)
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, plotWidth, plotHeight));
    canvas.scale(plotWidth / _plotCols, plotHeight / _plotRows);
    canvas.drawPicture(_plotPicture);
    canvas.restore();

    final axisStyle = const TextStyle(color: Colors.white70, fontSize: 10);
    final freqTicks = <int>[
      0,
      5000,
      10000,
      15000,
      20000,
      if (maxFrequencyHz > 22000) maxFrequencyHz,
    ];
    for (final freq in freqTicks) {
      final y = plotHeight - (freq / maxFrequencyHz) * plotHeight;
      _drawLabel(canvas, Offset(-10, y - 6), _formatFrequency(freq), axisStyle, alignRight: true);
    }

    const timeTickCount = 6;
    for (int i = 0; i <= timeTickCount; i++) {
      final x = plotWidth * (i / timeTickCount);
      final sec = (durationSeconds * (i / timeTickCount)).round();
      _drawLabel(canvas, Offset(x - 8, plotHeight + 4), _formatTime(sec), axisStyle);
    }

    _drawLabel(
      canvas,
      Offset(plotWidth / 2, -22),
      streamHeader,
      const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
      center: true,
    );

    _drawDbScale(canvas, plotWidth, plotHeight);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VerticalSpectrogramPainter oldDelegate) {
    return oldDelegate.matrix != matrix ||
        oldDelegate.maxFrequencyHz != maxFrequencyHz ||
        oldDelegate.durationSeconds != durationSeconds ||
        oldDelegate.streamHeader != streamHeader;
  }

  double _smoothValue(int row, int col) {
    final current = matrix[row][col];
    final left = col > 0 ? matrix[row][col - 1] : current;
    final right = col < matrix[row].length - 1 ? matrix[row][col + 1] : current;
    final up = row > 0 ? matrix[row - 1][col] : current;
    final down = row < matrix.length - 1 ? matrix[row + 1][col] : current;
    return (current * 0.50) + (left * 0.15) + (right * 0.15) + (up * 0.10) + (down * 0.10);
  }

  Color _frequencyColor(double amplitude) {
    final t = amplitude.clamp(0.0, 1.0);
    final level = (t * 0.6625).clamp(0.0, 0.6625);

    double r = 0.0;
    double g = 0.0;
    double b = 0.0;

    if (level < 0.15) {
      r = (0.15 - level) / (0.15 + 0.075);
      g = 0.0;
      b = 1.0;
    } else if (level < 0.275) {
      r = 0.0;
      g = (level - 0.15) / (0.275 - 0.15);
      b = 1.0;
    } else if (level < 0.325) {
      r = 0.0;
      g = 1.0;
      b = (0.325 - level) / (0.325 - 0.275);
    } else if (level < 0.5) {
      r = (level - 0.325) / (0.5 - 0.325);
      g = 1.0;
      b = 0.0;
    } else if (level <= 0.6625) {
      r = 1.0;
      g = (0.6625 - level) / (0.6625 - 0.5);
      b = 0.0;
    }

    double cf = 1.0;
    if (level < 0.1) {
      cf = level / 0.1;
    }

    final rr = ((r * cf) * 255.0).round().clamp(0, 255);
    final gg = ((g * cf) * 255.0).round().clamp(0, 255);
    final bb = ((b * cf) * 255.0).round().clamp(0, 255);
    return Color.fromARGB(255, rr, gg, bb);
  }

  void _drawDbScale(Canvas canvas, double plotWidth, double plotHeight) {
    const barX = 14.0;
    const barW = 14.0;
    final rect = Rect.fromLTWH(plotWidth + barX, 0, barW, plotHeight);
    final gradient = const LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        Color(0xFF000000),
        Color(0xFF1a0054),
        Color(0xFF0033ff),
        Color(0xFF00ccff),
        Color(0xFF00ff00),
        Color(0xFFffff00),
        Color(0xFFff6600),
        Color(0xFFff0000),
        Color(0xFFffffff),
      ],
      stops: [0.0, 0.15, 0.25, 0.35, 0.45, 0.55, 0.70, 0.85, 1.0],
    );
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
    canvas.drawRect(rect, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.6..color = Colors.white38);

    final dbStyle = const TextStyle(color: Colors.white70, fontSize: 9);
    for (int db = 0; db >= -120; db -= 20) {
      final t = (db + 120) / 120;
      final y = plotHeight - (t * plotHeight);
      canvas.drawLine(Offset(plotWidth + barX + barW + 2, y), Offset(plotWidth + barX + barW + 6, y), Paint()..color = Colors.white60..strokeWidth = 0.6);
      _drawLabel(canvas, Offset(plotWidth + barX + barW + 8, y - 5), '$db dB', dbStyle);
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
    final painter = TextPainter(text: span, textDirection: TextDirection.ltr);
    painter.layout();
    final dx = center ? offset.dx - (painter.width / 2) : (alignRight ? offset.dx - painter.width : offset.dx);
    painter.paint(canvas, Offset(dx, offset.dy));
  }

  String _formatFrequency(int hz) {
    if (hz >= 1000) return '${(hz / 1000).toStringAsFixed(0)} kHz';
    return '$hz Hz';
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

class _SpectrogramSnapshotView extends StatelessWidget {
  const _SpectrogramSnapshotView({
    required this.matrix,
    required this.maxFrequencyHz,
    required this.durationSeconds,
    required this.streamHeader,
    required this.width,
    required this.height,
  });

  final List<List<double>> matrix;
  final int maxFrequencyHz;
  final double durationSeconds;
  final String streamHeader;
  final int width;
  final int height;

  @override
  Widget build(BuildContext context) {
    final future = _SpectrogramSnapshotStore.getOrCreate(
      matrix: matrix,
      maxFrequencyHz: maxFrequencyHz,
      durationSeconds: durationSeconds,
      streamHeader: streamHeader,
      width: width,
      height: height,
    );

    return FutureBuilder<ui.Image>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return RawImage(
            image: snapshot.data,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
          );
        }
        return const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
    );
  }
}

class _SpectrogramSnapshotStore {
  static final Map<String, Future<ui.Image>> _cache = <String, Future<ui.Image>>{};

  static Future<ui.Image> getOrCreate({
    required List<List<double>> matrix,
    required int maxFrequencyHz,
    required double durationSeconds,
    required String streamHeader,
    required int width,
    required int height,
  }) {
    final key = '${identityHashCode(matrix)}|$maxFrequencyHz|${durationSeconds.round()}|$width|$height|$streamHeader';
    final existing = _cache[key];
    if (existing != null) return existing;

    final future = _render(
      matrix: matrix,
      maxFrequencyHz: maxFrequencyHz,
      durationSeconds: durationSeconds,
      streamHeader: streamHeader,
      width: width,
      height: height,
    );
    _cache[key] = future;

    if (_cache.length > 24) {
      _cache.remove(_cache.keys.first);
    }

    return future;
  }

  static Future<ui.Image> _render({
    required List<List<double>> matrix,
    required int maxFrequencyHz,
    required double durationSeconds,
    required String streamHeader,
    required int width,
    required int height,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final painter = _VerticalSpectrogramPainter(
      matrix,
      maxFrequencyHz,
      durationSeconds: durationSeconds,
      streamHeader: streamHeader,
    );
    painter.paint(canvas, Size(width.toDouble(), height.toDouble()));
    final picture = recorder.endRecording();
    return picture.toImage(width, height);
  }
}

String _formatFrequency(int hz) {
  if (hz >= 1000) return '${(hz / 1000).toStringAsFixed(1)} kHz';
  return '$hz Hz';
}
