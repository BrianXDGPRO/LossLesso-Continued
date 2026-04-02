import '../../../fidelity_analysis/domain/fidelity_analysis.dart';

class AnalysisModel extends FidelityAnalysis {
  const AnalysisModel({
    required super.id,
    required super.songId,
    required super.fidelityScore,
    required super.fidelityLabel,
    required super.codecType,
    required super.heuristicVersion,
    required super.createdAt,
    super.notes,
  });

  factory AnalysisModel.fromMap(Map<String, Object?> map) {
    final label = FidelityLabel.values.firstWhere(
      (e) => e.name == map['fidelity_label'] as String,
      orElse: () => FidelityLabel.medium,
    );

    return AnalysisModel(
      id: map['id'] as String,
      songId: map['song_id'] as String,
      fidelityScore: (map['fidelity_score'] as num).toDouble(),
      fidelityLabel: label,
      codecType: map['codec_type'] as String,
      notes: map['notes'] as String?,
      heuristicVersion: map['heuristic_version'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'song_id': songId,
      'fidelity_score': fidelityScore,
      'fidelity_label': fidelityLabel.name,
      'codec_type': codecType,
      'notes': notes,
      'heuristic_version': heuristicVersion,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }
}
