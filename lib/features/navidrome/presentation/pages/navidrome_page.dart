import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../domain/entities/navidrome_models.dart';
import '../providers/navidrome_provider.dart';
import '../widgets/navidrome_connect_dialog.dart';

class NavidromePage extends ConsumerStatefulWidget {
  const NavidromePage({super.key});

  @override
  ConsumerState<NavidromePage> createState() => _NavidromePageState();
}

class _NavidromePageState extends ConsumerState<NavidromePage> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _searchDebounce;
  int _selectedSection = 0; // 0: Recientes, 1: Álbumes, 2: Artistas, 3: Playlists

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _searchDebounce?.cancel();
    if (val.trim().isEmpty) {
      ref.read(navidromeControllerProvider.notifier).clearSearch();
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(navidromeControllerProvider.notifier).search(val);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(navidromeControllerProvider);
    final controller = ref.read(navidromeControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      title: 'Navidrome',
      showBack: false,
      actions: [
        if (state.isConnected)
          IconButton(
            onPressed: state.isLoadingCatalog ? null : controller.refreshCatalog,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l10n.refreshCatalog,
          ),
        IconButton(
          onPressed: () => NavidromeConnectDialog.show(context),
          icon: Icon(state.isConnected ? Icons.tune_rounded : Icons.login_rounded),
          tooltip: l10n.configureServer,
        ),
      ],
      body: !state.isConnected
          ? _UnconnectedOnboarding(onConnectTap: () => NavidromeConnectDialog.show(context))
          : _ConnectedCatalog(
              state: state,
              searchController: _searchCtrl,
              selectedSection: _selectedSection,
              onSectionChanged: (idx) => setState(() => _selectedSection = idx),
              onSearchChanged: _onSearchChanged,
              onClearSearch: () {
                _searchCtrl.clear();
                controller.clearSearch();
              },
              onStreamTrack: (track) {
                ref.read(activeStreamingTrackProvider.notifier).state = track;
                context.push('/navidrome/stream/${track.id}');
              },
              onAnalyzeTrack: (track) async {
                final song = await controller.importTrackToLibrary(track);
                if (song != null && context.mounted) {
                  context.push('/spectrogram/${song.id}');
                }
              },
              onImportTrack: (track) async {
                final song = await controller.importTrackToLibrary(track);
                if (song != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.importedOffline(song.title))),
                  );
                }
              },
            ),
    );
  }
}

class _UnconnectedOnboarding extends StatelessWidget {
  const _UnconnectedOnboarding({required this.onConnectTap});

  final VoidCallback onConnectTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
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
                child: Icon(Icons.cloud_queue_rounded, size: 32, color: cs.primary),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.navidromeHeroTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.navidromeHeroSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.4,
                      color: cs.onSurface.withValues(alpha: 0.78),
                    ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onConnectTap,
                icon: const Icon(Icons.link_rounded),
                label: Text(l10n.connectNavidromeBtn),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _FeatureStepCard(
          icon: Icons.graphic_eq_rounded,
          title: l10n.navidromeFeature1Title,
          subtitle: l10n.navidromeFeature1Sub,
        ),
        _FeatureStepCard(
          icon: Icons.headphones_rounded,
          title: l10n.navidromeFeature2Title,
          subtitle: l10n.navidromeFeature2Sub,
        ),
        _FeatureStepCard(
          icon: Icons.security_rounded,
          title: l10n.navidromeFeature3Title,
          subtitle: l10n.navidromeFeature3Sub,
        ),
      ],
    );
  }
}

