import '../../../fidelity_analysis/domain/fidelity_analysis.dart';
import '../../domain/entities/setting.dart';
import '../../domain/entities/spectrogram_cache.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/song_repository.dart';
import '../datasources/song_local_datasource.dart';
import '../models/analysis_model.dart';
import '../models/setting_model.dart';
import '../models/song_model.dart';
import '../models/spectrogram_cache_model.dart';

class SongRepositoryImpl implements SongRepository {
  SongRepositoryImpl(this._localDataSource);

  final SongLocalDataSource _localDataSource;

  @override
  Future<void> deleteSong(String id) => _localDataSource.deleteSong(id);

  @override
  Future<List<FidelityAnalysis>> getAnalyses() => _localDataSource.getAnalyses();

  @override
  Future<Song?> getSongById(String id) => _localDataSource.getSongById(id);

  @override
  Future<Song?> getSongByNavidromeId(String navidromeId) =>
      _localDataSource.getSongByNavidromeId(navidromeId);

  @override
  Future<List<Song>> getSongs() => _localDataSource.getSongs();

  @override
  Future<FidelityAnalysis?> getLatestAnalysisBySongId(String songId) {
    return _localDataSource.getLatestAnalysisBySongId(songId);
  }

  @override
  Future<Map<String, FidelityAnalysis>> getLatestAnalysesMap() async {
    final map = await _localDataSource.getLatestAnalysesMap();
    return map.map((key, value) => MapEntry(key, value));
  }

  @override
  Future<void> saveAnalysis(FidelityAnalysis analysis) {
    final model = AnalysisModel(
      id: analysis.id,
      songId: analysis.songId,
      fidelityScore: analysis.fidelityScore,
      fidelityLabel: analysis.fidelityLabel,
      codecType: analysis.codecType,
      notes: analysis.notes,
      heuristicVersion: analysis.heuristicVersion,
      createdAt: analysis.createdAt,
    );
    return _localDataSource.saveAnalysis(model);
  }

  @override
  Future<void> upsertSong(Song song) {
    return _localDataSource.upsertSong(SongModel.fromEntity(song));
  }

  @override
  Future<SpectrogramCache?> getSpectrogramCacheBySongId(String songId) {
    return _localDataSource.getSpectrogramCacheBySongId(songId);
  }

  @override
  Future<List<SpectrogramCache>> getAllSpectrogramCaches() {
    return _localDataSource.getAllSpectrogramCaches();
  }

  @override
  Future<void> deleteSpectrogramCacheBySongId(String songId) {
    return _localDataSource.deleteSpectrogramCacheBySongId(songId);
  }

  @override
  Future<void> clearAllSpectrogramCaches() {
    return _localDataSource.clearAllSpectrogramCaches();
  }

  @override
  Future<Setting?> getSetting(String key) {
    return _localDataSource.getSetting(key);
  }

  @override
  Future<void> saveSpectrogramCache(SpectrogramCache cache) {
    return _localDataSource.saveSpectrogramCache(SpectrogramCacheModel.fromEntity(cache));
  }

  @override
  Future<void> upsertSetting(Setting setting) {
    return _localDataSource.upsertSetting(SettingModel.fromEntity(setting));
  }
}
