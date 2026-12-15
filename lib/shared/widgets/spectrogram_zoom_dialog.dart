import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../features/library/domain/entities/song.dart';
import '../../features/player/presentation/providers/global_player_provider.dart';
import '../../features/spectrogram/domain/fft_engine.dart';
import '../../features/spectrogram/domain/spectrogram_service.dart';
import '../../features/spectrogram/presentation/spectrogram_colormap.dart';
import '../../features/spectrogram/presentation/spectrogram_preferences_provider.dart';
import '../../features/spectrogram/presentation/widgets/interactive_spectrogram_view.dart';

class SpectrogramZoomDialog extends StatelessWidget {
  const SpectrogramZoomDialog({
    super.key,
    required this.title,
    required this.streamLabel,
    required this.child,
  });

  final String title;
  final String streamLabel;
  final Widget child;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String streamLabel,
    required Widget child,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (dialogContext) => SpectrogramZoomDialog(
        title: title,
        streamLabel: streamLabel,
        child: child,
      ),
    );
  }

  static Future<void> showStudio(
    BuildContext context, {
    required String title,
    required String streamLabel,
    required String streamHeader,
    required SpectrogramResult result,
    required int initialChannelMode,
    required SpectrogramColormap initialColormap,
    required double initialMinDb,
    required bool initialLogFreqScale,
    bool initialShowPlaybackLine = true,
    bool showCutoffLine = true,
    FftWindowType windowType = FftWindowType.hann,
    Song? song,
    String? sourceFilePath,
    VoidCallback? onExportPng,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Spectrogram Studio',
      barrierColor: Colors.black,
      pageBuilder: (dialogContext, _, __) => _StudioSpectrogramFullscreen(
        title: title,
        streamLabel: streamLabel,
        streamHeader: streamHeader,
        result: result,
        initialChannelMode: initialChannelMode,
        initialColormap: initialColormap,
        initialMinDb: initialMinDb,
        initialLogFreqScale: initialLogFreqScale,
        initialShowPlaybackLine: initialShowPlaybackLine,
        showCutoffLine: showCutoffLine,
        windowType: windowType,
        song: song,
        sourceFilePath: sourceFilePath,
        onExportPng: onExportPng,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      insetPadding: const EdgeInsets.all(10),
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
                        Text(
                          title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.pinchZoomHint,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    color: Colors.white,
                  ),
                ],
              ),
            ),
            if (streamLabel.isNotEmpty)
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
                  constrained: true,
                  minScale: 1.0,
                  maxScale: 8.0,
                  panEnabled: true,
                  scaleEnabled: true,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: RepaintBoundary(child: child),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudioSpectrogramFullscreen extends ConsumerStatefulWidget {
  const _StudioSpectrogramFullscreen({
    required this.title,
    required this.streamLabel,
    required this.streamHeader,
    required this.result,
    required this.initialChannelMode,
    required this.initialColormap,
    required this.initialMinDb,
    required this.initialLogFreqScale,
    this.initialShowPlaybackLine = true,
    this.showCutoffLine = true,
    this.windowType = FftWindowType.hann,
    this.song,
    this.sourceFilePath,
    this.onExportPng,
  });

  final String title;
  final String streamLabel;
  final String streamHeader;
  final SpectrogramResult result;
  final int initialChannelMode;
  final SpectrogramColormap initialColormap;
  final double initialMinDb;
  final bool initialLogFreqScale;
  final bool initialShowPlaybackLine;
  final bool showCutoffLine;
  final FftWindowType windowType;
  final Song? song;
  final String? sourceFilePath;
  final VoidCallback? onExportPng;

  @override
  ConsumerState<_StudioSpectrogramFullscreen> createState() => _StudioSpectrogramFullscreenState();
}

