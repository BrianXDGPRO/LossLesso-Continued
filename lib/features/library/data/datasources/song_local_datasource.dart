import 'package:sqflite/sqflite.dart';
import '../../../../core/db/app_database.dart';
import '../models/analysis_model.dart';
import '../models/setting_model.dart';
import '../models/song_model.dart';
import '../models/spectrogram_cache_model.dart';

class SongLocalDataSource {
  SongLocalDataSource(this._db);

  final AppDatabase _db;

  Future<Database> get _database async => _db.database;

  Future<List<SongModel>> getSongs() async {
    final db = await _database;
    final rows = await db.query('songs', orderBy: 'imported_at DESC');
    return rows.map(SongModel.fromMap).toList();
  }

  Future<SongModel?> getSongById(String id) async {
    final db = await _database;
    final rows = await db.query('songs', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return SongModel.fromMap(rows.first);
  }

  Future<void> upsertSong(SongModel song) async {
    final db = await _database;
    await db.insert('songs', song.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteSong(String id) async {
    final db = await _database;
    await db.delete('songs', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> saveAnalysis(AnalysisModel analysis) async {
    final db = await _database;
    await db.insert('analyses', analysis.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<AnalysisModel>> getAnalyses() async {
    final db = await _database;
    final rows = await db.query('analyses', orderBy: 'created_at DESC');
    return rows.map(AnalysisModel.fromMap).toList();
  }

  Future<AnalysisModel?> getLatestAnalysisBySongId(String songId) async {
    final db = await _database;
    final rows = await db.query(
      'analyses',
      where: 'song_id = ?',
      whereArgs: [songId],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AnalysisModel.fromMap(rows.first);
  }

  Future<void> saveSpectrogramCache(SpectrogramCacheModel cache) async {
    final db = await _database;
    await db.insert('spectrogram_cache', cache.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<SpectrogramCacheModel?> getSpectrogramCacheBySongId(String songId) async {
    final db = await _database;
    final rows = await db.query(
      'spectrogram_cache',
      where: 'song_id = ?',
      whereArgs: [songId],
      orderBy: 'generated_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return SpectrogramCacheModel.fromMap(rows.first);
  }

  Future<void> upsertSetting(SettingModel setting) async {
    final db = await _database;
    await db.insert('settings', setting.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<SettingModel?> getSetting(String key) async {
    final db = await _database;
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key], limit: 1);
    if (rows.isEmpty) return null;
    return SettingModel.fromMap(rows.first);
  }
}
