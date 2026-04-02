import 'dart:math';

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
                          matrix: _channels!.first,
                          maxFrequencyHz: _maxFrequencyHz ?? 20000,
                          onTap: () => _openZoom(context, title: 'Channel 1', streamLabel: _buildStreamLabel(0), matrix: _channels!.first),
                        ),
                        const SizedBox(height: 14),
                        _SpectrogramPanel(
                          height: panelHeight,
                          title: _channels!.length > 1 ? 'Channel 2' : 'Channel 1',
                          streamLabel: _buildStreamLabel(_channels!.length > 1 ? 1 : 0),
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
                          child: CustomPaint(
                            painter: _VerticalSpectrogramPainter(matrix, maxFrequencyHz),
                            child: const SizedBox.expand(),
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
    required this.matrix,
    required this.maxFrequencyHz,
    required this.onTap,
  });

  final double height;
  final String title;
  final String streamLabel;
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
                    child: CustomPaint(
                      painter: _VerticalSpectrogramPainter(matrix, maxFrequencyHz),
                      child: const SizedBox.expand(),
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
  _VerticalSpectrogramPainter(this.matrix, this.maxFrequencyHz);

  final List<List<double>> matrix;
  final int maxFrequencyHz;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 48.0;
    const rightPad = 46.0;
    const topPad = 8.0;
    const bottomPad = 26.0;

    final rows = matrix.length;
    final cols = matrix.first.length;
    final plotWidth = size.width - leftPad - rightPad;
    final plotHeight = size.height - topPad - bottomPad;
    final columnW = plotWidth / cols;
    final rowH = plotHeight / rows;

    canvas.save();
    canvas.translate(leftPad, topPad);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, plotWidth, plotHeight),
      Paint()..color = const Color(0xFF05070B),
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;

    for (int i = 0; i <= 5; i++) {
      final y = plotHeight - (plotHeight * i / 5);
      canvas.drawLine(Offset(0, y), Offset(plotWidth, y), gridPaint);
    }

    for (int i = 0; i <= 4; i++) {
      final x = plotWidth * i / 4;
      canvas.drawLine(Offset(x, 0), Offset(x, plotHeight), gridPaint);
    }

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (int col = 0; col < cols; col++) {
      final x = (col + 0.5) * columnW;
      final colStrength = _columnStrength(col);
      final glowColor = _frequencyColor(colStrength, 0.18);
      final coreColor = _frequencyColor(colStrength, 0.9);

      for (int row = 0; row < rows; row++) {
        final amplitude = _smoothValue(row, col).clamp(0.0, 1.0);
        if (amplitude < 0.05) continue;

        final y = plotHeight - (row / (rows - 1)) * plotHeight;
        final bandHalfHeight = max(1.0, rowH * (0.55 + amplitude * 2.1));
        final alpha = (0.06 + amplitude * 0.82).clamp(0.0, 1.0);
        final width = max(0.85, columnW * (0.15 + amplitude * 0.85));

        strokePaint
          ..strokeWidth = width * 1.7
          ..color = glowColor.withValues(alpha: alpha * 0.35);
        canvas.drawLine(Offset(x, y - bandHalfHeight), Offset(x, y + bandHalfHeight), strokePaint);

        strokePaint
          ..strokeWidth = width
          ..color = coreColor.withValues(alpha: alpha);
        canvas.drawLine(Offset(x, y - bandHalfHeight * 0.9), Offset(x, y + bandHalfHeight * 0.9), strokePaint);
      }
    }

    final axisStyle = const TextStyle(color: Colors.white60, fontSize: 10);
    _drawLabel(canvas, Offset(-12, plotHeight - 8), _formatFrequency(0), axisStyle, alignRight: true);
    _drawLabel(canvas, Offset(-12, plotHeight * 0.75), _formatFrequency((maxFrequencyHz * 0.25).round()), axisStyle, alignRight: true);
    _drawLabel(canvas, Offset(-12, plotHeight * 0.5), _formatFrequency((maxFrequencyHz * 0.5).round()), axisStyle, alignRight: true);
    _drawLabel(canvas, Offset(-12, plotHeight * 0.25), _formatFrequency((maxFrequencyHz * 0.75).round()), axisStyle, alignRight: true);
    _drawLabel(canvas, Offset(-12, 0), _formatFrequency(maxFrequencyHz), axisStyle, alignRight: true);
    _drawLabel(canvas, Offset(plotWidth * 0.02, plotHeight + 4), 'Time', axisStyle);
    _drawLabel(canvas, Offset(plotWidth - 54, plotHeight + 4), 'End', axisStyle);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VerticalSpectrogramPainter oldDelegate) {
    return oldDelegate.matrix != matrix || oldDelegate.maxFrequencyHz != maxFrequencyHz;
  }

  double _columnStrength(int col) {
    double sum = 0;
    for (int row = 0; row < matrix.length; row++) {
      sum += matrix[row][col].clamp(0.0, 1.0);
    }
    return (sum / matrix.length).clamp(0.0, 1.0);
  }

  double _smoothValue(int row, int col) {
    final safeRow = row.clamp(0, matrix.length - 1);
    final left = col > 0 ? matrix[safeRow][col - 1] : matrix[safeRow][col];
    final center = matrix[safeRow][col];
    final right = col < matrix[safeRow].length - 1 ? matrix[safeRow][col + 1] : matrix[safeRow][col];
    return (left * 0.2) + (center * 0.6) + (right * 0.2);
  }

  Color _frequencyColor(double value, double alpha) {
    final t = value.clamp(0.0, 1.0);
    final color = t < 0.25
        ? Color.lerp(const Color(0xFF12081F), const Color(0xFF5A1AA3), t / 0.25)!
        : t < 0.5
            ? Color.lerp(const Color(0xFF5A1AA3), const Color(0xFFB91D8E), (t - 0.25) / 0.25)!
            : t < 0.75
                ? Color.lerp(const Color(0xFFB91D8E), const Color(0xFFFF6A00), (t - 0.5) / 0.25)!
                : Color.lerp(const Color(0xFFFF6A00), Colors.white, (t - 0.75) / 0.25)!;
    return color.withValues(alpha: alpha);
  }

  void _drawLabel(Canvas canvas, Offset offset, String text, TextStyle style, {bool alignRight = false}) {
    final span = TextSpan(text: text, style: style);
    final painter = TextPainter(text: span, textDirection: TextDirection.ltr);
    painter.layout();
    final dx = alignRight ? offset.dx - painter.width : offset.dx;
    painter.paint(canvas, Offset(dx, offset.dy));
  }

  String _formatFrequency(int hz) {
    if (hz >= 1000) return '${(hz / 1000).toStringAsFixed(0)} kHz';
    return '$hz Hz';
  }
}

String _formatFrequency(int hz) {
  if (hz >= 1000) return '${(hz / 1000).toStringAsFixed(1)} kHz';
  return '$hz Hz';
}
