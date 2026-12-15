import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../library/domain/entities/song.dart';
import '../../../navidrome/domain/entities/navidrome_models.dart';

/// Descriptor of the track currently loaded in the persistent global audio player.
class PlaybackTrack {
  const PlaybackTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.qualityBadge,
    this.song,
    this.navidromeTrack,
    this.coverUrl,
    this.filePath,
    this.streamUrl,
    this.isDsf = false,
    this.fallbackDurationSec,
  });

  final String id;
  final String title;
  final String artist;
  final String qualityBadge;
  final Song? song;
  final NavidromeTrack? navidromeTrack;
  final String? coverUrl;
  final String? filePath;
  final String? streamUrl;
  final bool isDsf;
  final double? fallbackDurationSec;

  bool matchesSong(Song target) {
    if (song?.id == target.id) return true;
    if (navidromeTrack != null &&
        target.navidromeId != null &&
        navidromeTrack!.id == target.navidromeId) {
      return true;
    }
    if (filePath != null && filePath == target.filePath) {
      return true;
    }
    return false;
  }

  bool matchesNavidromeTrackId(String trackId) {
    return navidromeTrack?.id == trackId || song?.navidromeId == trackId;
  }
}

class GlobalPlayerState {
  const GlobalPlayerState({
    this.currentTrack,
    this.isLoading = false,
    this.isPlaying = false,
    this.isLooping = false,
    this.speed = 1.0,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isDsfError = false,
    this.rawError,
  });

  final PlaybackTrack? currentTrack;
  final bool isLoading;
  final bool isPlaying;
  final bool isLooping;
  final double speed;
  final Duration position;
  final Duration duration;
  final bool isDsfError;
  final String? rawError;

  bool get hasTrack => currentTrack != null;
  bool get hasError => isDsfError || rawError != null;

  double get durationSeconds {
    if (duration.inMilliseconds > 0) {
      return duration.inMilliseconds / 1000.0;
    }
    return currentTrack?.fallbackDurationSec ?? 0.0;
  }

  GlobalPlayerState copyWith({
    PlaybackTrack? currentTrack,
    bool clearTrack = false,
    bool? isLoading,
    bool? isPlaying,
    bool? isLooping,
    double? speed,
    Duration? position,
    Duration? duration,
    bool? isDsfError,
    String? rawError,
    bool clearError = false,
  }) {
    return GlobalPlayerState(
      currentTrack: clearTrack ? null : (currentTrack ?? this.currentTrack),
      isLoading: isLoading ?? this.isLoading,
      isPlaying: isPlaying ?? this.isPlaying,
      isLooping: isLooping ?? this.isLooping,
      speed: speed ?? this.speed,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isDsfError: clearError ? false : (isDsfError ?? this.isDsfError),
      rawError: clearError ? null : (rawError ?? this.rawError),
    );
  }
}

class GlobalPlayerController extends StateNotifier<GlobalPlayerState> {
  GlobalPlayerController([super.initialState = const GlobalPlayerState()]);

  AudioPlayer? _player;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerState>? _playerStateSub;
  Timer? _smoothTicker;
  int _loadToken = 0;

  /// High-frequency playback position notifier for smooth Canvas playhead updates
  /// without rebuilding parent Flutter widget trees.
  final ValueNotifier<Duration> smoothPosition = ValueNotifier<Duration>(Duration.zero);

  AudioPlayer _ensurePlayer() {
    if (_player != null) return _player!;
    final p = AudioPlayer();
    _player = p;

    _playingSub = p.playingStream.listen((playing) {
      if (!mounted) return;
      state = state.copyWith(isPlaying: playing);
      _syncTicker(playing);
    });

    _positionSub = p.positionStream.listen((pos) {
      if (!mounted) return;
      smoothPosition.value = pos;
      state = state.copyWith(position: pos);
    });

    _durationSub = p.durationStream.listen((dur) {
      if (!mounted || dur == null) return;
      state = state.copyWith(duration: dur);
    });

    _playerStateSub = p.playerStateStream.listen((ps) {
      if (!mounted) return;
      if (ps.processingState == ProcessingState.completed && !state.isLooping) {
        p.seek(Duration.zero);
        p.pause();
        smoothPosition.value = Duration.zero;
        state = state.copyWith(position: Duration.zero, isPlaying: false);
      }
    });

    return p;
  }

