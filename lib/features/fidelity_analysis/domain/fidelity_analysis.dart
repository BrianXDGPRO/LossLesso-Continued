enum FidelityLabel {
  losslessOriginal('Lossless Original', 'losslessOriginal'),
  losslessCompressed('Lossless Compressed', 'losslessCompressed'),
  lossyHigh('Lossy High', 'lossyHigh'),
  lossyLow('Lossy Low', 'lossyLow'),
  high('High', 'high'),
  medium('Medium', 'medium'),
  low('Low', 'low');

  const FidelityLabel(this.displayName, this.key);

  /// Human-readable label for the UI
  final String displayName;

  /// Stable string identifier for database storage
  final String key;

  /// Deserialize from database key string
  static FidelityLabel fromKey(String value) {
    for (final label in FidelityLabel.values) {
      if (label.key == value) return label;
    }
    return FidelityLabel.medium;
  }
}


class FidelityAnalysis {
  const FidelityAnalysis({
    required this.id,
    required this.songId,
    required this.fidelityScore,
    required this.fidelityLabel,
    required this.codecType,
    required this.heuristicVersion,
    required this.createdAt,
    this.notes,
  });

  final String id;
  final String songId;
  final double fidelityScore;
  final FidelityLabel fidelityLabel;
  final String codecType;
  final String? notes;
  final String heuristicVersion;
  final DateTime createdAt;
}
