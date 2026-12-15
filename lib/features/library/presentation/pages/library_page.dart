import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/audio_card.dart';
import '../../../player/presentation/providers/global_player_provider.dart';
import '../../domain/entities/song.dart';
import '../providers/library_controller.dart';

enum _LibraryFilter { all, lossless, hiRes, lossy, navidrome }
enum _LibrarySort { recent, title, score }

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  _LibraryFilter _filter = _LibraryFilter.all;
  _LibrarySort _sort = _LibrarySort.recent;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Song> _applyFilterAndSort(LibraryState state) {
    final q = _query.trim().toLowerCase();
    final items = state.songs.where((s) {
      if (q.isNotEmpty) {
        final match = s.title.toLowerCase().contains(q) ||
            (s.artist?.toLowerCase().contains(q) ?? false) ||
            (s.album?.toLowerCase().contains(q) ?? false) ||
            s.format.toLowerCase().contains(q);
        if (!match) return false;
      }
      switch (_filter) {
        case _LibraryFilter.all:
          return true;
        case _LibraryFilter.lossless:
          return s.isLossless;
        case _LibraryFilter.hiRes:
          return s.isHiRes;
        case _LibraryFilter.lossy:
          return !s.isLossless;
        case _LibraryFilter.navidrome:
          return s.isNavidrome;
      }
    }).toList();

    switch (_sort) {
      case _LibrarySort.recent:
        items.sort((a, b) => b.importedAt.compareTo(a.importedAt));
        break;
      case _LibrarySort.title:
        items.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case _LibrarySort.score:
        items.sort((a, b) {
          final sa = state.latestBySongId[a.id]?.fidelityScore ?? -1.0;
          final sb = state.latestBySongId[b.id]?.fidelityScore ?? -1.0;
          return sb.compareTo(sa);
        });
        break;
    }
    return items;
  }

  Future<void> _confirmDelete(BuildContext context, LibraryController controller, Song song) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteTrackTitle),
        content: Text(l10n.deleteTrackConfirm(song.title)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(globalPlayerProvider.notifier).stopIfMatchesSong(song.id);
      await controller.deleteSong(song);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(libraryControllerProvider);
    final controller = ref.read(libraryControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;
    final filtered = _applyFilterAndSort(state);

    return AppScaffold(
      title: l10n.library,
      showBack: false,
      fab: FloatingActionButton.extended(
        onPressed: state.isLoading
            ? null
            : () async {
                final songs = await controller.importMultipleAudio();
                if (songs.length == 1 && context.mounted) {
                  context.push('/song/${songs.first.id}');
                } else if (songs.length > 1 && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.tracksImportedCount(songs.length))),
                  );
                }
              },
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.importString),
      ),
      actions: [
        PopupMenuButton<_LibrarySort>(
          icon: const Icon(Icons.sort_rounded),
          tooltip: l10n.sort,
          initialValue: _sort,
          onSelected: (v) => setState(() => _sort = v),
          itemBuilder: (_) => [
            PopupMenuItem(value: _LibrarySort.recent, child: Text(l10n.sortRecent)),
            PopupMenuItem(value: _LibrarySort.title, child: Text(l10n.sortTitle)),
            PopupMenuItem(value: _LibrarySort.score, child: Text(l10n.sortScore)),
          ],
        ),
        IconButton(onPressed: controller.load, icon: const Icon(Icons.refresh_rounded)),
      ],
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l10n.searchLibraryHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in [
                    (_LibraryFilter.all, l10n.filterAll),
                    (_LibraryFilter.lossless, 'Lossless'),
                    (_LibraryFilter.hiRes, 'Hi-Res'),
                    (_LibraryFilter.lossy, 'Lossy'),
                    (_LibraryFilter.navidrome, 'Navidrome'),
                  ]) ...[
                    ChoiceChip(
                      label: Text(f.$2),
                      selected: _filter == f.$1,
                      onSelected: (_) => setState(() => _filter = f.$1),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            if (state.error != null) ...[
              const SizedBox(height: 8),
              Text(state.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 10),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : state.songs.isEmpty
                      ? const _EmptyLibrary()
                      : filtered.isEmpty
                          ? Center(child: Text(l10n.noTracksMatchFilter))
                          : RefreshIndicator(
                              onRefresh: controller.load,
                              child: ListView.separated(
                                padding: const EdgeInsets.only(bottom: 84),
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final song = filtered[index];
                                  return AudioCard(
                                    song: song,
                                    analysis: state.latestBySongId[song.id],
                                    onTap: () => context.push('/song/${song.id}'),
                                    onDelete: () => _confirmDelete(context, controller, song),
                                  );
                                },
                              ),
                            ),
            ),
          ],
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
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.library_music_outlined, size: 56, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(l10n.notSongsYet, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(l10n.importAudioToStartAnalysis, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
