import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../domain/entities/song.dart';
import '../../domain/entities/spectrogram_cache.dart';
import '../providers/library_controller.dart';

class SongDetailPage extends ConsumerWidget {
  const SongDetailPage({super.key, required this.songId});

  final String songId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(libraryControllerProvider);
    final controller = ref.read(libraryControllerProvider.notifier);

    Song? song;
    for (final item in state.songs) {
      if (item.id == songId) {
        song = item;
        break;
      }
    }

    if (song == null) {
      return const Scaffold(body: Center(child: Text('Cancion no encontrada')));
    }

    final currentSong = song;
    final analysis = state.latestBySongId[currentSong.id];

    return AppScaffold(
      title: 'Detalle de cancion',
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0F14), Color(0xFF101A24)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            PremiumSectionHeader(title: currentSong.title, subtitle: currentSong.fileName),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatChip(label: 'Formato', value: currentSong.format.toUpperCase()),
                _StatChip(label: 'Tamaño', value: '${(currentSong.fileSize / (1024 * 1024)).toStringAsFixed(2)} MB'),
                _StatChip(label: 'Sample rate', value: '${currentSong.sampleRate ?? '-'} Hz'),
                _StatChip(label: 'Bitrate', value: '${currentSong.bitrate ?? '-'} bps'),
                _StatChip(label: 'Canales', value: '${currentSong.channels ?? '-'}'),
                _StatChip(label: 'Bit depth', value: '${currentSong.bitDepth ?? '-'} bits'),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ruta local', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(currentSong.filePath, style: const TextStyle(color: Colors.white70)),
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
                        'No hay PNG de espectrograma guardado todavia. Abre la vista de espectrograma para generarlo automaticamente.',
                        style: const TextStyle(color: Colors.white70),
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
                        const Text('PNG de espectrograma', style: TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(pngPath),
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(
                              height: 140,
                              child: Center(child: Text('No se pudo cargar el PNG guardado.')),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(pngPath, style: const TextStyle(color: Colors.white60, fontSize: 11)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                showDialog<void>(
                                  context: context,
                                  builder: (_) => Dialog(
                                    child: InteractiveViewer(
                                      minScale: 1,
                                      maxScale: 5,
                                      child: Image.file(File(pngPath), fit: BoxFit.contain),
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.visibility),
                              label: const Text('Consultar'),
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
                                    SnackBar(content: Text('PNG guardado en dispositivo: $exportedPath')),
                                  );
                                } catch (e) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('No se pudo exportar el PNG: $e')),
                                  );
                                }
                              },
                              icon: const Icon(Icons.download),
                              label: const Text('Descargar'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                await Share.shareXFiles(
                                  [XFile(pngPath)],
                                  text: 'Spectrogram PNG - ${currentSong.title}',
                                );
                              },
                              icon: const Icon(Icons.share),
                              label: const Text('Compartir'),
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
                      const Text('Ultimo analisis', style: TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text('Score: ${analysis.fidelityScore.toStringAsFixed(1)} / 100'),
                      Text('Clasificacion: ${analysis.fidelityLabel.name}'),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => context.push('/player/${currentSong.id}'),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Reproducir'),
                ),
                FilledButton.icon(
                  onPressed: () => context.push('/spectrogram/${currentSong.id}'),
                  icon: const Icon(Icons.bar_chart),
                  label: const Text('Espectrograma'),
                ),
                FilledButton.icon(
                  onPressed: () async {
                    final result = await controller.analyzeSong(currentSong);
                    if (result != null && context.mounted) {
                      context.push('/analysis/${currentSong.id}');
                    }
                  },
                  icon: const Icon(Icons.analytics),
                  label: const Text('Analizar'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final exists = await ref.read(localFileServiceProvider).exists(currentSong.filePath);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(exists ? 'Archivo local disponible' : 'Archivo local no encontrado')));
                  },
                  icon: const Icon(Icons.verified),
                  label: const Text('Validar archivo'),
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
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