  void _syncTicker(bool playing) {
    _smoothTicker?.cancel();
    _smoothTicker = null;
    if (!playing || _player == null) return;
    _smoothTicker = Timer.periodic(const Duration(milliseconds: 50), (_) {
      final p = _player;
      if (!mounted || p == null) return;
      smoothPosition.value = p.position;
    });
  }

  Future<void> loadLocalSong(Song song, {bool autoPlay = true}) async {
    if (state.currentTrack?.matchesSong(song) == true && !state.hasError && !state.isLoading) {
      return;
    }

    final token = ++_loadToken;
    final ext = song.format.toLowerCase();
    final isDsf = ext == 'dsf' || ext == 'dff';
    final bitrateKbps = ((song.bitrate ?? 0) / 1000).round();
    final badge = bitrateKbps > 0
        ? '${song.format.toUpperCase()} • $bitrateKbps kbps'
        : song.format.toUpperCase();

    final track = PlaybackTrack(
      id: song.id,
      title: song.title,
      artist: (song.artist != null && song.artist!.isNotEmpty) ? song.artist! : song.fileName,
      qualityBadge: badge,
      song: song,
      filePath: song.filePath,
      coverUrl: song.artworkUrl,
      isDsf: isDsf,
      fallbackDurationSec: song.durationMs != null ? song.durationMs! / 1000.0 : null,
    );

    smoothPosition.value = Duration.zero;
    state = state.copyWith(
      currentTrack: track,
      isLoading: true,
      isPlaying: false,
      position: Duration.zero,
      duration: song.durationMs != null ? Duration(milliseconds: song.durationMs!) : Duration.zero,
      clearError: true,
    );

    try {
      final player = _ensurePlayer();
      await player.stop();
      final dur = await player.setFilePath(song.filePath);
      if (!mounted || token != _loadToken) return;

      await player.setLoopMode(state.isLooping ? LoopMode.one : LoopMode.off);
      await player.setSpeed(state.speed);

      state = state.copyWith(
        isLoading: false,
        duration: dur ?? (song.durationMs != null ? Duration(milliseconds: song.durationMs!) : Duration.zero),
      );
      if (autoPlay) {
        await player.play();
      }
    } catch (e) {
      if (!mounted || token != _loadToken) return;
      state = state.copyWith(
        isLoading: false,
        isPlaying: false,
        isDsfError: isDsf,
        rawError: e.toString(),
      );
    }
  }

  Future<void> loadNavidromeTrack(
    NavidromeTrack ndTrack, {
    required String streamUrl,
    String? coverUrl,
    bool autoPlay = true,
  }) async {
    if (state.currentTrack?.matchesNavidromeTrackId(ndTrack.id) == true &&
        !state.hasError &&
        !state.isLoading) {
      return;
    }

    final token = ++_loadToken;
    final ext = ndTrack.suffix.toLowerCase();
    final isDsf = ext == 'dsf' || ext == 'dff';

    final track = PlaybackTrack(
      id: ndTrack.id,
      title: ndTrack.title,
      artist: ndTrack.artist,
      qualityBadge: 'STREAM RAW • ${ndTrack.qualityBadge}',
      navidromeTrack: ndTrack,
      coverUrl: coverUrl,
      streamUrl: streamUrl,
      isDsf: isDsf,
      fallbackDurationSec: ndTrack.durationSec > 0 ? ndTrack.durationSec.toDouble() : null,
    );

    smoothPosition.value = Duration.zero;
    state = state.copyWith(
      currentTrack: track,
      isLoading: true,
      isPlaying: false,
      position: Duration.zero,
      duration: ndTrack.durationSec > 0 ? Duration(seconds: ndTrack.durationSec) : Duration.zero,
      clearError: true,
    );

    try {
      final player = _ensurePlayer();
      await player.stop();
      final dur = await player.setUrl(streamUrl);
      if (!mounted || token != _loadToken) return;

      await player.setLoopMode(state.isLooping ? LoopMode.one : LoopMode.off);
      await player.setSpeed(state.speed);

      state = state.copyWith(
        isLoading: false,
        duration: dur ?? (ndTrack.durationSec > 0 ? Duration(seconds: ndTrack.durationSec) : Duration.zero),
      );
      if (autoPlay) {
        await player.play();
      }
    } catch (e) {
      if (!mounted || token != _loadToken) return;
      state = state.copyWith(
        isLoading: false,
        isPlaying: false,
        isDsfError: isDsf,
        rawError: e.toString(),
      );
    }
  }

