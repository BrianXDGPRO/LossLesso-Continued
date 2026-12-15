import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../../../shared/widgets/spectrogram_zoom_dialog.dart';
import '../../domain/entities/song.dart';
import '../providers/library_controller.dart';

class SongDetailPage extends ConsumerStatefulWidget {
  const SongDetailPage({super.key, required this.songId});

  final String songId;

  @override
  ConsumerState<SongDetailPage> createState() => _SongDetailPageState();
}

class _SongDetailPageState extends ConsumerState<SongDetailPage> {
  bool _isConvertingDsf = false;
  String? _dsfError;
  String? _tempWavPath;

  @override
  void dispose() {
    final tempWavPath = _tempWavPath;
    if (tempWavPath != null) {
      final f = File(tempWavPath);
      if (f.existsSync()) {
        try {
          f.deleteSync();
        } catch (_) {}
      }
    }
    super.dispose();
  }

  bool _isDsf(Song song) => song.format.toLowerCase() == 'dsf' || song.format.toLowerCase() == 'dff';

  Future<bool> _ensureDsfConverted(Song song) async {
    if (!_isDsf(song)) return true;

    final existing = ref.read(dsfTempWavProvider(widget.songId));
    if (existing != null && File(existing).existsSync()) {
      _tempWavPath = existing;
      return true;
    }

    setState(() {
      _isConvertingDsf = true;
      _dsfError = null;
    });

    try {
      final tempWavPath = await ref.read(dsfConverterServiceProvider).convertDsfToTempWav(song.filePath);
      if (!mounted) return false;

      if (tempWavPath != null) {
        _tempWavPath = tempWavPath;
        ref.read(dsfTempWavProvider(widget.songId).notifier).state = tempWavPath;
        setState(() => _isConvertingDsf = false);
        return true;
      } else {
        setState(() {
          _isConvertingDsf = false;
          _dsfError = AppLocalizations.of(context)!.dsfConvertFailed;
        });
        return false;
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConvertingDsf = false;
          _dsfError = '${AppLocalizations.of(context)!.dsfConvertError} $e';
        });
      }
      return false;
    }
  }

  String _formatDuration(int? ms) {
    if (ms == null || ms <= 0) return '-';
    final totalSec = ms ~/ 1000;
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(libraryControllerProvider);
    final controller = ref.read(libraryControllerProvider.notifier);
    final cacheAsync = ref.watch(spectrogramCacheProvider(widget.songId));
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    final song = state.songs.where((s) => s.id == widget.songId).firstOrNull;
    if (song == null) {
      return AppScaffold(
        title: l10n.audioDetail,
        showMiniPlayer: true,
        body: Center(child: Text(l10n.songNotFound)),
      );
    }

    final analysis = state.latestBySongId[song.id];
    final bitrateKbps = song.bitrate != null ? '${(song.bitrate! / 1000).round()} kbps' : '-';
    final srText = song.sampleRate != null ? '${(song.sampleRate! / 1000).toStringAsFixed(1)} kHz' : '-';

    return AppScaffold(
      title: l10n.audioDetail,
      showMiniPlayer: true,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          // Hero Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SongArtwork(song: song, size: 84, borderRadius: 18),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: (song.isHiRes
                                    ? const Color(0xFFFFB300)
                                    : song.isLossless
                                        ? cs.primary
                                        : cs.secondary)
                                .withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            song.isHiRes
                                ? 'HI-RES • ${song.format.toUpperCase()}'
                                : song.isLossless
                                    ? 'LOSSLESS • ${song.format.toUpperCase()}'
                                    : 'LOSSY • ${song.format.toUpperCase()}',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              color: song.isHiRes
                                  ? const Color(0xFFFFB300)
                                  : song.isLossless
                                      ? cs.primary
                                      : cs.secondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          song.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          song.artist ?? song.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Primary Actions
          if (_isDsf(song))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.tertiaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cs.tertiary.withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: cs.tertiary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(l10n.dsfPlaybackWarning, style: const TextStyle(fontSize: 12))),
                  ],
                ),
              ),
            ),
          if (_dsfError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(_dsfError!, style: TextStyle(color: cs.error)),
            ),

          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isConvertingDsf ? null : () => context.push('/player/${song.id}'),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l10n.play),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _isConvertingDsf
                      ? null
                      : () async {
                          if (_isDsf(song)) {
                            final ok = await _ensureDsfConverted(song);
                            if (!ok || !context.mounted) return;
                          }
                          context.push('/spectrogram/${song.id}');
                        },
                  icon: _isConvertingDsf
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.graphic_eq_rounded),
                  label: Text(_isConvertingDsf ? l10n.mappingPcm : l10n.spectrogram),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isConvertingDsf
                  ? null
                  : () async {
                      if (_isDsf(song)) {
                        final ok = await _ensureDsfConverted(song);
                        if (!ok || !context.mounted) return;
                      }
                      final result = await controller.analyzeSong(song);
                      if (result != null && context.mounted) {
                        context.push('/analysis/${song.id}');
                      }
                    },
              icon: const Icon(Icons.analytics_outlined),
              label: Text(_isConvertingDsf ? l10n.converting : l10n.analyze),
            ),
          ),

          const SizedBox(height: 14),

          // Technical Specs Grid
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _StatChip(label: 'Sample Rate', value: srText),
              _StatChip(label: 'Bitrate', value: bitrateKbps),
              _StatChip(label: 'Bit Depth', value: '${song.bitDepth ?? '-'} bit'),
              _StatChip(label: l10n.channelsLabel, value: '${song.channels ?? '-'} ch'),
              _StatChip(label: l10n.size, value: '${(song.fileSize / (1024 * 1024)).toStringAsFixed(2)} MB'),
              _StatChip(label: l10n.duration, value: _formatDuration(song.durationMs)),
            ],
          ),

          const SizedBox(height: 14),

          if (analysis != null)
            Card(
              child: ListTile(
                onTap: () => context.push('/analysis/${song.id}'),
                leading: CircleAvatar(
                  backgroundColor: cs.primary.withValues(alpha: 0.16),
                  child: Text(
                    analysis.fidelityScore.toStringAsFixed(0),
                    style: TextStyle(fontWeight: FontWeight.w900, color: cs.primary),
                  ),
                ),
                title: Text(analysis.fidelityLabel.displayName, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('${l10n.latestAnalysis} • ${analysis.heuristicVersion}'),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),

          const SizedBox(height: 8),

          // Cached Spectrogram PNG preview (reactive provider)
          cacheAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (cache) {
              final pngPath = cache?.cachePath;
              if (pngPath == null || !File(pngPath).existsSync()) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.noPngSavedYet, style: Theme.of(context).textTheme.bodyMedium),
                  ),
                );
              }
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.spectrogramPng, style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () {
                            SpectrogramZoomDialog.show(
                              context,
                              title: l10n.savedPng,
                              streamLabel: song.title,
                              child: Image.file(File(pngPath), fit: BoxFit.contain),
                            );
                          },
                          child: Image.file(
                            File(pngPath),
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => SizedBox(
                              height: 140,
                              child: Center(child: Text(l10n.couldNotLoadPng)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => context.push('/spectrogram/${song.id}'),
                            icon: const Icon(Icons.fullscreen_rounded),
                            label: Text(l10n.inspectorHd),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              try {
                                final exportedPath = await ref
                                    .read(localFileServiceProvider)
                                    .exportFileToDevice(
                                      pngPath,
                                      targetFileName: '${song.title}_spectrogram.png',
                                    );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${l10n.pngSavedToDevice}: $exportedPath')),
                                );
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${l10n.couldNotExportPng}: $e')),
                                );
                              }
                            },
                            icon: const Icon(Icons.download_rounded),
                            label: Text(l10n.download),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              await Share.shareXFiles([XFile(pngPath)], text: 'Spectrogram PNG - ${song.title}');
                            },
                            icon: const Icon(Icons.share_rounded),
                            label: Text(l10n.share),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.localPath, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(song.filePath, style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.65))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width - 46) / 2;
    return Container(
      width: width.clamp(135.0, 220.0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65)),
          ),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        ],
      ),
    );
  }
}
