import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../../../core/preferences/app_preferences_provider.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../../library/presentation/providers/library_controller.dart';
import '../../../player/presentation/providers/global_player_provider.dart';
import '../../domain/entities/local_music_models.dart';
import '../providers/local_music_provider.dart';
import 'local_collection_detail_page.dart';

class LocalMusicPage extends ConsumerStatefulWidget {
  const LocalMusicPage({super.key});

  @override
  ConsumerState<LocalMusicPage> createState() => _LocalMusicPageState();
}

class _LocalMusicPageState extends ConsumerState<LocalMusicPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  int _selectedSection = 0; // 0: Albums, 1: Recent, 2: Artists, 3: Folders

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _playLocalTrack(LocalTrack track) async {
    final autoPlay = ref.read(appPreferencesProvider).autoPlayOnOpen;
    await ref.read(globalPlayerProvider.notifier).loadLocalFile(
          filePath: track.path,
          title: track.title,
          artist: track.artist,
          format: track.format,
          bitrateKbps: track.bitrateKbps,
          durationSec: track.durationSec,
          autoPlay: autoPlay,
        );
    if (mounted) {
      context.push('/player/active');
    }
  }

  Future<void> _analyzeLocalTrack(LocalTrack track) async {
    final song = await ref
        .read(localMusicControllerProvider.notifier)
        .ensureRegisteredInLibrary(track);
    if (song != null && mounted) {
      context.push('/spectrogram/${song.id}');
    }
  }

  Future<void> _addToLibrary(LocalTrack track) async {
    final l10n = AppLocalizations.of(context)!;
    final song = await ref
        .read(localMusicControllerProvider.notifier)
        .ensureRegisteredInLibrary(track);
    if (song != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.addedToLibrary(song.title))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(localMusicControllerProvider);
    final controller = ref.read(localMusicControllerProvider.notifier);
    final libState = ref.watch(libraryControllerProvider);
    final l10n = AppLocalizations.of(context)!;
    final registeredPaths = libState.songs.map((s) => s.filePath).toSet();

    return AppScaffold(
      title: l10n.localTab,
      showBack: false,
      actions: [
        if (state.hasFolder) ...[
          IconButton(
            onPressed: state.isScanning ? null : controller.refresh,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l10n.rescanFolderTooltip,
          ),
          IconButton(
            onPressed: controller.pickFolder,
            icon: const Icon(Icons.drive_folder_upload_rounded),
            tooltip: l10n.changeMusicFolderTooltip,
          ),
          IconButton(
            onPressed: controller.clearFolder,
            icon: const Icon(Icons.link_off_rounded),
            tooltip: l10n.clearMusicFolderTooltip,
          ),
        ] else
          IconButton(
            onPressed: controller.pickFolder,
            icon: const Icon(Icons.create_new_folder_outlined),
            tooltip: l10n.selectMusicFolderBtn,
          ),
      ],
      body: !state.hasFolder
          ? _LocalOnboarding(
              onSelectFolder: controller.pickFolder,
              onSelectQuickPath: controller.selectPath,
            )
          : _LocalCatalog(
              state: state,
              searchController: _searchCtrl,
              selectedSection: _selectedSection,
              registeredPaths: registeredPaths,
              onSectionChanged: (idx) => setState(() => _selectedSection = idx),
              onSearchChanged: controller.setSearchQuery,
              onClearSearch: () {
                _searchCtrl.clear();
                controller.setSearchQuery('');
              },
              onChangeFolder: controller.pickFolder,
              onPlayTrack: _playLocalTrack,
              onAnalyzeTrack: _analyzeLocalTrack,
              onSaveToLibrary: _addToLibrary,
            ),
    );
  }
}

class _LocalOnboarding extends StatelessWidget {
  const _LocalOnboarding({
    required this.onSelectFolder,
    required this.onSelectQuickPath,
  });

  final VoidCallback onSelectFolder;
  final ValueChanged<String> onSelectQuickPath;

  List<({String label, String path})> _quickFolders() {
    if (!Platform.isAndroid) return const [];
    const candidates = [
      ('Music', '/storage/emulated/0/Music'),
      ('Download', '/storage/emulated/0/Download'),
    ];
    return [
      for (final c in candidates)
        if (Directory(c.$2).existsSync()) (label: c.$1, path: c.$2),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final quick = _quickFolders();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cs.primary.withValues(alpha: 0.22),
                cs.secondary.withValues(alpha: 0.14),
                cs.surface,
              ],
            ),
            border: Border.all(color: cs.primary.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.folder_open_rounded, size: 32, color: cs.primary),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.localMusicHeroTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.localMusicHeroSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.4,
                      color: cs.onSurface.withValues(alpha: 0.78),
                    ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onSelectFolder,
                icon: const Icon(Icons.folder_rounded),
                label: Text(l10n.selectMusicFolderBtn),
              ),
              if (quick.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  l10n.quickFoldersLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: quick
                      .map(
                        (item) => ActionChip(
                          avatar: const Icon(Icons.folder_outlined, size: 16),
                          label: Text(item.label),
                          onPressed: () => onSelectQuickPath(item.path),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _LocalFeatureCard(
          icon: Icons.album_rounded,
          title: l10n.localFeature1Title,
          subtitle: l10n.localFeature1Sub,
        ),
        _LocalFeatureCard(
          icon: Icons.play_circle_outline_rounded,
          title: l10n.localFeature2Title,
          subtitle: l10n.localFeature2Sub,
        ),
        _LocalFeatureCard(
          icon: Icons.graphic_eq_rounded,
          title: l10n.localFeature3Title,
          subtitle: l10n.localFeature3Sub,
        ),
      ],
    );
  }
}

