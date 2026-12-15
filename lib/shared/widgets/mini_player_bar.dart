import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../features/navidrome/presentation/providers/navidrome_provider.dart';
import '../../features/player/presentation/providers/global_player_provider.dart';
import 'song_artwork.dart';

/// Compact, unobtrusive persistent mini player shown when a local or Navidrome
/// track is active in the background.
class MiniPlayerBar extends ConsumerWidget {
  const MiniPlayerBar({super.key});

  String _fmt(Duration d) {
    final total = d.inSeconds;
    final m = total ~/ 60;
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(globalPlayerProvider);
    final track = playerState.currentTrack;
    if (track == null) {
      return const SizedBox.shrink();
    }

    final ctrl = ref.read(globalPlayerProvider.notifier);
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 740),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
          child: Material(
            elevation: 4,
            color: cs.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: cs.primary.withValues(alpha: 0.28)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                if (track.song != null) {
                  context.push('/player/${track.song!.id}');
                } else if (track.navidromeTrack != null) {
                  ref.read(activeStreamingTrackProvider.notifier).state = track.navidromeTrack;
                  context.push('/navidrome/stream/${track.navidromeTrack!.id}');
                } else if (track.filePath != null) {
                  context.push('/player/active');
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 7, 4, 7),
                    child: Row(
                      children: [
                        if (track.song != null)
                          SongArtwork(song: track.song!, size: 38, borderRadius: 8)
                        else if (track.navidromeTrack != null)
                          NetworkArtwork(url: track.coverUrl, size: 38, borderRadius: 8)
                        else
                          LocalFileArtwork(filePath: track.filePath, size: 38, borderRadius: 8),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                              ),
                              const SizedBox(height: 1),
                              ValueListenableBuilder<Duration>(
                                valueListenable: ctrl.smoothPosition,
                                builder: (context, pos, _) {
                                  final dur = playerState.duration;
                                  final timeInfo = dur.inSeconds > 0 ? ' • ${_fmt(pos)} / ${_fmt(dur)}' : '';
                                  return Text(
                                    '${track.artist}$timeInfo',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: cs.onSurface.withValues(alpha: 0.68),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        if (playerState.isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        else
                          IconButton(
                            onPressed: ctrl.togglePlayPause,
                            icon: Icon(
                              playerState.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            ),
                            color: cs.primary,
                            tooltip: playerState.isPlaying ? l10n.pauseTrack : l10n.play,
                            visualDensity: VisualDensity.compact,
                          ),
                        IconButton(
                          onPressed: ctrl.stopAndDismiss,
                          icon: const Icon(Icons.close_rounded, size: 20),
                          tooltip: l10n.miniPlayerClose,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                  ValueListenableBuilder<Duration>(
                    valueListenable: ctrl.smoothPosition,
                    builder: (context, pos, _) {
                      final totalMs = playerState.duration.inMilliseconds;
                      final frac = totalMs > 0 ? (pos.inMilliseconds / totalMs).clamp(0.0, 1.0) : 0.0;
                      return LinearProgressIndicator(
                        value: playerState.isLoading ? null : frac,
                        minHeight: 2.5,
                        backgroundColor: cs.onSurface.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
