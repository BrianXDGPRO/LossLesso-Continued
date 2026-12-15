import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../domain/entities/navidrome_models.dart';
import '../providers/navidrome_provider.dart';
import 'navidrome_page.dart';

enum NavidromeDetailKind { album, artist, playlist }

class NavidromeDetailPage extends ConsumerStatefulWidget {
  const NavidromeDetailPage({
    super.key,
    required this.kind,
    required this.itemId,
  });

  final NavidromeDetailKind kind;
  final String itemId;

  @override
  ConsumerState<NavidromeDetailPage> createState() => _NavidromeDetailPageState();
}

class _NavidromeDetailPageState extends ConsumerState<NavidromeDetailPage> {
  bool _loading = true;
  String? _error;
  NavidromeAlbum? _album;
  NavidromeArtist? _artist;
  NavidromePlaylist? _playlist;
  List<NavidromeAlbum> _artistAlbums = const [];
  List<NavidromeTrack> _tracks = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cfg = ref.read(navidromeControllerProvider).config;
    if (cfg == null) {
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(context)!.navidromeNotConfigured;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = ref.read(navidromeApiServiceProvider);
      switch (widget.kind) {
        case NavidromeDetailKind.album:
          final res = await api.getAlbum(cfg, widget.itemId);
          if (!mounted) return;
          setState(() {
            _album = res.album;
            _tracks = res.tracks;
            _loading = false;
          });
          break;
        case NavidromeDetailKind.artist:
          final res = await api.getArtist(cfg, widget.itemId);
          if (!mounted) return;
          setState(() {
            _artist = res.artist;
            _artistAlbums = res.albums;
            _loading = false;
          });
          break;
        case NavidromeDetailKind.playlist:
          final res = await api.getPlaylist(cfg, widget.itemId);
          if (!mounted) return;
          setState(() {
            _playlist = res.playlist;
            _tracks = res.tracks;
            _loading = false;
          });
          break;
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ndState = ref.watch(navidromeControllerProvider);
    final controller = ref.read(navidromeControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    final title = _album?.name ?? _artist?.name ?? _playlist?.name ?? 'Navidrome';

    return AppScaffold(
      title: title,
      showMiniPlayer: true,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(onPressed: _load, child: Text(l10n.retry)),
                      ],
                    ),
                  ),
                )
              : widget.kind == NavidromeDetailKind.artist
                  ? ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (_artist != null)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  NetworkArtwork(
                                    url: controller.coverUrlFor(_artist!.coverArt),
                                    size: 72,
                                    borderRadius: 36,
                                    icon: Icons.person_rounded,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(_artist!.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                                        const SizedBox(height: 4),
                                        Text(l10n.albumsCount(_artistAlbums.length)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        ..._artistAlbums.map(
                          (a) => Card(
                            child: ListTile(
                              leading: NetworkArtwork(url: controller.coverUrlFor(a.coverArt), size: 48, borderRadius: 10),
                              title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                              subtitle: Text('${a.year ?? ''} • ${l10n.tracksCount(a.songCount)}'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.push('/navidrome/album/${a.id}'),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                NetworkArtwork(
                                  url: controller.coverUrlFor(_album?.coverArt ?? _playlist?.coverArt),
                                  size: 88,
                                  borderRadius: 16,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _album?.name ?? _playlist?.name ?? '',
                                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _album != null
                                            ? '${_album!.artist}${_album!.year != null ? ' • ${_album!.year}' : ''}'
                                            : l10n.songsCount(_tracks.length),
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
                                        ),
                                      ),
                                      if (_album?.genre != null) ...[
                                        const SizedBox(height: 6),
                                        Chip(
                                          label: Text(_album!.genre!, style: const TextStyle(fontSize: 11)),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._tracks.map(
                          (t) => NavidromeTrackTile(
                            track: t,
                            coverUrl: controller.coverUrlFor(t.coverArt),
                            downloadProgress: ndState.downloadProgressByTrackId[t.id],
                            onStream: () {
                              ref.read(activeStreamingTrackProvider.notifier).state = t;
                              context.push('/navidrome/stream/${t.id}');
                            },
                            onAnalyze: () async {
                              final song = await controller.importTrackToLibrary(t);
                              if (song != null && context.mounted) {
                                context.push('/spectrogram/${song.id}');
                              }
                            },
                            onImport: () async {
                              final song = await controller.importTrackToLibrary(t);
                              if (song != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l10n.importedOffline(song.title))),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }
}
