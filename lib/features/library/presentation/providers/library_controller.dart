import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/providers.dart';
import '../../../fidelity_analysis/domain/fidelity_analysis.dart';
import '../../../library/domain/entities/song.dart';
import '../../../library/domain/entities/spectrogram_cache.dart';

class LibraryState {
  const LibraryState({
    this.isLoading = false,
    this.error,
    this.songs = const [],
    this.latestBySongId = const {},
  });

  final bool isLoading;
  final String? error;
  final List<Song> songs;
  final Map<String, FidelityAnalysis> latestBySongId;

  LibraryState copyWith({
    bool? isLoading,
    String? error,
    List<Song>? songs,
    Map<String, FidelityAnalysis>? latestBySongId,
  }) {
    return LibraryState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      songs: songs ?? this.songs,
      latestBySongId: latestBySongId ?? this.latestBySongId,
    );
  }
}

class LibraryController extends StateNotifier<LibraryState> {
  LibraryController(this._ref) : super(const LibraryState()) {
    load();
  }

  final Ref _ref;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repo = _ref.read(songRepositoryProvider);
      final songs = await repo.getSongs();
      final latest = await repo.getLatestAnalysesMap();
      state = state.copyWith(isLoading: false, songs: songs, latestBySongId: latest);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error cargando biblioteca: $e');
    }
  }

  Future<Song?> importAudio() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final song = await _ref.read(audioImportServiceProvider).importFromDevice();
      if (song == null) {
        state = state.copyWith(isLoading: false);
        return null;
      }
      await _ref.read(songRepositoryProvider).upsertSong(song);
      await load();
      _ref.invalidate(analysesHistoryProvider);
      return song;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'No se pudo importar: $e');
      return null;
    }
  }

  Future<List<Song>> importMultipleAudio() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final songs = await _ref.read(audioImportServiceProvider).importMultipleFromDevice();
      if (songs.isEmpty) {
        state = state.copyWith(isLoading: false);
        return const [];
      }
      final repo = _ref.read(songRepositoryProvider);
      for (final song in songs) {
        await repo.upsertSong(song);
      }
      await load();
      _ref.invalidate(analysesHistoryProvider);
      return songs;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'No se pudo importar: $e');
      return const [];
    }
  }

  Future<FidelityAnalysis?> analyzeSong(Song song) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final analysis = _ref.read(fidelityAnalyzerServiceProvider).analyze(
            song: song,
            analysisId: const Uuid().v4(),
          );
      await _ref.read(songRepositoryProvider).saveAnalysis(analysis);
      final latest = Map<String, FidelityAnalysis>.from(state.latestBySongId)..[song.id] = analysis;
      state = state.copyWith(isLoading: false, latestBySongId: latest);
      _ref.invalidate(analysesHistoryProvider);
      return analysis;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error en analisis: $e');
      return null;
    }
  }

  Future<void> deleteSong(Song song) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repo = _ref.read(songRepositoryProvider);
      final cache = await repo.getSpectrogramCacheBySongId(song.id);
      if (cache?.cachePath != null && cache!.cachePath!.isNotEmpty) {
        await _ref.read(localFileServiceProvider).delete(cache.cachePath!);
      }
      await _deleteSpecBinaryIfExists(song.id);
      // Only delete the audio file if it lives inside the app-managed library folder;
      // never delete user-owned external files referenced from the Local Music tab.
      final appDir = await getApplicationDocumentsDirectory();
      final managedLibraryDir = p.normalize(p.join(appDir.path, 'library'));
      final normalizedSongPath = p.normalize(song.filePath);
      if (p.isWithin(managedLibraryDir, normalizedSongPath)) {
        await _ref.read(localFileServiceProvider).delete(song.filePath);
      }
      await repo.deleteSong(song.id);
      await load();
      _ref.invalidate(analysesHistoryProvider);
      _ref.invalidate(spectrogramCacheProvider(song.id));
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'No se pudo eliminar: $e');
    }
  }

  Future<void> _deleteSpecBinaryIfExists(String songId) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final specFile = File(p.join(appDir.path, 'spectrograms', '$songId.spec'));
      if (await specFile.exists()) {
        await specFile.delete();
      }
    } catch (_) {}
  }

  Future<void> clearAllSpectrogramCaches() async {
    final repo = _ref.read(songRepositoryProvider);
    final caches = await repo.getAllSpectrogramCaches();
    for (final c in caches) {
      if (c.cachePath != null && c.cachePath!.isNotEmpty) {
        try {
          final file = File(c.cachePath!);
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
      await _deleteSpecBinaryIfExists(c.songId);
      _ref.invalidate(spectrogramCacheProvider(c.songId));
    }
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(appDir.path, 'spectrograms'));
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          if (entity is File) {
            await entity.delete();
          }
        }
      }
    } catch (_) {}
    await repo.clearAllSpectrogramCaches();
  }

  Future<int> getSpectrogramCacheSizeBytes() async {
    int total = 0;
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(appDir.path, 'spectrograms'));
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          if (entity is File) {
            total += await entity.length();
          }
        }
      }
    } catch (_) {}
    return total;
  }

  Future<List<FidelityAnalysis>> loadHistory() async {
    return _ref.read(songRepositoryProvider).getAnalyses();
  }
}

final libraryControllerProvider = StateNotifierProvider<LibraryController, LibraryState>(
  LibraryController.new,
);

final analysesHistoryProvider = FutureProvider<List<FidelityAnalysis>>((ref) async {
  return ref.watch(songRepositoryProvider).getAnalyses();
});

final spectrogramCacheProvider = FutureProvider.family<SpectrogramCache?, String>((ref, songId) async {
  return ref.watch(songRepositoryProvider).getSpectrogramCacheBySongId(songId);
});