  /// Plays an external local file directly from storage without copying it first.
  Future<void> loadLocalFile({
    required String filePath,
    required String title,
    required String artist,
    required String format,
    int? bitrateKbps,
    int? durationSec,
    bool autoPlay = true,
  }) async {
    if (state.currentTrack?.filePath == filePath && !state.hasError && !state.isLoading) {
      return;
    }

    final token = ++_loadToken;
    final ext = format.toLowerCase();
    final isDsf = ext == 'dsf' || ext == 'dff';
    final badge = (bitrateKbps != null && bitrateKbps > 0)
        ? '${ext.toUpperCase()} • $bitrateKbps kbps'
        : ext.toUpperCase();

    final track = PlaybackTrack(
      id: filePath,
      title: title,
      artist: artist,
      qualityBadge: badge,
      filePath: filePath,
      isDsf: isDsf,
      fallbackDurationSec: (durationSec != null && durationSec > 0) ? durationSec.toDouble() : null,
    );

    smoothPosition.value = Duration.zero;
    state = state.copyWith(
      currentTrack: track,
      isLoading: true,
      isPlaying: false,
      position: Duration.zero,
      duration: (durationSec != null && durationSec > 0) ? Duration(seconds: durationSec) : Duration.zero,
      clearError: true,
    );

    try {
      final player = _ensurePlayer();
      await player.stop();
      final dur = await player.setFilePath(filePath);
      if (!mounted || token != _loadToken) return;

      await player.setLoopMode(state.isLooping ? LoopMode.one : LoopMode.off);
      await player.setSpeed(state.speed);

      state = state.copyWith(
        isLoading: false,
        duration: dur ?? ((durationSec != null && durationSec > 0) ? Duration(seconds: durationSec) : Duration.zero),
      );
      if (autoPlay) {
        await player.play();
      }
    } catch (e) {
      if (!mounted || token != _loadToken) return;
      state = state.copyWith(
        isLoading: false,
        isPlaying: false,
        isDsfError: isDsf,
        rawError: e.toString(),
      );
    }
  }

  Future<void> play() async {
    final p = _player;
    if (p == null) return;
    await p.play();
  }

  Future<void> pause() async {
    final p = _player;
    if (p == null) return;
    await p.pause();
  }

  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seek(Duration position) async {
    final p = _player;
    if (p == null) return;
    final maxMs = state.duration.inMilliseconds;
    final clamped = maxMs > 0
        ? Duration(milliseconds: position.inMilliseconds.clamp(0, maxMs))
        : (position.isNegative ? Duration.zero : position);
    smoothPosition.value = clamped;
    state = state.copyWith(position: clamped);
    await p.seek(clamped);
  }

  Future<void> seekRelative(int deltaSeconds) async {
    final p = _player;
    if (p == null) return;
    final cur = p.position;
    final dur = p.duration ?? state.duration;
    final maxMs = dur.inMilliseconds > 0 ? dur.inMilliseconds : 1 << 30;
    final targetMs = (cur.inMilliseconds + deltaSeconds * 1000).clamp(0, maxMs);
    await seek(Duration(milliseconds: targetMs));
  }

  Future<void> toggleLoop() async {
    final next = !state.isLooping;
    state = state.copyWith(isLooping: next);
    if (_player != null) {
      await _player!.setLoopMode(next ? LoopMode.one : LoopMode.off);
    }
  }

  Future<void> cycleSpeed() async {
    const speeds = [1.0, 1.25, 1.5, 0.75];
    final nextIdx = (speeds.indexOf(state.speed) + 1) % speeds.length;
    final next = speeds[nextIdx];
    state = state.copyWith(speed: next);
    if (_player != null) {
      await _player!.setSpeed(next);
    }
  }

  Future<void> stopAndDismiss() async {
    ++_loadToken;
    _smoothTicker?.cancel();
    _smoothTicker = null;
    if (_player != null) {
      try {
        await _player!.stop();
      } catch (_) {}
    }
    smoothPosition.value = Duration.zero;
    state = const GlobalPlayerState();
  }

  Future<void> stopIfMatchesSong(String songId) async {
    if (state.currentTrack?.song?.id == songId) {
      await stopAndDismiss();
    }
  }

  @override
  void dispose() {
    _smoothTicker?.cancel();
    _playingSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _playerStateSub?.cancel();
    smoothPosition.dispose();
    _player?.dispose();
    super.dispose();
  }
}

final globalPlayerProvider = StateNotifierProvider<GlobalPlayerController, GlobalPlayerState>(
  (ref) => GlobalPlayerController(),
);
