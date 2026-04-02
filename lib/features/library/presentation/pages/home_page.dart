import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../providers/library_controller.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(libraryControllerProvider);
    final latestSongs = state.songs.take(6).toList();

    return AppScaffold(
      title: 'LOSSLESSO',
      showBack: false,
      bottomNavIndex: 0,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0F14), Color(0xFF111824), Color(0xFF0B0F14)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 8),
            Text(
              'Audio intelligence offline',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 30, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              'Biblioteca local, analisis de fidelidad, espectrograma y reproduccion en un solo flujo ordenado.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70, height: 1.4),
            ),
            const SizedBox(height: 20),
            PremiumSectionHeader(
              title: 'Canciones escaneadas',
              subtitle: latestSongs.isEmpty
                  ? 'Todavia no hay canciones importadas.'
                  : 'Acceso rapido a los ultimos archivos detectados.',
            ),
            if (latestSongs.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('Importa audio para empezar a construir tu historial visual.'),
                ),
              )
            else
              ...latestSongs.map(
                (song) => Card(
                  child: ListTile(
                    onTap: () => context.push('/song/${song.id}'),
                    leading: SongArtwork(song: song, size: 46, borderRadius: 12),
                    title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${song.format.toUpperCase()} • ${(song.bitrate ?? 0) ~/ 1000} kbps',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const PremiumSectionHeader(
              title: 'Historial en inicio',
              subtitle: 'Ultimos analisis sin salir de esta pantalla.',
            ),
            const _InlineHistoryPreview(),
          ],
        ),
      ),
    );
  }
}

class _InlineHistoryPreview extends ConsumerWidget {
  const _InlineHistoryPreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(libraryControllerProvider.notifier);

    return FutureBuilder(
      future: controller.loadHistory(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('Sin analisis guardados todavia.'),
            ),
          );
        }

        final visible = items.take(3).toList();
        return Column(
          children: [
            ...visible.map(
              (a) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
                    child: const Icon(Icons.analytics_outlined),
                  ),
                  title: Text(a.fidelityLabel.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Score ${a.fidelityScore.toStringAsFixed(1)} • ${a.heuristicVersion}'),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.go('/history'),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Ver historial completo'),
              ),
            ),
          ],
        );
      },
    );
  }
}
