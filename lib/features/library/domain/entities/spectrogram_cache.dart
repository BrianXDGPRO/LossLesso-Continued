class SpectrogramCache {
  const SpectrogramCache({
    required this.id,
    required this.songId,
    required this.generatedAt,
    this.cachePath,
    this.matrixJson,
  });

  final String id;
  final String songId;
  final String? cachePath;
  final String? matrixJson;
  final DateTime generatedAt;
}
