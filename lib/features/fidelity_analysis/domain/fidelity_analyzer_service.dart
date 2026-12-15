import 'fidelity_analysis.dart';
import '../../library/domain/entities/song.dart';

class FidelityScoreBreakdown {
  const FidelityScoreBreakdown({
    required this.formatScore,
    required this.bitrateScore,
    required this.sampleRateScore,
    required this.bitDepthScore,
    required this.totalScore,
    required this.isLossless,
    required this.isDsd,
    required this.format,
    required this.bitrateKbps,
    required this.sampleRate,
    required this.bitDepth,
  });

  final double formatScore;
  final double bitrateScore;
  final double sampleRateScore;
  final double bitDepthScore;
  final double totalScore;
  final bool isLossless;
  final bool isDsd;
  final String format;
  final int bitrateKbps;
  final int sampleRate;
  final int bitDepth;
}

class FidelityAnalyzerService {
  static const heuristicVersion = 'mvp-heuristic-v2';

  FidelityScoreBreakdown explain(Song song) {
    final format = song.format.toLowerCase();
    final isLossless = _isLosslessFormat(format);
    final isDsd = format == 'dsf' || format == 'dff';

    final bitrate = song.bitrate ?? 0;
    final sampleRate = song.sampleRate ?? 0;
    final bitDepth = song.bitDepth ?? 0;

    final formatScore = isLossless ? 35.0 : 15.0;
    final bitrateScore = _scoreBitrate(bitrate);
    final sampleRateScore = _scoreSampleRate(sampleRate);
    final bitDepthScore = _scoreBitDepth(bitDepth, isDsd: isDsd, sampleRate: sampleRate);

    final total = (formatScore + bitrateScore + sampleRateScore + bitDepthScore).clamp(0, 100).toDouble();

    return FidelityScoreBreakdown(
      formatScore: formatScore,
      bitrateScore: bitrateScore,
      sampleRateScore: sampleRateScore,
      bitDepthScore: bitDepthScore,
      totalScore: total,
      isLossless: isLossless,
      isDsd: isDsd,
      format: format,
      bitrateKbps: (bitrate / 1000).round(),
      sampleRate: sampleRate,
      bitDepth: bitDepth,
    );
  }

  FidelityAnalysis analyze({required Song song, required String analysisId}) {
    final breakdown = explain(song);
    final label = _labelFrom(breakdown.totalScore, breakdown.isLossless, breakdown.format, song.bitrate ?? 0);

    return FidelityAnalysis(
      id: analysisId,
      songId: song.id,
      fidelityScore: breakdown.totalScore,
      fidelityLabel: label,
      codecType: breakdown.isLossless ? 'lossless' : 'lossy',
      heuristicVersion: heuristicVersion,
      createdAt: DateTime.now(),
      notes: _buildNotes(song, breakdown.totalScore),
    );
  }

  bool _isLosslessFormat(String format) =>
      format == 'wav' ||
      format == 'flac' ||
      format == 'alac' ||
      format == 'dsf' ||
      format == 'dff' ||
      format == 'aiff' ||
      format == 'aif' ||
      format == 'wv' ||
      format == 'ape';

  double _scoreBitrate(int bitrate) {
    if (bitrate >= 900000) return 30;
    if (bitrate >= 320000) return 24;
    if (bitrate >= 256000) return 20;
    if (bitrate >= 192000) return 14;
    if (bitrate >= 128000) return 8;
    return 3;
  }

  double _scoreSampleRate(int sampleRate) {
    if (sampleRate >= 96000) return 20;
    if (sampleRate >= 48000) return 16;
    if (sampleRate >= 44100) return 12;
    return 5;
  }

  double _scoreBitDepth(int bitDepth, {required bool isDsd, required int sampleRate}) {
    if (isDsd && sampleRate >= 2822400) return 15;
    if (bitDepth >= 24) return 15;
    if (bitDepth >= 16) return 10;
    return 3;
  }

  FidelityLabel _labelFrom(double score, bool isLossless, String format, int bitrate) {
    if (isLossless && (format == 'wav' || format == 'aiff' || format == 'aif' || format == 'dsf' || format == 'dff') && score >= 85) {
      return FidelityLabel.losslessOriginal;
    }
    if (isLossless && (format == 'flac' || format == 'alac' || format == 'wv' || format == 'ape') && score >= 80) {
      return FidelityLabel.losslessCompressed;
    }
    if (!isLossless && bitrate >= 256000 && score >= 65) {
      return FidelityLabel.lossyHigh;
    }
    if (!isLossless && (bitrate < 192000 || score < 45)) {
      return FidelityLabel.lossyLow;
    }
    if (score >= 80) return FidelityLabel.high;
    if (score >= 55) return FidelityLabel.medium;
    return FidelityLabel.low;
  }

  String _buildNotes(Song song, double score) {
    return 'format=${song.format}; bitrate=${song.bitrate}; sampleRate=${song.sampleRate}; bitDepth=${song.bitDepth}; score=${score.toStringAsFixed(1)}';
  }
}
