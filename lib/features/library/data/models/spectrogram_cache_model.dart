import '../../domain/entities/spectrogram_cache.dart';

class SpectrogramCacheModel extends SpectrogramCache {
  const SpectrogramCacheModel({
    required super.id,
    required super.songId,
    required super.generatedAt,
    super.cachePath,
    super.matrixJson,
  });

  factory SpectrogramCacheModel.fromMap(Map<String, Object?> map) {
    return SpectrogramCacheModel(
      id: map['id'] as String,
      songId: map['song_id'] as String,
      cachePath: map['cache_path'] as String?,
      matrixJson: map['matrix_json'] as String?,
      generatedAt: DateTime.fromMillisecondsSinceEpoch(map['generated_at'] as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'song_id': songId,
      'cache_path': cachePath,
      'matrix_json': matrixJson,
      'generated_at': generatedAt.millisecondsSinceEpoch,
    };
  }

  factory SpectrogramCacheModel.fromEntity(SpectrogramCache cache) {
    return SpectrogramCacheModel(
      id: cache.id,
      songId: cache.songId,
      generatedAt: cache.generatedAt,
      cachePath: cache.cachePath,
      matrixJson: cache.matrixJson,
    );
  }
}
