import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../library/domain/entities/setting.dart';
import '../../../library/domain/entities/song.dart';
import '../../../library/presentation/providers/library_controller.dart';
import '../../data/navidrome_api_service.dart';
import '../../domain/entities/navidrome_config.dart';
import '../../domain/entities/navidrome_models.dart';

class NavidromeState {
  const NavidromeState({
    this.config,
    this.isConnecting = false,
    this.isLoadingCatalog = false,
    this.isSearching = false,
    this.error,
    this.recentAlbums = const [],
    this.allAlbums = const [],
    this.artists = const [],
    this.playlists = const [],
    this.searchResult,
    this.downloadProgressByTrackId = const {},
  });

  final NavidromeConfig? config;
  final bool isConnecting;
  final bool isLoadingCatalog;
  final bool isSearching;
  final String? error;
  final List<NavidromeAlbum> recentAlbums;
  final List<NavidromeAlbum> allAlbums;
  final List<NavidromeArtist> artists;
  final List<NavidromePlaylist> playlists;
  final NavidromeSearchResult? searchResult;
  final Map<String, double> downloadProgressByTrackId;

  bool get isConnected => config != null && config!.isValid;

  NavidromeState copyWith({
    NavidromeConfig? config,
    bool clearConfig = false,
    bool? isConnecting,
    bool? isLoadingCatalog,
    bool? isSearching,
    String? error,
    bool clearError = false,
    List<NavidromeAlbum>? recentAlbums,
    List<NavidromeAlbum>? allAlbums,
    List<NavidromeArtist>? artists,
    List<NavidromePlaylist>? playlists,
    NavidromeSearchResult? searchResult,
    bool clearSearch = false,
    Map<String, double>? downloadProgressByTrackId,
  }) {
    return NavidromeState(
      config: clearConfig ? null : (config ?? this.config),
      isConnecting: isConnecting ?? this.isConnecting,
      isLoadingCatalog: isLoadingCatalog ?? this.isLoadingCatalog,
      isSearching: isSearching ?? this.isSearching,
      error: clearError ? null : (error ?? this.error),
      recentAlbums: recentAlbums ?? this.recentAlbums,
      allAlbums: allAlbums ?? this.allAlbums,
      artists: artists ?? this.artists,
      playlists: playlists ?? this.playlists,
      searchResult: clearSearch ? null : (searchResult ?? this.searchResult),
      downloadProgressByTrackId: downloadProgressByTrackId ?? this.downloadProgressByTrackId,
    );
  }
}

class NavidromeController extends StateNotifier<NavidromeState> {
  NavidromeController(this._ref) : super(const NavidromeState()) {
    _loadSavedConfig();
  }

  final Ref _ref;
  static const _configKey = 'navidrome_config';

  NavidromeApiService get _api => _ref.read(navidromeApiServiceProvider);

  Future<void> _loadSavedConfig() async {
    try {
      final setting = await _ref.read(songRepositoryProvider).getSetting(_configKey);
      if (setting != null && setting.value.isNotEmpty) {
        final cfg = NavidromeConfig.decodeJson(setting.value);
        if (cfg != null && cfg.isValid) {
          state = state.copyWith(config: cfg, clearError: true);
          await refreshCatalog();
        }
      }
    } catch (_) {}
  }

  Future<bool> connectAndSave(NavidromeConfig input) async {
    state = state.copyWith(isConnecting: true, clearError: true);
    try {
      final info = await _api.ping(input);
      final saved = input.copyWith(
        serverVersion: info.serverVersion,
        isOpenSubsonic: info.isOpenSubsonic,
      );
      await _ref.read(songRepositoryProvider).upsertSetting(
            Setting(
              key: _configKey,
              value: saved.encodeJson(),
              updatedAt: DateTime.now(),
            ),
          );
      state = state.copyWith(isConnecting: false, config: saved, clearError: true);
      await refreshCatalog();
      return true;
    } catch (e) {
      state = state.copyWith(isConnecting: false, error: e.toString());
      return false;
    }
  }

  Future<void> disconnect() async {
    await _ref.read(songRepositoryProvider).upsertSetting(
          Setting(key: _configKey, value: '', updatedAt: DateTime.now()),
        );
    state = const NavidromeState();
  }

