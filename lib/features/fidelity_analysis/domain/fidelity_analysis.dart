enum FidelityLabel {
  losslessOriginal,
  losslessCompressed,
  lossyHigh,
  lossyLow,
  high,
  medium,
  low,
}

extension FidelityLabelDisplay on FidelityLabel {
  String get displayName {
    switch (this) {
      case FidelityLabel.losslessOriginal:
        return 'Lossless Original';
      case FidelityLabel.losslessCompressed:
        return 'Lossless Compressed';
      case FidelityLabel.lossyHigh:
        return 'Lossy High';
      case FidelityLabel.lossyLow:
        return 'Lossy Low';
      case FidelityLabel.high:
        return 'High';
      case FidelityLabel.medium:
        return 'Medium';
      case FidelityLabel.low:
        return 'Low';
    }
  }

  /// Safe string identifier for database storage (replaces .name)
  String get key {
    switch (this) {
      case FidelityLabel.losslessOriginal:
        return 'losslessOriginal';
      case FidelityLabel.losslessCompressed:
        return 'losslessCompressed';
      case FidelityLabel.lossyHigh:
        return 'lossyHigh';
      case FidelityLabel.lossyLow:
        return 'lossyLow';
      case FidelityLabel.high:
        return 'high';
      case FidelityLabel.medium:
        return 'medium';
      case FidelityLabel.low:
        return 'low';
    }
  }

  static FidelityLabel fromKey(String key) {
    switch (key) {
      case 'losslessOriginal':
        return FidelityLabel.losslessOriginal;
      case 'losslessCompressed':
        return FidelityLabel.losslessCompressed;
      case 'lossyHigh':
        return FidelityLabel.lossyHigh;
      case 'lossyLow':
        return FidelityLabel.lossyLow;
      case 'high':
        return FidelityLabel.high;
      case 'medium':
        return FidelityLabel.medium;
      case 'low':
        return FidelityLabel.low;
      default:
        return FidelityLabel.medium;
    }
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
