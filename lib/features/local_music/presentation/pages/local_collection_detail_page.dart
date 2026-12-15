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
import 'local_music_page.dart';

enum LocalCollectionKind { album, artist, folder }

class LocalCollectionArgs {
  const LocalCollectionArgs._({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.tracks,
    this.coverTrackPath,
    this.coverFormat = '',
  });

  factory LocalCollectionArgs.album(LocalAlbum album) => LocalCollectionArgs._(
        kind: LocalCollectionKind.album,
        title: album.name,
        subtitle: album.artist,
        tracks: album.tracks,
        coverTrackPath: album.coverTrackPath,
        coverFormat: album.coverFormat,
      );

  factory LocalCollectionArgs.artist(LocalArtist artist) => LocalCollectionArgs._(
        kind: LocalCollectionKind.artist,
        title: artist.name,
        subtitle: '',
        tracks: artist.tracks,
        coverTrackPath: artist.coverTrackPath,
        coverFormat: artist.coverFormat,
      );

  factory LocalCollectionArgs.folder(LocalFolder folder) => LocalCollectionArgs._(
        kind: LocalCollectionKind.folder,
        title: folder.name,
        subtitle: folder.path,
        tracks: folder.tracks,
        coverTrackPath: folder.coverTrackPath,
        coverFormat: folder.coverFormat,
      );

  final LocalCollectionKind kind;
  final String title;
  final String subtitle;
  final List<LocalTrack> tracks;
  final String? coverTrackPath;
  final String coverFormat;
}

class LocalCollectionDetailPage extends ConsumerWidget {
  const LocalCollectionDetailPage({super.key, required this.args});

  final LocalCollectionArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final libState = ref.watch(libraryControllerProvider);
    final registeredPaths = libState.songs.map((s) => s.filePath).toSet();

    final resolvedSubtitle = args.kind == LocalCollectionKind.artist
        ? l10n.tracksCount(args.tracks.length)
        : (args.subtitle.isNotEmpty ? args.subtitle : l10n.songsCount(args.tracks.length));

    return AppScaffold(
      title: args.title,
      showMiniPlayer: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  LocalFileArtwork(
                    filePath: args.coverTrackPath,
                    format: args.coverFormat,
                    size: 84,
                    borderRadius: args.kind == LocalCollectionKind.artist ? 42 : 16,
                    icon: args.kind == LocalCollectionKind.artist
                        ? Icons.person_rounded
                        : (args.kind == LocalCollectionKind.folder
                            ? Icons.folder_rounded
                            : Icons.album_rounded),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          args.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          resolvedSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.tracksCount(args.tracks.length),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...args.tracks.map(
            (t) => LocalTrackTile(
              track: t,
              isSavedInLibrary: registeredPaths.contains(t.path),
              onPlay: () async {
                final autoPlay = ref.read(appPreferencesProvider).autoPlayOnOpen;
                await ref.read(globalPlayerProvider.notifier).loadLocalFile(
                      filePath: t.path,
                      title: t.title,
                      artist: t.artist,
                      format: t.format,
                      bitrateKbps: t.bitrateKbps,
                      durationSec: t.durationSec,
                      autoPlay: autoPlay,
                    );
                if (context.mounted) {
                  context.push('/player/active');
                }
              },
              onAnalyze: () async {
                final song = await ref
                    .read(localMusicControllerProvider.notifier)
                    .ensureRegisteredInLibrary(t);
                if (song != null && context.mounted) {
                  context.push('/spectrogram/${song.id}');
                }
              },
              onSaveToLibrary: () async {
                final song = await ref
                    .read(localMusicControllerProvider.notifier)
                    .ensureRegisteredInLibrary(t);
                if (song != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.addedToLibrary(song.title))),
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
