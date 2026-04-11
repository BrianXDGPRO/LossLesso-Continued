import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../../fidelity_analysis/domain/fidelity_analysis.dart';
import '../providers/library_controller.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(libraryControllerProvider);
    final latestSongs = state.songs.take(6).toList();
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      title: 'LOSSLESSO',
      showBack: false,
      bottomNavIndex: 0,
      body: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 8),
            Text(
              l10n.audioIntelligenceOffline,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 30, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.homeSubtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 4),
            PremiumSectionHeader(
              title: l10n.scannedAudioFiles,
              subtitle: latestSongs.isEmpty
                  ? l10n.noSongsImportedYet
                  : l10n.quickAccessLatestFiles,
            ),
            if (latestSongs.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(l10n.importAudioToStart),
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
            PremiumSectionHeader(
              title: l10n.historyOnHome,
              subtitle: l10n.latestAnalysisHome,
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
    final state = ref.watch(libraryControllerProvider);
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<List<FidelityAnalysis>>(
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
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(l10n.noSavedAnalysisYet),
            ),
          );
        }

        final visible = items.take(3).toList();
        return Column(
          children: [
            ...visible.map((a) {
              final song = state.songs.where((s) => s.id == a.songId).firstOrNull;
              final songTitle = song?.title ?? l10n.unknownTrack;

              return Card(
                child: ListTile(
                  leading: song != null
                      ? SongArtwork(song: song, size: 40, borderRadius: 8)
                      : CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
                          child: const Icon(Icons.analytics_outlined),
                        ),
                  title: Text(songTitle, style: const TextStyle(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${a.fidelityLabel.displayName} • ${l10n.score} ${a.fidelityScore.toStringAsFixed(1)}'),
                ),
              );
            }),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.go('/history'),
                icon: const Icon(Icons.open_in_new),
                label: Text(l10n.seeFullHistory),
              ),
            ),
          ],
        );
      },
    );
  }
}