class _FeatureStepCard extends StatelessWidget {
  const _FeatureStepCard({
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

class _ConnectedCatalog extends ConsumerWidget {
  const _ConnectedCatalog({
    required this.state,
    required this.searchController,
    required this.selectedSection,
    required this.onSectionChanged,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onStreamTrack,
    required this.onAnalyzeTrack,
    required this.onImportTrack,
  });

  final NavidromeState state;
  final TextEditingController searchController;
  final int selectedSection;
  final ValueChanged<int> onSectionChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<NavidromeTrack> onStreamTrack;
  final ValueChanged<NavidromeTrack> onAnalyzeTrack;
  final ValueChanged<NavidromeTrack> onImportTrack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(navidromeControllerProvider.notifier);
    final cfg = state.config!;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Server status pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_done_rounded, size: 16, color: Color(0xFF00D68F)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${cfg.username}@${cfg.normalizedServerUrl.replaceFirst(RegExp(r'https?://'), '')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                    ),
                    if (cfg.serverVersion != null)
                      Text(
                        'v${cfg.serverVersion}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Search input
              TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText: l10n.navidromeSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.close), onPressed: onClearSearch)
                      : null,
                ),
              ),
              if (state.searchResult == null) ...[
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in [
                        (0, l10n.tabRecent),
                        (1, l10n.tabAlbums),
                        (2, l10n.tabArtists),
                        (3, l10n.tabPlaylists),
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
        if (state.error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              state.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12.5),
            ),
          ),
        Expanded(
          child: state.isLoadingCatalog || state.isSearching
              ? const Center(child: CircularProgressIndicator())
              : state.searchResult != null
                  ? _SearchResultsList(
                      result: state.searchResult!,
                      coverUrlBuilder: (id) => controller.coverUrlFor(id),
                      progressMap: state.downloadProgressByTrackId,
                      onStreamTrack: onStreamTrack,
                      onAnalyzeTrack: onAnalyzeTrack,
                      onImportTrack: onImportTrack,
                    )
                  : _buildSectionContent(context, controller),
        ),
      ],
    );
  }

  Widget _buildSectionContent(BuildContext context, NavidromeController controller) {
    final l10n = AppLocalizations.of(context)!;
    if (selectedSection == 0 || selectedSection == 1) {
      final albums = selectedSection == 0 ? state.recentAlbums : state.allAlbums;
      if (albums.isEmpty) {
        return Center(child: Text(l10n.noAlbumsAvailable));
      }
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 210,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: albums.length,
        itemBuilder: (context, index) {
          final album = albums[index];
          return _AlbumGridCard(
            album: album,
            coverUrl: controller.coverUrlFor(album.coverArt),
            onTap: () => context.push('/navidrome/album/${album.id}'),
          );
        },
      );
    }

    if (selectedSection == 2) {
      if (state.artists.isEmpty) {
        return Center(child: Text(l10n.noArtistsAvailable));
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: state.artists.length,
        separatorBuilder: (_, __) => const SizedBox(height: 6),
        itemBuilder: (context, index) {
          final artist = state.artists[index];
          return Card(
            child: ListTile(
              leading: NetworkArtwork(
                url: controller.coverUrlFor(artist.coverArt),
                size: 44,
                borderRadius: 22,
                icon: Icons.person_rounded,
              ),
              title: Text(artist.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(l10n.albumsCount(artist.albumCount)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/navidrome/artist/${artist.id}'),
            ),
          );
        },
      );
    }

    if (state.playlists.isEmpty) {
      return Center(child: Text(l10n.noPlaylistsAvailable));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: state.playlists.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final pl = state.playlists[index];
        return Card(
          child: ListTile(
            leading: NetworkArtwork(
              url: controller.coverUrlFor(pl.coverArt),
              size: 46,
              borderRadius: 12,
              icon: Icons.queue_music_rounded,
            ),
            title: Text(pl.name, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(l10n.songsCount(pl.songCount)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/navidrome/playlist/${pl.id}'),
          ),
        );
      },
    );
  }
}

class _AlbumGridCard extends StatelessWidget {
  const _AlbumGridCard({
    required this.album,
    required this.coverUrl,
    required this.onTap,
  });

  final NavidromeAlbum album;
  final String? coverUrl;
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
              child: NetworkArtwork(
                url: coverUrl,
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

class _SearchResultsList extends StatelessWidget {
  const _SearchResultsList({
    required this.result,
    required this.coverUrlBuilder,
    required this.progressMap,
    required this.onStreamTrack,
    required this.onAnalyzeTrack,
    required this.onImportTrack,
  });

  final NavidromeSearchResult result;
  final String? Function(String? coverArtId) coverUrlBuilder;
  final Map<String, double> progressMap;
  final ValueChanged<NavidromeTrack> onStreamTrack;
  final ValueChanged<NavidromeTrack> onAnalyzeTrack;
  final ValueChanged<NavidromeTrack> onImportTrack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (result.isEmpty) {
      return Center(child: Text(l10n.noSearchResults));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        if (result.albums.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(l10n.albumsHeader, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          ),
          ...result.albums.map(
            (a) => Card(
              child: ListTile(
                leading: NetworkArtwork(url: coverUrlBuilder(a.coverArt), size: 44, borderRadius: 10),
                title: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(a.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/navidrome/album/${a.id}'),
              ),
            ),
          ),
        ],
        if (result.songs.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Text(l10n.songsHeader, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          ),
          ...result.songs.map(
            (t) => NavidromeTrackTile(
              track: t,
              coverUrl: coverUrlBuilder(t.coverArt),
              downloadProgress: progressMap[t.id],
              onStream: () => onStreamTrack(t),
              onAnalyze: () => onAnalyzeTrack(t),
              onImport: () => onImportTrack(t),
            ),
          ),
        ],
      ],
    );
  }
}

class NavidromeTrackTile extends StatelessWidget {
  const NavidromeTrackTile({
    super.key,
    required this.track,
    required this.coverUrl,
    required this.downloadProgress,
    required this.onStream,
    required this.onAnalyze,
    required this.onImport,
  });

  final NavidromeTrack track;
  final String? coverUrl;
  final double? downloadProgress;
  final VoidCallback onStream;
  final VoidCallback onAnalyze;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final isDownloading = downloadProgress != null;
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          children: [
            Row(
              children: [
                NetworkArtwork(url: coverUrl, size: 46, borderRadius: 10),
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
                  onPressed: isDownloading ? null : onStream,
                  icon: const Icon(Icons.play_circle_fill_rounded),
                  color: cs.primary,
                  tooltip: l10n.playRawStreamTooltip,
                ),
                IconButton(
                  onPressed: isDownloading ? null : onAnalyze,
                  icon: const Icon(Icons.graphic_eq_rounded),
                  tooltip: l10n.hdSpectrogramTooltip,
                ),
                IconButton(
                  onPressed: isDownloading ? null : onImport,
                  icon: const Icon(Icons.download_for_offline_outlined),
                  tooltip: l10n.importOfflineTooltip,
                ),
              ],
            ),
            if (isDownloading) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: downloadProgress!.clamp(0.05, 1.0)),
            ],
          ],
        ),
      ),
    );
  }
}
