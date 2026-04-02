import '../../../fidelity_analysis/domain/fidelity_analysis.dart';
import '../entities/setting.dart';
import '../entities/spectrogram_cache.dart';
import '../entities/song.dart';

abstract class SongRepository {
  Future<List<Song>> getSongs();
  Future<Song?> getSongById(String id);
  Future<void> upsertSong(Song song);
  Future<void> deleteSong(String id);

  Future<List<FidelityAnalysis>> getAnalyses();
  Future<FidelityAnalysis?> getLatestAnalysisBySongId(String songId);
  Future<void> saveAnalysis(FidelityAnalysis analysis);

  Future<void> saveSpectrogramCache(SpectrogramCache cache);
  Future<SpectrogramCache?> getSpectrogramCacheBySongId(String songId);

  Future<void> upsertSetting(Setting setting);
  Future<Setting?> getSetting(String key);
}
