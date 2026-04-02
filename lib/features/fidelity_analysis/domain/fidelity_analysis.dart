enum FidelityLabel {
  losslessOriginal,
  losslessCompressed,
  lossyHigh,
  lossyLow,
  high,
  medium,
  low,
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
