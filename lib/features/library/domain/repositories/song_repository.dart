import '../../../fidelity_analysis/domain/fidelity_analysis.dart';
import '../entities/setting.dart';
import '../entities/spectrogram_cache.dart';
import '../entities/song.dart';

abstract class SongRepository {
  Future<List<Song>> getSongs();
  Future<Song?> getSongById(String id);
  Future<Song?> getSongByNavidromeId(String navidromeId);
  Future<void> upsertSong(Song song);
  Future<void> deleteSong(String id);

  Future<List<FidelityAnalysis>> getAnalyses();
  Future<FidelityAnalysis?> getLatestAnalysisBySongId(String songId);
  Future<Map<String, FidelityAnalysis>> getLatestAnalysesMap();
  Future<void> saveAnalysis(FidelityAnalysis analysis);

  Future<void> saveSpectrogramCache(SpectrogramCache cache);
  Future<SpectrogramCache?> getSpectrogramCacheBySongId(String songId);
  Future<List<SpectrogramCache>> getAllSpectrogramCaches();
  Future<void> deleteSpectrogramCacheBySongId(String songId);
  Future<void> clearAllSpectrogramCaches();

  Future<void> upsertSetting(Setting setting);
  Future<Setting?> getSetting(String key);
}