  Future<void> refreshCatalog() async {
    final cfg = state.config;
    if (cfg == null || !cfg.isValid) return;

    state = state.copyWith(isLoadingCatalog: true, clearError: true);
    try {
      final results = await Future.wait([
        _api.getAlbumList(cfg, type: 'recent', size: 24),
        _api.getAlbumList(cfg, type: 'newest', size: 30),
        _api.getArtists(cfg),
        _api.getPlaylists(cfg),
      ]);
      state = state.copyWith(
        isLoadingCatalog: false,
        recentAlbums: results[0] as List<NavidromeAlbum>,
        allAlbums: results[1] as List<NavidromeAlbum>,
        artists: results[2] as List<NavidromeArtist>,
        playlists: results[3] as List<NavidromePlaylist>,
      );
    } catch (e) {
      state = state.copyWith(isLoadingCatalog: false, error: e.toString());
    }
  }

  Future<void> search(String query) async {
    final cfg = state.config;
    if (cfg == null || !cfg.isValid) return;
    if (query.trim().isEmpty) {
      state = state.copyWith(isSearching: false, clearSearch: true);
      return;
    }

    state = state.copyWith(isSearching: true, clearError: true);
    try {
      final res = await _api.search(cfg, query);
      state = state.copyWith(isSearching: false, searchResult: res);
    } catch (e) {
      state = state.copyWith(isSearching: false, error: e.toString());
    }
  }

  void clearSearch() {
    state = state.copyWith(clearSearch: true, isSearching: false);
  }

  String? coverUrlFor(String? coverArtId, {int size = 500}) {
    final cfg = state.config;
    if (cfg == null || coverArtId == null || coverArtId.isEmpty) return null;
    return _api.buildCoverArtUrl(cfg, coverArtId, size: size);
  }

  String? streamUrlFor(String trackId) {
    final cfg = state.config;
    if (cfg == null) return null;
    return _api.buildStreamUrl(cfg, trackId, raw: true);
  }

  /// Downloads untouched audio from Navidrome and imports it into the local LossLesso library
  /// (or reuses existing imported Song if already downloaded).
  Future<Song?> importTrackToLibrary(NavidromeTrack track) async {
    final cfg = state.config;
    if (cfg == null) return null;

    final repo = _ref.read(songRepositoryProvider);
    final existing = await repo.getSongByNavidromeId(track.id);
    if (existing != null) {
      return existing;
    }

    _setTrackProgress(track.id, 0.02);
    double lastReported = 0.02;
    try {
      final downloadedPath = await _api.downloadTrack(
        cfg,
        track,
        onProgress: (p) {
          if ((p - lastReported).abs() >= 0.01 || p >= 0.99) {
            lastReported = p;
            _setTrackProgress(track.id, p);
          }
        },
      );
      _setTrackProgress(track.id, 1.0);

      final artUrl = track.coverArt != null ? coverUrlFor(track.coverArt!, size: 600) : null;
      final song = await _ref.read(audioImportServiceProvider).importLocalFile(
            downloadedPath,
            title: track.title,
            artist: track.artist,
            album: track.album,
            navidromeId: track.id,
            artworkUrl: artUrl,
            sampleRate: track.samplingRate,
            bitrate: track.bitRateKbps != null ? track.bitRateKbps! * 1000 : null,
            bitDepth: track.bitDepth,
            channels: track.channelCount,
            durationMs: track.durationSec > 0 ? track.durationSec * 1000 : null,
          );

      if (song != null) {
        await repo.upsertSong(song);
        await _ref.read(libraryControllerProvider.notifier).load();
        _ref.invalidate(analysesHistoryProvider);
      }
      _clearTrackProgress(track.id);
      return song;
    } catch (e) {
      _clearTrackProgress(track.id);
      state = state.copyWith(error: 'Error descargando pista: $e');
      return null;
    }
  }

  void _setTrackProgress(String trackId, double value) {
    final next = Map<String, double>.from(state.downloadProgressByTrackId);
    next[trackId] = value;
    state = state.copyWith(downloadProgressByTrackId: next);
  }

  void _clearTrackProgress(String trackId) {
    final next = Map<String, double>.from(state.downloadProgressByTrackId);
    next.remove(trackId);
    state = state.copyWith(downloadProgressByTrackId: next);
  }
}

final navidromeControllerProvider = StateNotifierProvider<NavidromeController, NavidromeState>(
  NavidromeController.new,
);

/// Holds the active streaming track when playing directly from Navidrome without downloading first.
final activeStreamingTrackProvider = StateProvider<NavidromeTrack?>((ref) => null);
