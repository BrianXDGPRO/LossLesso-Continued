import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/providers.dart';
import '../../../fidelity_analysis/domain/fidelity_analysis.dart';
import '../../../library/domain/entities/song.dart';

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
      final latest = <String, FidelityAnalysis>{};
      for (final song in songs) {
        final analysis = await repo.getLatestAnalysisBySongId(song.id);
        if (analysis != null) {
          latest[song.id] = analysis;
        }
      }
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
      return song;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'No se pudo importar: $e');
      return null;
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
      final latest = Map<String, FidelityAnalysis>.from(state.latestBySongId)
        ..[song.id] = analysis;
      state = state.copyWith(isLoading: false, latestBySongId: latest);
      return analysis;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error en analisis: $e');
      return null;
    }
  }

  Future<void> deleteSong(Song song) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _ref.read(localFileServiceProvider).delete(song.filePath);
      await _ref.read(songRepositoryProvider).deleteSong(song.id);
      await load();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'No se pudo eliminar: $e');
    }
  }

  Future<List<FidelityAnalysis>> loadHistory() async {
    return _ref.read(songRepositoryProvider).getAnalyses();
  }
}

final libraryControllerProvider = StateNotifierProvider<LibraryController, LibraryState>(
  LibraryController.new,
);
