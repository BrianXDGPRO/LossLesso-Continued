import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../../navidrome/presentation/providers/navidrome_provider.dart';
import '../providers/library_controller.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(libraryControllerProvider);
    final historyAsync = ref.watch(analysesHistoryProvider);
    final navidrome = ref.watch(navidromeControllerProvider);
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    final latestSongs = state.songs.take(6).toList();
    final losslessCount = state.songs.where((s) => s.isLossless).length;
    final analysesList = state.latestBySongId.values.toList();
    final avgScore = analysesList.isEmpty
        ? null
        : analysesList.map((a) => a.fidelityScore).reduce((a, b) => a + b) / analysesList.length;

    return AppScaffold(
      title: 'LOSSLESSO',
      showBack: false,
      actions: [
        IconButton(
          onPressed: () => context.go('/navidrome'),
          icon: Icon(
            navidrome.isConnected ? Icons.cloud_done_rounded : Icons.cloud_queue_rounded,
            color: navidrome.isConnected ? const Color(0xFF00D68F) : null,
          ),
          tooltip: 'Navidrome',
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(libraryControllerProvider.notifier).load();
          ref.invalidate(analysesHistoryProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            // Hero Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    cs.primary.withValues(alpha: 0.20),
                    cs.secondary.withValues(alpha: 0.12),
                    cs.surface,
                  ],
                ),
                border: Border.all(color: cs.primary.withValues(alpha: 0.28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'AUDIOPHILE STUDIO',
                          style: TextStyle(
                            color: cs.primary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (navidrome.isConnected)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00D68F).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.circle, size: 7, color: Color(0xFF00D68F)),
                              SizedBox(width: 5),
                              Text(
                                'Navidrome',
                                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF00D68F)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.audioIntelligenceOffline,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.homeSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.35,
                          color: cs.onSurface.withValues(alpha: 0.74),
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _HeroStat(label: l10n.tracks, value: '${state.songs.length}'),
                      const SizedBox(width: 10),
                      _HeroStat(label: 'Lossless', value: '$losslessCount'),
                      const SizedBox(width: 10),
                      _HeroStat(
                        label: l10n.avgScore,
                        value: avgScore != null ? avgScore.toStringAsFixed(0) : '--',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => context.push('/import'),
                          icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                          label: Text(l10n.importString),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.go('/navidrome'),
                          icon: const Icon(Icons.cloud_queue_rounded, size: 18),
                          label: const Text('Navidrome'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            PremiumSectionHeader(
              title: l10n.scannedAudioFiles,
              subtitle: latestSongs.isEmpty ? l10n.noSongsImportedYet : l10n.quickAccessLatestFiles,
              trailing: state.songs.isNotEmpty
                  ? TextButton(
                      onPressed: () => context.go('/library'),
                      child: Text(l10n.seeAll),
                    )
                  : null,
            ),

            if (latestSongs.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.audiotrack_rounded, color: cs.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.importAudioToStart)),
                    ],
                  ),
                ),
              )
            else
              ...latestSongs.map(
                (song) {
                  final bitrateKbps = ((song.bitrate ?? 0) / 1000).round();
                  final srKhz = song.sampleRate != null ? '${(song.sampleRate! / 1000).toStringAsFixed(1)} kHz' : '';
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      onTap: () => context.push('/song/${song.id}'),
                      leading: SongArtwork(song: song, size: 48, borderRadius: 12),
                      title: Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        [
                          song.format.toUpperCase(),
                          if (srKhz.isNotEmpty) srKhz,
                          if (bitrateKbps > 0) '$bitrateKbps kbps',
                        ].join(' • '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.graphic_eq_rounded, color: cs.primary),
                        tooltip: l10n.spectrogram,
                        onPressed: () => context.push('/spectrogram/${song.id}'),
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 18),

            PremiumSectionHeader(
              title: l10n.historyOnHome,
              subtitle: l10n.latestAnalysisHome,
              trailing: TextButton(
                onPressed: () => context.push('/history'),
                child: Text(l10n.seeFullHistory),
              ),
            ),

            historyAsync.when(
              loading: () => const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (_, __) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(l10n.noSavedAnalysisYet),
                ),
              ),
              data: (items) {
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
                  children: visible.map((a) {
                    final song = state.songs.where((s) => s.id == a.songId).firstOrNull;
                    final songTitle = song?.title ?? l10n.unknownTrack;
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        onTap: () => context.push('/analysis/${a.songId}'),
                        leading: song != null
                            ? SongArtwork(song: song, size: 42, borderRadius: 10)
                            : CircleAvatar(
                                backgroundColor: cs.primary.withValues(alpha: 0.14),
                                child: const Icon(Icons.analytics_outlined),
                              ),
                        title: Text(
                          songTitle,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text('${a.fidelityLabel.displayName} • ${l10n.score} ${a.fidelityScore.toStringAsFixed(1)}'),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: cs.surface.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: cs.onSurface.withValues(alpha: 0.65)),
            ),
          ],
        ),
      ),
    );
  }
}