class _LocalFeatureCard extends StatelessWidget {
  const _LocalFeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle, style: const TextStyle(fontSize: 12.5)),
        ),
      ),
    );
  }
}

class _LocalCatalog extends StatelessWidget {
  const _LocalCatalog({
    required this.state,
    required this.searchController,
    required this.selectedSection,
    required this.registeredPaths,
    required this.onSectionChanged,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onChangeFolder,
    required this.onPlayTrack,
    required this.onAnalyzeTrack,
    required this.onSaveToLibrary,
  });

  final LocalMusicState state;
  final TextEditingController searchController;
  final int selectedSection;
  final Set<String> registeredPaths;
  final ValueChanged<int> onSectionChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onChangeFolder;
  final ValueChanged<LocalTrack> onPlayTrack;
  final ValueChanged<LocalTrack> onAnalyzeTrack;
  final ValueChanged<LocalTrack> onSaveToLibrary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final query = state.searchQuery.trim().toLowerCase();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Folder status pill (matching Navidrome server status pill)
              InkWell(
                onTap: onChangeFolder,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: cs.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.folder_rounded, size: 16, color: cs.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.rootPath ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.tracksCount(state.tracks.length),
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText: l10n.localSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.close), onPressed: onClearSearch)
                      : null,
                ),
              ),
              if (query.isEmpty) ...[
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in [
                        (0, l10n.tabAlbums),
                        (1, l10n.tabRecent),
                        (2, l10n.tabArtists),
                        (3, l10n.tabFolders),
                      ]) ...[
                        ChoiceChip(
                          label: Text(item.$2, style: const TextStyle(fontSize: 12.5)),
                          labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                          visualDensity: VisualDensity.compact,
                          selected: selectedSection == item.$1,
                          onSelected: (_) => onSectionChanged(item.$1),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (state.permissionDenied)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              l10n.folderPermissionDenied,
              style: TextStyle(color: cs.error, fontSize: 12.5),
            ),
          )
        else if (state.error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              state.error!,
              style: TextStyle(color: cs.error, fontSize: 12.5),
            ),
          ),
        Expanded(
          child: state.isScanning
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(
                        l10n.scanningLocalCount(state.scannedCount),
                        style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7)),
                      ),
                    ],
                  ),
                )
              : query.isNotEmpty
                  ? _LocalSearchResults(
                      state: state,
                      query: query,
                      registeredPaths: registeredPaths,
                      onPlayTrack: onPlayTrack,
                      onAnalyzeTrack: onAnalyzeTrack,
                      onSaveToLibrary: onSaveToLibrary,
                    )
                  : _buildSectionContent(context),
        ),
      ],
    );
  }

  Widget _buildSectionContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (state.tracks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.noLocalAudioFound, textAlign: TextAlign.center),
        ),
      );
    }

    if (selectedSection == 0) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 210,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: state.albums.length,
        itemBuilder: (context, index) {
          final album = state.albums[index];
          return _LocalAlbumGridCard(
            album: album,
            onTap: () => context.push(
              '/local/collection',
              extra: LocalCollectionArgs.album(album),
            ),
          );
        },
      );
    }

    if (selectedSection == 1) {
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: state.tracks.length,
        itemBuilder: (context, index) {
          final t = state.tracks[index];
          return LocalTrackTile(
            track: t,
            isSavedInLibrary: registeredPaths.contains(t.path),
            onPlay: () => onPlayTrack(t),
            onAnalyze: () => onAnalyzeTrack(t),
            onSaveToLibrary: () => onSaveToLibrary(t),
          );
        },
      );
    }

    if (selectedSection == 2) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: state.artists.length,
        separatorBuilder: (_, __) => const SizedBox(height: 6),
        itemBuilder: (context, index) {
          final artist = state.artists[index];
          return Card(
            child: ListTile(
              leading: LocalFileArtwork(
                filePath: artist.coverTrackPath,
                format: artist.coverFormat,
                size: 44,
                borderRadius: 22,
                icon: Icons.person_rounded,
              ),
              title: Text(artist.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${l10n.albumsCount(artist.albumCount)} • ${l10n.tracksCount(artist.tracks.length)}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(
                '/local/collection',
                extra: LocalCollectionArgs.artist(artist),
              ),
            ),
          );
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: state.folders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final folder = state.folders[index];
        return Card(
          child: ListTile(
            leading: LocalFileArtwork(
              filePath: folder.coverTrackPath,
              format: folder.coverFormat,
              size: 46,
              borderRadius: 12,
              icon: Icons.folder_rounded,
            ),
            title: Text(folder.name, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(l10n.songsCount(folder.songCount)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(
              '/local/collection',
              extra: LocalCollectionArgs.folder(folder),
            ),
          ),
        );
      },
    );
  }
}

