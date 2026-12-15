import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../../library/presentation/providers/library_controller.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(analysesHistoryProvider);
    final state = ref.watch(libraryControllerProvider);
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return AppScaffold(
      title: l10n.analysisHistory,
      showBack: true,
      showMiniPlayer: true,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(analysesHistoryProvider),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (items) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(analysesHistoryProvider);
              await ref.read(analysesHistoryProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                PremiumSectionHeader(
                  title: l10n.savedAnalysis,
                  subtitle: l10n.checkLocalHistory,
                ),
                if (items.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(l10n.noSavedAnalysis),
                    ),
                  )
                else
                  ...items.map((a) {
                    final song = state.songs.where((s) => s.id == a.songId).firstOrNull;
                    final songTitle = song?.title ?? l10n.unknownTrack;
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        onTap: () => context.push('/analysis/${a.songId}'),
                        leading: song != null
                            ? SongArtwork(song: song, size: 48, borderRadius: 12)
                            : CircleAvatar(
                                backgroundColor: cs.primary.withValues(alpha: 0.14),
                                child: const Icon(Icons.analytics_outlined),
                              ),
                        title: Text(
                          songTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        subtitle: Text(
                          '${a.fidelityLabel.displayName} • ${a.heuristicVersion}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: cs.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            a.fidelityScore.toStringAsFixed(0),
                            style: TextStyle(fontWeight: FontWeight.w900, color: cs.primary),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}
