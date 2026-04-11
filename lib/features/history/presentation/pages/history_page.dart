import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../../library/presentation/providers/library_controller.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import '../../../../features/fidelity_analysis/domain/fidelity_analysis.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  late Future<List<FidelityAnalysis>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = ref.read(libraryControllerProvider.notifier).loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(libraryControllerProvider.notifier);
    final state = ref.watch(libraryControllerProvider);
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      title: l10n.analysisHistory,
      bottomNavIndex: 3,
      body: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: FutureBuilder(
          future: Future.microtask(() => controller.loadHistory()), // Load async correctly
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            // If there's an error or no data, we assume it's empty realistically
            final items = (snapshot.hasData && !snapshot.hasError) ? snapshot.data! : [];
            
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                PremiumSectionHeader(
                  title: l10n.savedAnalysis,
                  subtitle: l10n.checkLocalHistory,
                ),
                if (items.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l10n.noSavedAnalysis),
                    ),
                  )
                else
                  ...items.map((a) {
                    final song = state.songs.where((s) => s.id == a.songId).firstOrNull;
                    final songTitle = song?.title ?? l10n.unknownTrack;
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => context.push('/analysis/${a.songId}'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: song != null
                                ? SongArtwork(song: song, size: 46, borderRadius: 10)
                                : CircleAvatar(
                                    backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
                                    child: const Icon(Icons.analytics_outlined),
                                  ),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(songTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                const SizedBox(height: 2),
                                Text(a.fidelityLabel.name, style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary)),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('${l10n.score} ${a.fidelityScore.toStringAsFixed(1)} • ${a.heuristicVersion}'),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}
