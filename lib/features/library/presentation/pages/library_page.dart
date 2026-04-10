import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/audio_card.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../providers/library_controller.dart';

class LibraryPage extends ConsumerWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(libraryControllerProvider);
    final controller = ref.read(libraryControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      title: l10n.library,
      bottomNavIndex: 1,
      fab: FloatingActionButton.extended(
        onPressed: () => context.push('/import'),
        icon: const Icon(Icons.add),
        label: Text(l10n.importString),
      ),
      actions: [
        IconButton(onPressed: controller.load, icon: const Icon(Icons.refresh)),
      ],
      body: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PremiumSectionHeader(
                title: l10n.importedFiles,
                subtitle: l10n.allContentAvailableOffline,
              ),
              if (state.error != null) ...[
                const SizedBox(height: 8),
                Text(state.error!, style: const TextStyle(color: Colors.redAccent)),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state.songs.isEmpty
                        ? const _EmptyLibrary()
                        : ListView.separated(
                            itemCount: state.songs.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final song = state.songs[index];
                              return AudioCard(
                                song: song,
                                analysis: state.latestBySongId[song.id],
                                onTap: () => context.push('/song/${song.id}'),
                                onDelete: () => controller.deleteSong(song),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.library_music_outlined, size: 56, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(l10n.notSongsYet, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(l10n.importAudioToStartAnalysis),
            ],
          ),
        ),
      ),
    );
  }
}