class _LocalAlbumGridCard extends StatelessWidget {
  const _LocalAlbumGridCard({
    required this.album,
    required this.onTap,
  });

  final LocalAlbum album;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: LocalFileArtwork(
                filePath: album.coverTrackPath,
                format: album.coverFormat,
                expand: true,
                borderRadius: 0,
                icon: Icons.album_rounded,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      album.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      album.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalSearchResults extends StatelessWidget {
  const _LocalSearchResults({
    required this.state,
    required this.query,
    required this.registeredPaths,
    required this.onPlayTrack,
    required this.onAnalyzeTrack,
    required this.onSaveToLibrary,
  });

  final LocalMusicState state;
  final String query;
  final Set<String> registeredPaths;
  final ValueChanged<LocalTrack> onPlayTrack;
  final ValueChanged<LocalTrack> onAnalyzeTrack;
  final ValueChanged<LocalTrack> onSaveToLibrary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final matchingAlbums = state.albums
        .where((a) =>
            a.name.toLowerCase().contains(query) || a.artist.toLowerCase().contains(query))
        .toList();
    final matchingTracks = state.tracks
        .where((t) =>
            t.title.toLowerCase().contains(query) ||
            t.artist.toLowerCase().contains(query) ||
            t.album.toLowerCase().contains(query) ||
            t.format.toLowerCase().contains(query))
        .toList();

    if (matchingAlbums.isEmpty && matchingTracks.isEmpty) {
      return Center(child: Text(l10n.noSearchResults));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        if (matchingAlbums.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(l10n.albumsHeader, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          ),
          ...matchingAlbums.map(
            (a) => Card(
              child: ListTile(
                leading: LocalFileArtwork(
                  filePath: a.coverTrackPath,
                  format: a.coverFormat,
                  size: 44,
                  borderRadius: 10,
                ),
                title: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(a.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(
                  '/local/collection',
                  extra: LocalCollectionArgs.album(a),
                ),
              ),
            ),
          ),
        ],
        if (matchingTracks.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Text(l10n.songsHeader, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          ),
          ...matchingTracks.map(
            (t) => LocalTrackTile(
              track: t,
              isSavedInLibrary: registeredPaths.contains(t.path),
              onPlay: () => onPlayTrack(t),
              onAnalyze: () => onAnalyzeTrack(t),
              onSaveToLibrary: () => onSaveToLibrary(t),
            ),
          ),
        ],
      ],
    );
  }
}

class LocalTrackTile extends StatelessWidget {
  const LocalTrackTile({
    super.key,
    required this.track,
    required this.isSavedInLibrary,
    required this.onPlay,
    required this.onAnalyze,
    required this.onSaveToLibrary,
  });

  final LocalTrack track;
  final bool isSavedInLibrary;
  final VoidCallback onPlay;
  final VoidCallback onAnalyze;
  final VoidCallback onSaveToLibrary;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            LocalFileArtwork(
              filePath: track.path,
              format: track.format,
              size: 46,
              borderRadius: 10,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.7)),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: (track.isHiRes
                              ? const Color(0xFFFFB300)
                              : track.isLossless
                                  ? cs.primary
                                  : cs.secondary)
                          .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      track.qualityBadge,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: track.isHiRes
                            ? const Color(0xFFFFB300)
                            : track.isLossless
                                ? cs.primary
                                : cs.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onPlay,
              icon: const Icon(Icons.play_circle_fill_rounded),
              color: cs.primary,
              tooltip: l10n.play,
            ),
            IconButton(
              onPressed: onAnalyze,
              icon: const Icon(Icons.graphic_eq_rounded),
              tooltip: l10n.hdSpectrogramTooltip,
            ),
            IconButton(
              onPressed: isSavedInLibrary ? null : onSaveToLibrary,
              icon: Icon(
                isSavedInLibrary ? Icons.library_add_check_rounded : Icons.library_add_outlined,
                color: isSavedInLibrary ? const Color(0xFF00D68F) : null,
              ),
              tooltip: isSavedInLibrary ? l10n.alreadyInLibrary : l10n.saveToLibraryTooltip,
            ),
          ],
        ),
      ),
    );
  }
}
