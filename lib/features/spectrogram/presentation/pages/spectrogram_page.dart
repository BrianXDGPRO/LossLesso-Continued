import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/spectrogram_zoom_dialog.dart';
import '../../../library/domain/entities/song.dart';
import '../../../library/domain/entities/spectrogram_cache.dart';
import '../../../library/presentation/providers/library_controller.dart';
import '../../../player/presentation/providers/global_player_provider.dart';
import '../../domain/fft_engine.dart';
import '../../domain/spectrogram_service.dart';
import '../spectrogram_colormap.dart';
import '../spectrogram_export.dart';
import '../spectrogram_preferences_provider.dart';
import '../widgets/interactive_spectrogram_view.dart';

class SpectrogramPage extends ConsumerStatefulWidget {
  const SpectrogramPage({super.key, required this.songId});

  final String songId;

  @override
  ConsumerState<SpectrogramPage> createState() => _SpectrogramPageState();
}

class _SpectrogramPageState extends ConsumerState<SpectrogramPage> {
  SpectrogramResult? _result;
  Song? _song;
  String? _error;
  String? _cachedImagePath;
  String? _analysisSourcePath;

  int _channelMode = 0; // 0 = L, 1 = R, -1 = L+R
  late SpectrogramColormap _colormap;
  late double _minDb;
  late bool _logFreqScale;
  late bool _showPlaybackLine;
  late bool _showCutoffLine;
  late FftWindowType _windowType;
  bool _showEvidence = false;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(spectrogramPreferencesProvider);
    _colormap = prefs.colormap;
    _minDb = prefs.minDb;
    _logFreqScale = prefs.logFreqScale;
    _showPlaybackLine = prefs.showPlaybackLine;
    _showCutoffLine = prefs.showCutoffLine;
    _windowType = prefs.windowType;
    _load();
  }

  Future<void> _load({bool forceRegenerate = false}) async {
    try {
      final state = ref.read(libraryControllerProvider);
      final repo = ref.read(songRepositoryProvider);
      Song? song = state.songs.where((s) => s.id == widget.songId).firstOrNull;
      song ??= await repo.getSongById(widget.songId);

      if (song == null) {
        if (mounted) {
          setState(() => _error = AppLocalizations.of(context)!.songNotFound);
        }
        return;
      }

      final existingCache = forceRegenerate ? null : await repo.getSpectrogramCacheBySongId(song.id);
      SpectrogramResult? result;
      int existingPngVersion = 1;
      if (existingCache?.matrixJson != null && existingCache!.matrixJson!.isNotEmpty) {
        try {
          final meta = jsonDecode(existingCache.matrixJson!) as Map<String, dynamic>;
          existingPngVersion = (meta['pngVersion'] as num?)?.toInt() ?? 1;
        } catch (_) {}
        result = await _deserializeSpectrogramResult(existingCache.matrixJson!);
      }

      final rebuiltFromAudio = result == null;
      final forceRebuild = forceRegenerate || rebuiltFromAudio;
      final forcePngRebuild = forceRebuild || existingPngVersion < 2;

      final dsfTempWav = ref.read(dsfTempWavProvider(song.id));
      final pathToAnalyze = dsfTempWav ?? song.filePath;
      _analysisSourcePath = pathToAnalyze;

      final prefs = ref.read(spectrogramPreferencesProvider);
      result ??= await ref.read(spectrogramServiceProvider).generateMatrix(
            pathToAnalyze,
            preferredSampleRate: song.sampleRate,
            timeColumns: prefs.hdResolution ? SpectrogramService.defaultTimeColumns : 960,
            freqRows: prefs.hdResolution ? SpectrogramService.defaultFreqRows : 512,
            windowType: prefs.windowType,
          );

      final resolved = result;

      // Update inaccurate fallback metadata if real sampleRate/duration were discovered
      if (resolved.sampleRate != null && resolved.sampleRate! > 0 && song.sampleRate != resolved.sampleRate) {
        song = song.copyWith(
          sampleRate: resolved.sampleRate,
          durationMs: song.durationMs ?? (resolved.durationSeconds * 1000).round(),
          updatedAt: DateTime.now(),
        );
        await repo.upsertSong(song);
        ref.read(libraryControllerProvider.notifier).load();
      }

      final appDir = await getApplicationDocumentsDirectory();
      final spectrogramDir = Directory(p.join(appDir.path, 'spectrograms'));
      if (!await spectrogramDir.exists()) {
        await spectrogramDir.create(recursive: true);
      }

      final specBinaryPath = p.join(spectrogramDir.path, '${song.id}.spec');
      if (forceRebuild || !await File(specBinaryPath).exists()) {
        await File(specBinaryPath).writeAsBytes(resolved.encodeBinaryGzip(), flush: true);
      }

      final pngPath = await _ensureSpectrogramPng(
        song: song,
        result: resolved,
        currentPath: forcePngRebuild ? null : existingCache?.cachePath,
        spectrogramDir: spectrogramDir,
      );

      await repo.saveSpectrogramCache(
        SpectrogramCache(
          id: existingCache?.id ?? const Uuid().v4(),
          songId: song.id,
          generatedAt: DateTime.now(),
          cachePath: pngPath,
          matrixJson: _serializeMetadata(resolved, specBinaryPath),
        ),
      );
      ref.invalidate(spectrogramCacheProvider(song.id));

      if (mounted) {
        setState(() {
          _song = song;
          _result = resolved;
          _cachedImagePath = pngPath;
          if (resolved.channelMatrices.length < 2 && _channelMode == 1) {
            _channelMode = 0;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _error = '${l10n.couldNotGenerateSpectrogram} $e';
        });
      }
    }
  }

  String _serializeMetadata(SpectrogramResult result, String specBinaryPath) {
    return jsonEncode({
      'formatVersion': 3,
      'pngVersion': 2,
      'specBinaryPath': specBinaryPath,
      'rows': result.rows,
      'cols': result.cols,
      'isRealFrequency': result.isRealFrequency,
      'description': result.description,
      'sampleRate': result.sampleRate,
      'maxFrequencyHz': result.maxFrequencyHz,
      'durationSeconds': result.durationSeconds,
      'feedback': result.feedback,
      'estimatedCutoffHz': result.estimatedCutoffHz,
      'autoVerdict': result.autoVerdict.key,
      'confidence': result.confidence,
      'shortSummary': result.shortSummary,
      'realEvidence': result.realEvidence,
      'fakeEvidence': result.fakeEvidence,
    });
  }

  Future<SpectrogramResult?> _deserializeSpectrogramResult(String raw) async {
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      if (map['formatVersion'] == 3) {
        final specPath = map['specBinaryPath'] as String?;
        final rows = map['rows'] as int?;
        final cols = map['cols'] as int?;
        if (specPath == null || rows == null || cols == null) return null;
        final file = File(specPath);
        if (!await file.exists()) return null;
        final gzipped = await file.readAsBytes();
        final channels = SpectrogramResult.decodeBinaryChannels(gzipped, rows, cols);
        if (channels == null || channels.isEmpty) return null;

        return SpectrogramResult(
          channelMatrices: channels,
          rows: rows,
          cols: cols,
          isRealFrequency: map['isRealFrequency'] as bool? ?? false,
          description: map['description'] as String? ?? 'Espectrograma cargado desde caché local.',
          sampleRate: map['sampleRate'] as int?,
          maxFrequencyHz: map['maxFrequencyHz'] as int? ?? 22050,
          durationSeconds: (map['durationSeconds'] as num?)?.toDouble() ?? 60.0,
          feedback: map['feedback'] as String? ?? '',
          estimatedCutoffHz: map['estimatedCutoffHz'] as int? ?? 0,
          autoVerdict: AuthenticityVerdict.fromKey(map['autoVerdict'] as String?),
          confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
          shortSummary: map['shortSummary'] as String? ?? '',
          realEvidence: ((map['realEvidence'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(),
          fakeEvidence: ((map['fakeEvidence'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(),
        );
      }
      // Legacy v1 caches are rebuilt at full resolution automatically.
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _ensureSpectrogramPng({
    required Song song,
    required SpectrogramResult result,
    required String? currentPath,
    required Directory spectrogramDir,
  }) async {
    if (currentPath != null && currentPath.isNotEmpty && await File(currentPath).exists()) {
      return currentPath;
    }
    final safeTitle = song.title.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final filePath = p.join(spectrogramDir.path, '${safeTitle}_${song.id}.png');
    final pngBytes = await SpectrogramPngExporter.renderPngBytes(
      result: result,
      channelMode: 0,
      colormap: _colormap,
      minDb: _minDb,
      logFreqScale: _logFreqScale,
      streamHeader: _buildSpekHeader(song, 0),
      width: 1600,
      height: 800,
    );
    if (pngBytes.isEmpty) return null;
    await File(filePath).writeAsBytes(pngBytes, flush: true);
    return filePath;
  }

  Future<void> _exportAndShareHighRes() async {
    if (_result == null || _song == null || _exporting) return;
    setState(() => _exporting = true);
    try {
      final pngBytes = await SpectrogramPngExporter.renderPngBytes(
        result: _result!,
        channelMode: _channelMode,
        colormap: _colormap,
        minDb: _minDb,
        logFreqScale: _logFreqScale,
        streamHeader: _buildSpekHeader(_song!, _channelMode),
        width: 2400,
        height: 1200,
      );
      if (pngBytes.isNotEmpty) {
        final tempDir = await getTemporaryDirectory();
        final safeTitle = _song!.title.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
        final outFile = File(p.join(tempDir.path, '${safeTitle}_HD_spectrogram.png'));
        await outFile.writeAsBytes(pngBytes, flush: true);
        await Share.shareXFiles([XFile(outFile.path)], text: 'Spectrogram HD - ${_song!.title}');
      } else if (_cachedImagePath != null) {
        await Share.shareXFiles([XFile(_cachedImagePath!)], text: 'Spectrogram - ${_song!.title}');
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _buildStreamLabel(int chMode) {
    final song = _song;
    if (song == null) return 'Audio Stream';
    final sr = song.sampleRate ?? (_result != null ? _result!.maxFrequencyHz * 2 : 44100);
    final bitrate = ((song.bitrate ?? 0) / 1000).round();
    final chText = chMode == -1 ? 'L+R' : (chMode == 1 ? 'Ch 2 (R)' : 'Ch 1 (L)');
    final format = song.format.toUpperCase();
    return '$chText • $format • ${bitrate > 0 ? '$bitrate kbps' : 'PCM'} • ${(sr / 1000).toStringAsFixed(1)} kHz';
  }

  String _buildSpekHeader(Song song, int chMode) {
    final sampleRate = song.sampleRate ?? 44100;
    final bitDepth = song.bitDepth ?? 16;
    final channels = song.channels ?? 2;
    final side = chMode == -1 ? 'L+R' : (chMode == 1 ? 'R' : (channels > 1 ? 'L' : 'Mono'));
    final sampleRateKhz = (sampleRate / 1000).toStringAsFixed(1);
    final winName = _windowType == FftWindowType.hann ? 'Hann' : 'Blackman-Harris';
    return '${song.title} ($side) • $sampleRateKhz kHz, $bitDepth-bit, $channels ch • W:2048, F:$winName';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final panelHeight = (size.height * 0.50).clamp(320.0, 540.0);

    return AppScaffold(
      title: l10n.spectrogram,
      showMiniPlayer: true,
      actions: [
        if (_result != null)
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l10n.recalculateFft,
            onPressed: () {
              setState(() {
                _result = null;
                _error = null;
              });
              _load(forceRegenerate: true);
            },
          ),
        if (_result != null)
          IconButton(
            icon: _exporting
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.share_rounded),
            tooltip: l10n.downloadTooltip,
            onPressed: _exportAndShareHighRes,
          ),
      ],
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_error!, textAlign: TextAlign.center),
              ),
            )
          : _result == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        l10n.waitProcessTakesTime,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                      ),
                    ],
                  ),
                )
              : _buildBody(context, l10n, panelHeight),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n, double panelHeight) {
    final res = _result!;
    final hasStereo = res.channelMatrices.length > 1;
    final verdictColor = _verdictColor(context, res.autoVerdict);
    final verdictTitle = _verdictTitle(l10n, res.autoVerdict);
    final diag = _localizedDiagnosis(l10n, res);
    final playerState = ref.watch(globalPlayerProvider);
    final playerCtrl = ref.read(globalPlayerProvider.notifier);
    final isThisSongActive = _song != null && playerState.currentTrack?.matchesSong(_song!) == true;
    final isThisSongPlaying = isThisSongActive && playerState.isPlaying;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Verdict Banner Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: verdictColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: verdictColor.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_verdictIcon(res.autoVerdict), size: 15, color: verdictColor),
                            const SizedBox(width: 6),
                            Text(
                              verdictTitle,
                              style: TextStyle(color: verdictColor, fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(res.confidence * 100).round()}% ${l10n.confidenceShort}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: res.confidence.clamp(0.05, 1.0),
                      minHeight: 5,
                      color: verdictColor,
                      backgroundColor: verdictColor.withValues(alpha: 0.15),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    diag.summary,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _MetaPill(label: l10n.maxScale, value: _formatFrequency(res.maxFrequencyHz)),
                      _MetaPill(label: l10n.estimatedCutoff, value: _formatFrequency(res.estimatedCutoffHz)),
                      _MetaPill(label: 'FFT', value: '${res.cols}×${res.rows}'),
                    ],
                  ),
                  if (diag.realEvidence.isNotEmpty || diag.fakeEvidence.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => setState(() => _showEvidence = !_showEvidence),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _showEvidence ? Icons.expand_less : Icons.expand_more,
                              size: 18,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _showEvidence ? l10n.hideTechEvidence : l10n.showTechEvidence,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_showEvidence) ...[
                      const SizedBox(height: 4),
                      for (final ev in diag.realEvidence)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text('✓ $ev', style: TextStyle(fontSize: 12, color: Colors.greenAccent.shade400)),
                        ),
                      for (final ev in diag.fakeEvidence)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text('• $ev', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72))),
                        ),
                    ],
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Studio Display Controls
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (hasStereo) ...[
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 0, label: Text('L')),
                      ButtonSegment(value: 1, label: Text('R')),
                      ButtonSegment(value: -1, label: Text('L+R')),
                    ],
                    selected: {_channelMode},
                    onSelectionChanged: (sel) => setState(() => _channelMode = sel.first),
                  ),
                  const SizedBox(width: 8),
                ],
                ChoiceChip(
                  label: Text(_logFreqScale ? l10n.scaleLog : l10n.scaleLinear),
                  selected: _logFreqScale,
                  onSelected: (v) => setState(() => _logFreqScale = v),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.linear_scale_rounded, size: 16),
                  label: Text(l10n.playbackSyncLine),
                  selected: _showPlaybackLine,
                  onSelected: (v) {
                    setState(() => _showPlaybackLine = v);
                    ref.read(spectrogramPreferencesProvider.notifier).setShowPlaybackLine(v);
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.horizontal_rule_rounded, size: 16),
                  label: Text(l10n.cutoffLineChip),
                  selected: _showCutoffLine,
                  onSelected: (v) {
                    setState(() => _showCutoffLine = v);
                    ref.read(spectrogramPreferencesProvider.notifier).setShowCutoffLine(v);
                  },
                ),
                const SizedBox(width: 8),
                for (final cmap in SpectrogramColormap.values) ...[
                  ChoiceChip(
                    label: Text(cmap.localizedLabel(l10n)),
                    selected: _colormap == cmap,
                    onSelected: (_) => setState(() => _colormap = cmap),
                  ),
                  const SizedBox(width: 6),
                ],
                for (final db in [
                  (-120.0, l10n.realDbLabel),
                  (-100.0, '-100 dB'),
                  (-90.0, l10n.contrastDbLabel),
                ]) ...[
                  ChoiceChip(
                    label: Text(db.$2),
                    selected: _minDb == db.$1,
                    onSelected: (_) => setState(() => _minDb = db.$1),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Main Interactive Vector-Crisp Spectrogram Panel
          Card(
            clipBehavior: Clip.antiAlias,
            margin: EdgeInsets.zero,
            child: Container(
              color: const Color(0xFF04060A),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 8, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _song?.title ?? 'Spectrogram',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5),
                              ),
                              Text(
                                _buildStreamLabel(_channelMode),
                                style: const TextStyle(color: Colors.white54, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        if (_song != null)
                          IconButton(
                            onPressed: () {
                              if (isThisSongActive) {
                                playerCtrl.togglePlayPause();
                              } else {
                                playerCtrl.loadLocalSong(_song!, autoPlay: true);
                              }
                            },
                            icon: Icon(
                              isThisSongPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_filled_rounded,
                              color: isThisSongPlaying ? const Color(0xFF00E5C3) : Colors.white70,
                              size: 26,
                            ),
                            tooltip: isThisSongPlaying ? l10n.pauseTrack : l10n.listenTrack,
                          ),
                        FilledButton.tonalIcon(
                          onPressed: () => _openStudioFullscreen(context),
                          icon: const Icon(Icons.fullscreen_rounded, size: 18),
                          label: Text(l10n.expandHd),
                          style: FilledButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: panelHeight,
                    width: double.infinity,
                    child: InteractiveSpectrogramView(
                      result: res,
                      channelMode: _channelMode,
                      colormap: _colormap,
                      minDb: _minDb,
                      logFreqScale: _logFreqScale,
                      streamHeader: _buildSpekHeader(_song!, _channelMode),
                      sourceFilePath: _analysisSourcePath,
                      interactive: false,
                      showCutoffLine: _showCutoffLine,
                      cutoffPrefix: l10n.cutoffPrefix,
                      windowType: _windowType,
                      showPlaybackLine: _showPlaybackLine && isThisSongActive,
                      playbackPositionListenable: playerCtrl.smoothPosition,
                      playbackDurationSeconds: isThisSongActive && playerState.durationSeconds > 0
                          ? playerState.durationSeconds
                          : res.durationSeconds,
                      onTapPreview: () => _openStudioFullscreen(context),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
                    child: Text(
                      l10n.tapGraphHint,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          _ColorMeaningCard(colormap: _colormap),
        ],
      ),
    );
  }

  Future<void> _openStudioFullscreen(BuildContext context) async {
    if (_result == null || _song == null) return;
    await SpectrogramZoomDialog.showStudio(
      context,
      title: _song!.title,
      streamLabel: _buildStreamLabel(_channelMode),
      streamHeader: _buildSpekHeader(_song!, _channelMode),
      result: _result!,
      initialChannelMode: _channelMode,
      initialColormap: _colormap,
      initialMinDb: _minDb,
      initialLogFreqScale: _logFreqScale,
      initialShowPlaybackLine: _showPlaybackLine,
      showCutoffLine: _showCutoffLine,
      windowType: _windowType,
      song: _song,
      sourceFilePath: _analysisSourcePath,
      onExportPng: _exportAndShareHighRes,
    );
    if (mounted) {
      setState(() {
        final prefs = ref.read(spectrogramPreferencesProvider);
        _showPlaybackLine = prefs.showPlaybackLine;
        _showCutoffLine = prefs.showCutoffLine;
      });
    }
  }

  Color _verdictColor(BuildContext context, AuthenticityVerdict v) {
    switch (v) {
      case AuthenticityVerdict.real:
        return const Color(0xFF00D68F);
      case AuthenticityVerdict.fake:
        return Theme.of(context).colorScheme.error;
      case AuthenticityVerdict.inconclusive:
        return Colors.amberAccent.shade400;
    }
  }

  IconData _verdictIcon(AuthenticityVerdict v) {
    switch (v) {
      case AuthenticityVerdict.real:
        return Icons.verified_rounded;
      case AuthenticityVerdict.fake:
        return Icons.warning_amber_rounded;
      case AuthenticityVerdict.inconclusive:
        return Icons.help_outline_rounded;
    }
  }

  String _verdictTitle(AppLocalizations l10n, AuthenticityVerdict v) {
    switch (v) {
      case AuthenticityVerdict.real:
        return l10n.verdictReal;
      case AuthenticityVerdict.fake:
        return l10n.verdictFake;
      case AuthenticityVerdict.inconclusive:
        return l10n.verdictInconclusive;
    }
  }

  ({String summary, List<String> realEvidence, List<String> fakeEvidence}) _localizedDiagnosis(
    AppLocalizations l10n,
    SpectrogramResult res,
  ) {
    if (!res.isRealFrequency) {
      return (
        summary: l10n.diagNoPcmSummary,
        realEvidence: [l10n.diagNoPcmRealEv],
        fakeEvidence: [l10n.diagNoPcmFakeEv],
      );
    }
    final cutoffText = _formatFrequency(res.estimatedCutoffHz);
    final maxFreqText = _formatFrequency(res.maxFrequencyHz);
    switch (res.autoVerdict) {
      case AuthenticityVerdict.fake:
        return (
          summary: l10n.diagFakeSummary(cutoffText),
          realEvidence: [l10n.diagFakeRealEv],
          fakeEvidence: [
            l10n.diagFakeEv1(cutoffText),
            l10n.diagFakeEv2(cutoffText),
            if (res.maxFrequencyHz > 24000) l10n.diagFakeEvHiRes,
          ],
        );
      case AuthenticityVerdict.real:
        return (
          summary: res.maxFrequencyHz > 24000
              ? l10n.diagRealHiResSummary(cutoffText)
              : l10n.diagRealCdSummary(cutoffText),
          realEvidence: [
            l10n.diagRealEv1(cutoffText),
            l10n.diagRealEv2,
            if (res.maxFrequencyHz > 24000) l10n.diagRealEvHiRes,
          ],
          fakeEvidence: [l10n.diagRealNoCutEv],
        );
      case AuthenticityVerdict.inconclusive:
        return (
          summary: l10n.diagIncSummary(cutoffText),
          realEvidence: [l10n.diagIncRealEv(cutoffText)],
          fakeEvidence: [l10n.diagIncFakeEv(maxFreqText)],
        );
    }
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label $value',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

class _ColorMeaningCard extends StatefulWidget {
  const _ColorMeaningCard({required this.colormap});
  final SpectrogramColormap colormap;

  @override
  State<_ColorMeaningCard> createState() => _ColorMeaningCardState();
}

class _ColorMeaningCardState extends State<_ColorMeaningCard> {
  bool _showGuide = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.colorMeaningTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
            const SizedBox(height: 8),
            Container(
              height: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: LinearGradient(
                  colors: SpectrogramColorEngine.gradientColors(widget.colormap),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.colorMeaningText,
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurface.withValues(alpha: 0.72),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () => setState(() => _showGuide = !_showGuide),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.help_outline_rounded, size: 16, color: cs.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.guideTitle,
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: cs.primary),
                      ),
                    ),
                    Icon(
                      _showGuide ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: cs.primary,
                    ),
                  ],
                ),
              ),
            ),
            if (_showGuide) ...[
              const SizedBox(height: 6),
              Text(
                l10n.guideBody,
                style: TextStyle(
                  fontSize: 11.5,
                  color: cs.onSurface.withValues(alpha: 0.78),
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatFrequency(int hz) {
  if (hz >= 1000) return '${(hz / 1000).toStringAsFixed(1)} kHz';
  return '$hz Hz';
}
