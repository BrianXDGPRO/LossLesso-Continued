import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/preferences/app_preferences_provider.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../../library/domain/entities/song.dart';
import '../../../library/presentation/providers/library_controller.dart';
import '../../../local_music/presentation/providers/local_music_provider.dart';
import '../../../navidrome/domain/entities/navidrome_models.dart';
import '../../../navidrome/presentation/providers/navidrome_provider.dart';
import '../providers/global_player_provider.dart';

class PlayerPage extends ConsumerStatefulWidget {
  const PlayerPage({
    super.key,
    this.songId,
    this.navidromeTrackId,
  });

  final String? songId;
  final String? navidromeTrackId;

  @override
  ConsumerState<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends ConsumerState<PlayerPage> with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  String? _setupError;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _ensureLoaded();
      }
    });
  }

  Future<void> _ensureLoaded() async {
    final playerCtrl = ref.read(globalPlayerProvider.notifier);
    final playerState = ref.read(globalPlayerProvider);
    final autoPlay = ref.read(appPreferencesProvider).autoPlayOnOpen;

    try {
      if (widget.navidromeTrackId != null) {
        if (playerState.currentTrack?.matchesNavidromeTrackId(widget.navidromeTrackId!) == true &&
            !playerState.hasError) {
          return;
        }
        NavidromeTrack? track = ref.read(activeStreamingTrackProvider);
        if (track == null || track.id != widget.navidromeTrackId) {
          if (playerState.currentTrack?.navidromeTrack?.id == widget.navidromeTrackId) {
            track = playerState.currentTrack!.navidromeTrack;
          }
        }
        if (track == null || track.id != widget.navidromeTrackId) {
          throw Exception(AppLocalizations.of(context)!.navidromeTrackUnavailable);
        }

        final ndCtrl = ref.read(navidromeControllerProvider.notifier);
        final url = ndCtrl.streamUrlFor(track.id);
        if (url == null) {
          throw Exception(AppLocalizations.of(context)!.navidromeNotConfigured);
        }
        final coverUrl = ndCtrl.coverUrlFor(track.coverArt, size: 500);
        await playerCtrl.loadNavidromeTrack(
          track,
          streamUrl: url,
          coverUrl: coverUrl,
          autoPlay: autoPlay,
        );
        return;
      }

      if (widget.songId == null) {
        if (playerState.hasTrack) {
          return;
        }
        throw Exception(AppLocalizations.of(context)!.songNotFound);
      }

      final libState = ref.read(libraryControllerProvider);
      Song? found = libState.songs.where((s) => s.id == widget.songId).firstOrNull;
      found ??= await ref.read(songRepositoryProvider).getSongById(widget.songId!);
      if (!mounted) return;
      if (found == null) {
        throw Exception(AppLocalizations.of(context)!.songNotFound);
      }

      await playerCtrl.loadLocalSong(found, autoPlay: autoPlay);
    } catch (e) {
      if (mounted) {
        setState(() => _setupError = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) return '0:00';
    final minutes = duration.inMinutes.toString();
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _syncSpin(bool playing) {
    if (playing) {
      if (!_spinController.isAnimating) {
        _spinController.repeat();
      }
    } else {
      if (_spinController.isAnimating) {
        _spinController.stop();
      }
    }
  }

  IconData _skipBackIcon(int seconds) {
    switch (seconds) {
      case 5:
        return Icons.replay_5_rounded;
      case 30:
        return Icons.replay_30_rounded;
      case 10:
        return Icons.replay_10_rounded;
      default:
        return Icons.fast_rewind_rounded;
    }
  }

  IconData _skipForwardIcon(int seconds) {
    switch (seconds) {
      case 5:
        return Icons.forward_5_rounded;
      case 30:
        return Icons.forward_30_rounded;
      case 10:
        return Icons.forward_10_rounded;
      default:
        return Icons.fast_forward_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final ndCtrl = ref.read(navidromeControllerProvider.notifier);
    final ndState = ref.watch(navidromeControllerProvider);
    final libState = ref.watch(libraryControllerProvider);
    final appPrefs = ref.watch(appPreferencesProvider);
    final playerState = ref.watch(globalPlayerProvider);
    final playerCtrl = ref.read(globalPlayerProvider.notifier);
    final skipSec = appPrefs.skipSeconds;

    _syncSpin(playerState.isPlaying);

    if (_setupError != null) {
      return AppScaffold(
        title: l10n.player,
        body: Center(
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 64, color: cs.error),
                  const SizedBox(height: 16),
                  Text(_setupError!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (playerState.hasError) {
      final errorText = playerState.isDsfError
          ? l10n.dsfPlaybackWarning
          : '${l10n.couldNotPlay} ${playerState.rawError}';
      return AppScaffold(
        title: l10n.player,
        body: Center(
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    playerState.isDsfError ? Icons.music_off_rounded : Icons.error_outline,
                    size: 64,
                    color: cs.error,
                  ),
                  const SizedBox(height: 16),
                  Text(errorText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final track = playerState.currentTrack;
    if (playerState.isLoading || track == null) {
      return AppScaffold(
        title: l10n.player,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final song = track.song;
    final streamTrack = track.navidromeTrack;
    final existingLocalSong = streamTrack != null
        ? libState.songs.where((s) => s.navidromeId == streamTrack.id).firstOrNull
        : (song == null && track.filePath != null)
            ? libState.songs.where((s) => s.filePath == track.filePath).firstOrNull
            : null;
    final downloadProgress =
        streamTrack != null ? ndState.downloadProgressByTrackId[streamTrack.id] : null;
    final spectrogramTargetSongId = song?.id ?? existingLocalSong?.id;

    final artworkWidget = song != null
        ? SongArtwork(song: song, size: 112, borderRadius: 56)
        : streamTrack != null
            ? NetworkArtwork(
                url: track.coverUrl,
                size: 112,
                borderRadius: 56,
              )
            : LocalFileArtwork(
                filePath: track.filePath,
                size: 112,
                borderRadius: 56,
              );

    return AppScaffold(
      title: l10n.player,
      actions: [
        if (spectrogramTargetSongId != null)
          IconButton(
            onPressed: () => context.push('/spectrogram/$spectrogramTargetSongId'),
            icon: const Icon(Icons.graphic_eq_rounded),
            tooltip: l10n.spectrogram,
          ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        track.qualityBadge,
                        style: TextStyle(color: cs.primary, fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      track.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      track.artist,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 26),
                    RotationTransition(
                      turns: _spinController,
                      child: Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF101318),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.55),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                          border: Border.all(color: Colors.white12, width: 1.2),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 190,
                              height: 190,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white10),
                              ),
                            ),
                            Container(
                              width: 165,
                              height: 165,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white10),
                              ),
                            ),
                            ClipOval(child: artworkWidget),
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: Theme.of(context).scaffoldBackgroundColor,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black54, width: 2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    ValueListenableBuilder<Duration>(
                      valueListenable: playerCtrl.smoothPosition,
                      builder: (context, position, _) {
                        final duration = playerState.duration;
                        double maxVal = duration.inMilliseconds.toDouble();
                        if (maxVal <= 0) maxVal = 1.0;
                        final currentVal = position.inMilliseconds.toDouble().clamp(0.0, maxVal);

                        return Column(
                          children: [
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 4,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                overlayShape: const RoundSliderOverlayShape(overlayRadius: 15),
                              ),
                              child: Slider(
                                value: currentVal,
                                max: maxVal,
                                onChanged: (value) {
                                  playerCtrl.seek(Duration(milliseconds: value.toInt()));
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDuration(position),
                                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                                  ),
                                  Text(
                                    _formatDuration(duration),
                                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          onPressed: playerCtrl.toggleLoop,
                          icon: Icon(
                            Icons.repeat_one_rounded,
                            color: playerState.isLooping ? cs.primary : cs.onSurfaceVariant,
                          ),
                          tooltip: l10n.repeat,
                        ),
                        IconButton(
                          onPressed: () => playerCtrl.seekRelative(-skipSec),
                          icon: Icon(_skipBackIcon(skipSec), size: 30),
                          tooltip: '-${skipSec}s',
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: cs.primary,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: playerCtrl.togglePlayPause,
                            icon: Icon(playerState.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                            color: cs.onPrimary,
                            iconSize: 42,
                            padding: const EdgeInsets.all(12),
                          ),
                        ),
                        IconButton(
                          onPressed: () => playerCtrl.seekRelative(skipSec),
                          icon: Icon(_skipForwardIcon(skipSec), size: 30),
                          tooltip: '+${skipSec}s',
                        ),
                        TextButton(
                          onPressed: playerCtrl.cycleSpeed,
                          child: Text(
                            '${playerState.speed}x',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    if (song == null && streamTrack == null && track.filePath != null) ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            if (existingLocalSong != null) {
                              context.push('/spectrogram/${existingLocalSong.id}');
                              return;
                            }
                            final matchingLocal = ref
                                .read(localMusicControllerProvider)
                                .tracks
                                .where((t) => t.path == track.filePath)
                                .firstOrNull;
                            Song? registered;
                            if (matchingLocal != null) {
                              registered = await ref
                                  .read(localMusicControllerProvider.notifier)
                                  .ensureRegisteredInLibrary(matchingLocal);
                            } else {
                              registered = await ref
                                  .read(audioImportServiceProvider)
                                  .importLocalFile(track.filePath!);
                              if (registered != null) {
                                await ref.read(songRepositoryProvider).upsertSong(registered);
                                await ref.read(libraryControllerProvider.notifier).load();
                              }
                            }
                            if (registered != null && context.mounted) {
                              context.push('/spectrogram/${registered.id}');
                            }
                          },
                          icon: const Icon(Icons.graphic_eq_rounded),
                          label: Text(l10n.analyzeHdSpectrogram),
                        ),
                      ),
                    ],
                    if (streamTrack != null) ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: downloadProgress != null
                              ? null
                              : () async {
                                  if (existingLocalSong != null) {
                                    context.push('/spectrogram/${existingLocalSong.id}');
                                    return;
                                  }
                                  final imported = await ndCtrl.importTrackToLibrary(streamTrack);
                                  if (!context.mounted) return;
                                  if (imported != null) {
                                    context.push('/spectrogram/${imported.id}');
                                  } else {
                                    final err = ref.read(navidromeControllerProvider).error;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(err ?? l10n.downloadFailed)),
                                    );
                                  }
                                },
                          icon: downloadProgress != null
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.graphic_eq_rounded),
                          label: Text(
                            downloadProgress != null
                                ? l10n.downloadingProgress((downloadProgress * 100).round().clamp(0, 100))
                                : (existingLocalSong != null
                                    ? l10n.analyzeHdSpectrogram
                                    : l10n.downloadAndAnalyzeHd),
                          ),
                        ),
                      ),
                      if (downloadProgress != null) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: downloadProgress.clamp(0.02, 1.0),
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.downloadingUntouched,
                              style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.7)),
                            ),
                            Text(
                              '${(downloadProgress * 100).round().clamp(0, 100)}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