class _StudioSpectrogramFullscreenState extends ConsumerState<_StudioSpectrogramFullscreen> {
  final GlobalKey<InteractiveSpectrogramViewState> _viewKey = GlobalKey();
  late int _channelMode;
  late SpectrogramColormap _colormap;
  late double _minDb;
  late bool _logFreqScale;
  late bool _showPlaybackLine;
  late bool _showCutoffLine;
  bool _crosshair = false;
  bool _landscape = false;
  double _zoom = 1.0;

  @override
  void initState() {
    super.initState();
    _channelMode = widget.initialChannelMode;
    _colormap = widget.initialColormap;
    _minDb = widget.initialMinDb;
    _logFreqScale = widget.initialLogFreqScale;
    _showPlaybackLine = widget.initialShowPlaybackLine;
    _showCutoffLine = widget.showCutoffLine;
  }

  @override
  void dispose() {
    if (_landscape) {
      SystemChrome.setPreferredOrientations(const []);
    }
    super.dispose();
  }

  Future<void> _toggleOrientation() async {
    final next = !_landscape;
    setState(() => _landscape = next);
    if (next) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      await SystemChrome.setPreferredOrientations(const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasStereo = widget.result.channelMatrices.length > 1;
    final playerState = ref.watch(globalPlayerProvider);
    final playerCtrl = ref.read(globalPlayerProvider.notifier);
    final isThisSongActive = widget.song != null && playerState.currentTrack?.matchesSong(widget.song!) == true;
    final isThisSongPlaying = isThisSongActive && playerState.isPlaying;
    return Scaffold(
      backgroundColor: const Color(0xFF04060A),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                    tooltip: l10n.close,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00C2A8).withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFF00C2A8).withValues(alpha: 0.45)),
                              ),
                              child: Text(
                                '${_zoom.toStringAsFixed(1)}x',
                                style: const TextStyle(
                                  color: Color(0xFF00E5C3),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.streamLabel.isNotEmpty)
                          Text(
                            widget.streamLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white54, fontSize: 11),
                          ),
                      ],
                    ),
                  ),
                  if (widget.song != null)
                    IconButton(
                      onPressed: () {
                        if (isThisSongActive) {
                          playerCtrl.togglePlayPause();
                        } else {
                          playerCtrl.loadLocalSong(widget.song!, autoPlay: true);
                        }
                      },
                      icon: Icon(
                        isThisSongPlaying
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_filled_rounded,
                        color: isThisSongPlaying ? const Color(0xFF00E5C3) : Colors.white70,
                      ),
                      tooltip: isThisSongPlaying ? l10n.pauseTrack : l10n.listenTrack,
                    ),
                  IconButton(
                    onPressed: () => setState(() => _crosshair = !_crosshair),
                    icon: Icon(
                      Icons.gps_fixed_rounded,
                      color: _crosshair ? const Color(0xFF00E5C3) : Colors.white70,
                    ),
                    tooltip: l10n.inspectorTooltip,
                  ),
                  IconButton(
                    onPressed: _toggleOrientation,
                    icon: Icon(
                      _landscape ? Icons.screen_lock_portrait : Icons.screen_rotation_rounded,
                      color: Colors.white70,
                    ),
                    tooltip: l10n.rotateScreen,
                  ),
                  if (widget.onExportPng != null)
                    IconButton(
                      onPressed: widget.onExportPng,
                      icon: const Icon(Icons.share_rounded, color: Colors.white70),
                      tooltip: l10n.exportHdPng,
                    ),
                ],
              ),
            ),
            // Studio interactive toolbar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  _ToolBtn(
                    icon: Icons.zoom_in_rounded,
                    label: '+Zoom',
                    onTap: () => _viewKey.currentState?.zoomBy(1.6),
                  ),
                  const SizedBox(width: 6),
                  _ToolBtn(
                    icon: Icons.zoom_out_rounded,
                    label: '-Zoom',
                    onTap: () => _viewKey.currentState?.zoomBy(1 / 1.6),
                  ),
                  const SizedBox(width: 6),
                  _ToolBtn(
                    icon: Icons.fit_screen_rounded,
                    label: '1x',
                    onTap: () => _viewKey.currentState?.resetZoom(),
                  ),
                  if (_zoom >= 1.8 && widget.sourceFilePath != null && widget.result.isRealFrequency) ...[
                    const SizedBox(width: 6),
                    _ToolBtn(
                      icon: Icons.hd_rounded,
                      label: 'Re-FFT HD',
                      active: true,
                      onTap: () => _viewKey.currentState?.triggerHdRefinement(),
                    ),
                  ],
                  const SizedBox(width: 10),
                  _ToolBtn(
                    icon: Icons.show_chart_rounded,
                    label: _logFreqScale ? l10n.scaleLogShort : l10n.scaleLinearShort,
                    active: _logFreqScale,
                    onTap: () => setState(() => _logFreqScale = !_logFreqScale),
                  ),
                  const SizedBox(width: 6),
                  _ToolBtn(
                    icon: Icons.linear_scale_rounded,
                    label: l10n.playbackSyncLine,
                    active: _showPlaybackLine,
                    onTap: () {
                      final next = !_showPlaybackLine;
                      setState(() => _showPlaybackLine = next);
                      ref.read(spectrogramPreferencesProvider.notifier).setShowPlaybackLine(next);
                    },
                  ),
                  const SizedBox(width: 6),
                  _ToolBtn(
                    icon: Icons.horizontal_rule_rounded,
                    label: l10n.cutoffLineChip,
                    active: _showCutoffLine,
                    onTap: () {
                      final next = !_showCutoffLine;
                      setState(() => _showCutoffLine = next);
                      ref.read(spectrogramPreferencesProvider.notifier).setShowCutoffLine(next);
                    },
                  ),
                  const SizedBox(width: 6),
                  if (hasStereo) ...[
                    for (final ch in const [(0, 'L'), (1, 'R'), (-1, 'L+R')]) ...[
                      _ToolBtn(
                        label: ch.$2,
                        active: _channelMode == ch.$1,
                        onTap: () => setState(() => _channelMode = ch.$1),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                  for (final cmap in SpectrogramColormap.values) ...[
                    _ToolBtn(
                      label: cmap.localizedLabel(l10n),
                      active: _colormap == cmap,
                      onTap: () => setState(() => _colormap = cmap),
                    ),
                    const SizedBox(width: 6),
                  ],
                  for (final db in [
                    (-120.0, l10n.realDbShort),
                    (-100.0, '-100dB'),
                    (-90.0, l10n.contrastDbShort),
                  ]) ...[
                    _ToolBtn(
                      label: db.$2,
                      active: _minDb == db.$1,
                      onTap: () => setState(() => _minDb = db.$1),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: InteractiveSpectrogramView(
                  key: _viewKey,
                  result: widget.result,
                  channelMode: _channelMode,
                  colormap: _colormap,
                  minDb: _minDb,
                  logFreqScale: _logFreqScale,
                  streamHeader: widget.streamHeader,
                  sourceFilePath: widget.sourceFilePath,
                  interactive: true,
                  crosshairEnabled: _crosshair,
                  showCutoffLine: _showCutoffLine,
                  cutoffPrefix: l10n.cutoffPrefix,
                  windowType: widget.windowType,
                  showPlaybackLine: _showPlaybackLine && isThisSongActive,
                  playbackPositionListenable: playerCtrl.smoothPosition,
                  playbackDurationSeconds: isThisSongActive && playerState.durationSeconds > 0
                      ? playerState.durationSeconds
                      : widget.result.durationSeconds,
                  onZoomChanged: (z) {
                    if (mounted && (z - _zoom).abs() > 0.05) {
                      setState(() => _zoom = z);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolBtn extends StatelessWidget {
  const _ToolBtn({
    this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF00C2A8).withValues(alpha: 0.22) : const Color(0xFF121822),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? const Color(0xFF00E5C3) : Colors.white12,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: active ? const Color(0xFF00E5C3) : Colors.white70),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: active ? const Color(0xFF00E5C3) : Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
