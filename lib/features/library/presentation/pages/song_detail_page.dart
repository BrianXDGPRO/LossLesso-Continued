import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../../../shared/widgets/spectrogram_zoom_dialog.dart';
import '../../domain/entities/song.dart';
import '../../domain/entities/spectrogram_cache.dart';
import '../../../fidelity_analysis/domain/fidelity_analysis.dart';
import '../providers/library_controller.dart';
import 'package:losslesso/l10n/app_localizations.dart';

class SongDetailPage extends ConsumerStatefulWidget {
  const SongDetailPage({super.key, required this.songId});

  final String songId;

  @override
  ConsumerState<SongDetailPage> createState() => _SongDetailPageState();
}

class _SongDetailPageState extends ConsumerState<SongDetailPage> {
  bool _isConvertingDsf = false;
  String? _dsfError;

  @override
  void dispose() {
    final tempWavPath = ref.read(dsfTempWavProvider(widget.songId));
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

  bool _isDsf(Song song) => song.format.toLowerCase() == 'dsf';

  /// Converts DSF to temp WAV on demand (not on page load)
  Future<bool> _ensureDsfConverted(Song song) async {
    if (!_isDsf(song)) return true; // Not DSF, nothing to do

    // Check if already converted
    final existing = ref.read(dsfTempWavProvider(widget.songId));
    if (existing != null && File(existing).existsSync()) return true;

    setState(() {
      _isConvertingDsf = true;
      _dsfError = null;
    });

    try {
      final tempWavPath = await ref
          .read(dsfConverterServiceProvider)
          .convertDsfToTempWav(song.filePath);

      if (!mounted) return false;

      if (tempWavPath != null) {
        ref.read(dsfTempWavProvider(widget.songId).notifier).state = tempWavPath;
        setState(() => _isConvertingDsf = false);
        return true;
      } else {
        setState(() {
          _isConvertingDsf = false;
          _dsfError = 'No se pudo convertir el archivo DSF';
        });
        return false;
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConvertingDsf = false;
          _dsfError = 'Error al convertir DSF: $e';
        });
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(libraryControllerProvider);
    final controller = ref.read(libraryControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    Song? song;
    for (final item in state.songs) {
      if (item.id == widget.songId) {
        song = item;
        break;
      }
    }

    if (song == null) {
      return Scaffold(body: Center(child: Text(l10n.songNotFound)));
    }

    final currentSong = song;
    final analysis = state.latestBySongId[currentSong.id];

    return AppScaffold(
      title: l10n.audioDetail,
      body: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            PremiumSectionHeader(title: currentSong.title, subtitle: currentSong.fileName),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatChip(label: l10n.formatLabel, value: currentSong.format.toUpperCase()),
                _StatChip(label: l10n.size, value: '${(currentSong.fileSize / (1024 * 1024)).toStringAsFixed(2)} MB'),
                _StatChip(label: 'Sample rate', value: '${currentSong.sampleRate ?? '-'} Hz'),
                _StatChip(label: 'Bitrate', value: '${currentSong.bitrate ?? '-'} kbps'),
                _StatChip(label: l10n.channelsLabel, value: '${currentSong.channels ?? '-'}'),
                _StatChip(label: 'Bit depth', value: '${currentSong.bitDepth ?? '-'} bit'),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.localPath, style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(currentSong.filePath, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FutureBuilder<SpectrogramCache?>(
              future: ref.read(songRepositoryProvider).getSpectrogramCacheBySongId(currentSong.id),
              builder: (context, snapshot) {
                final cache = snapshot.data;
                final cachePath = cache?.cachePath;
                if (cachePath == null || !File(cachePath).existsSync()) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        l10n.noPngSavedYet,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  );
                }

                final pngPath = cachePath;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.spectrogramPng, style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(pngPath),
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => SizedBox(
                              height: 140,
                              child: Center(child: Text(l10n.couldNotLoadPng)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(pngPath, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                SpectrogramZoomDialog.show(
                                  context,
                                  title: l10n.savedPng,
                                  streamLabel: '',
                                  child: Image.file(File(pngPath), fit: BoxFit.contain),
                                );
                              },
                              icon: const Icon(Icons.visibility),
                              label: Text(l10n.view),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                try {
                                  final exportedPath = await ref
                                      .read(localFileServiceProvider)
                                      .exportFileToDevice(
                                        pngPath,
                                        targetFileName: '${currentSong.title}_spectrogram.png',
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
                              icon: const Icon(Icons.download),
                              label: Text(l10n.download),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                await Share.shareXFiles(
                                  [XFile(pngPath)],
                                  text: 'Spectrogram PNG - ${currentSong.title}',
                                );
                              },
                              icon: const Icon(Icons.share),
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
            const SizedBox(height: 14),
            if (analysis != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.latestAnalysis, style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text('${l10n.score}: ${analysis.fidelityScore.toStringAsFixed(1)} / 100'),
                      Text('${l10n.classificationLabel}: ${analysis.fidelityLabel.displayName}'),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            if (_isDsf(currentSong))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.tertiaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Theme.of(context).colorScheme.tertiary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.dsfPlaybackWarning,
                          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_dsfError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(_dsfError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: _isConvertingDsf ? null : () => context.push('/player/${currentSong.id}'),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(l10n.play),
                ),
                FilledButton.icon(
                  onPressed: _isConvertingDsf ? null : () async {
                    if (_isDsf(currentSong)) {
                      final ok = await _ensureDsfConverted(currentSong);
                      if (!ok || !context.mounted) return;
                    }
                    context.push('/spectrogram/${currentSong.id}');
                  },
                  icon: _isConvertingDsf ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.bar_chart),
                  label: Text(_isConvertingDsf ? l10n.mappingPcm : l10n.spectrogram),
                ),
                FilledButton.icon(
                  onPressed: _isConvertingDsf ? null : () async {
                    if (_isDsf(currentSong)) {
                      final ok = await _ensureDsfConverted(currentSong);
                      if (!ok || !context.mounted) return;
                    }
                    final result = await controller.analyzeSong(currentSong);
                    if (result != null && context.mounted) {
                      context.push('/analysis/${currentSong.id}');
                    }
                  },
                  icon: _isConvertingDsf ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.analytics),
                  label: Text(_isConvertingDsf ? l10n.converting : l10n.analyze),
                ),
              ],
            ),
          ],
        ),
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
    return Container(
      constraints: const BoxConstraints(minWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
