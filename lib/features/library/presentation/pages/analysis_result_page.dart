import 'package:audiotags/audiotags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../../fidelity_analysis/domain/fidelity_analyzer_service.dart';
import '../../domain/entities/song.dart';
import '../providers/library_controller.dart';

class AnalysisResultPage extends ConsumerWidget {
  const AnalysisResultPage({super.key, required this.songId});

  final String songId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(libraryControllerProvider);
    final song = state.songs.where((s) => s.id == songId).firstOrNull;
    final analysis = state.latestBySongId[songId];
    final l10n = AppLocalizations.of(context)!;

    if (song == null || analysis == null) {
      return AppScaffold(
        title: l10n.analysisResult,
        showMiniPlayer: true,
        body: Center(child: Text(l10n.noAnalysisData)),
      );
    }

    final breakdown = ref.read(fidelityAnalyzerServiceProvider).explain(song);
    final summary =
        'LOSSLESSO\n${l10n.songLabel}: ${song.title}\n${l10n.formatLabel}: ${song.format}\n${l10n.score}: ${analysis.fidelityScore.toStringAsFixed(1)}\n${l10n.classificationLabel}: ${analysis.fidelityLabel.displayName}';

    return AppScaffold(
      title: l10n.analysisResult,
      showMiniPlayer: true,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PremiumSectionHeader(
            title: song.title,
            subtitle: l10n.technicalReviewLocal,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ScoreRow(
                    score: analysis.fidelityScore,
                    label: analysis.fidelityLabel.displayName,
                    l10n: l10n,
                  ),
                  const SizedBox(height: 14),
                  Text('${l10n.codec}: ${analysis.codecType}'),
                  Text('${l10n.heuristic}: ${analysis.heuristicVersion}'),
                  if (analysis.notes != null && analysis.notes!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      analysis.notes!,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _RatingExplanationCard(breakdown: breakdown, l10n: l10n),
          const SizedBox(height: 14),
          _MetadataCard(song: song),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => context.push('/spectrogram/${song.id}'),
                  icon: const Icon(Icons.graphic_eq_rounded),
                  label: Text(l10n.openHdSpectrogram),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Share.share(summary),
                  icon: const Icon(Icons.share_rounded),
                  label: Text(l10n.shareSummary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatingExplanationCard extends StatelessWidget {
  const _RatingExplanationCard({
    required this.breakdown,
    required this.l10n,
  });

  final FidelityScoreBreakdown breakdown;
  final AppLocalizations l10n;

  String _formatReason() {
    final fmt = breakdown.format.toUpperCase();
    return breakdown.isLossless
        ? l10n.reasonFormatLossless(fmt)
        : l10n.reasonFormatLossy(fmt);
  }

  String _bitrateReason() {
    final kbps = breakdown.bitrateKbps;
    if (kbps >= 900) return l10n.reasonBitrateLossless(kbps);
    if (kbps >= 256) return l10n.reasonBitrateHigh(kbps);
    if (kbps >= 192) return l10n.reasonBitrateMedium(kbps);
    if (kbps >= 96) return l10n.reasonBitrateLow(kbps);
    return l10n.reasonBitrateUnknown;
  }

  String _sampleRateReason() {
    final khz = (breakdown.sampleRate / 1000).toStringAsFixed(1);
    if (breakdown.sampleRate >= 96000) return l10n.reasonSampleRateHiRes(khz);
    if (breakdown.sampleRate >= 48000) return l10n.reasonSampleRateStudio(khz);
    if (breakdown.sampleRate >= 44100) return l10n.reasonSampleRateCd(khz);
    return l10n.reasonSampleRateLow(khz);
  }

  String _bitDepthReason() {
    if (breakdown.isDsd && breakdown.sampleRate >= 2822400) {
      final khz = (breakdown.sampleRate / 1000).toStringAsFixed(0);
      return l10n.reasonBitDepthDsd(khz);
    }
    if (breakdown.bitDepth >= 24) return l10n.reasonBitDepth24;
    if (breakdown.bitDepth >= 16) return l10n.reasonBitDepth16;
    return l10n.reasonBitDepthLow(breakdown.bitDepth);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = [
      (
        icon: Icons.audio_file_outlined,
        label: l10n.factorFormat,
        earned: breakdown.formatScore.round(),
        max: 35,
        reason: _formatReason(),
      ),
      (
        icon: Icons.speed_rounded,
        label: l10n.factorBitrate,
        earned: breakdown.bitrateScore.round(),
        max: 30,
        reason: _bitrateReason(),
      ),
      (
        icon: Icons.waves_rounded,
        label: l10n.factorSampleRate,
        earned: breakdown.sampleRateScore.round(),
        max: 20,
        reason: _sampleRateReason(),
      ),
      (
        icon: Icons.tune_rounded,
        label: l10n.factorBitDepth,
        earned: breakdown.bitDepthScore.round(),
        max: 15,
        reason: _bitDepthReason(),
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.whyThisRatingTitle,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < items.length; i++) ...[
              _FactorRow(
                icon: items[i].icon,
                label: items[i].label,
                earned: items[i].earned,
                max: items[i].max,
                reason: items[i].reason,
                l10n: l10n,
              ),
              if (i < items.length - 1) const SizedBox(height: 12),
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.primary.withValues(alpha: 0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: cs.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.ratingCaveatNote,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: cs.onSurface.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactorRow extends StatelessWidget {
  const _FactorRow({
    required this.icon,
    required this.label,
    required this.earned,
    required this.max,
    required this.reason,
    required this.l10n,
  });

  final IconData icon;
  final String label;
  final int earned;
  final int max;
  final String reason;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ratio = (earned / max).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                l10n.ratingPointsOf(earned, max),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 5,
            backgroundColor: cs.onSurface.withValues(alpha: 0.08),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          reason,
          style: TextStyle(
            fontSize: 12,
            height: 1.3,
            color: cs.onSurface.withValues(alpha: 0.74),
          ),
        ),
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.score, required this.label, required this.l10n});

  final double score;
  final String label;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.18),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(score.toStringAsFixed(1), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('${l10n.classificationLabel}: $label', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _MetadataCard extends StatefulWidget {
  const _MetadataCard({required this.song});
  final Song song;

  @override
  State<_MetadataCard> createState() => _MetadataCardState();
}

class _MetadataCardState extends State<_MetadataCard> {
  Tag? _tag;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final ext = widget.song.format.toLowerCase();
    if (ext == 'dsf' || ext == 'dff') {
      _loading = false;
      return;
    }
    AudioTags.read(widget.song.filePath).then((tag) {
      if (!mounted) return;
      setState(() {
        _tag = tag;
        _loading = false;
      });
    }).catchError((_) {
      if (!mounted) return;
      setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final data = <String, String?>{
      l10n.titleLabel: _tag?.title ?? widget.song.title,
      l10n.artistLabel: _tag?.trackArtist ?? _tag?.albumArtist ?? widget.song.artist,
      l10n.albumLabel: _tag?.album ?? widget.song.album,
      l10n.genreLabel: _tag?.genre,
      l10n.yearLabel: _tag?.year?.toString(),
      l10n.formatLabel: widget.song.format.toUpperCase(),
      'Sample Rate': widget.song.sampleRate != null ? '${widget.song.sampleRate} Hz' : null,
      'Bitrate': widget.song.bitrate != null ? '${(widget.song.bitrate! / 1000).round()} kbps' : null,
      l10n.channelsLabel: widget.song.channels?.toString(),
      'Bit Depth': widget.song.bitDepth != null ? '${widget.song.bitDepth} bit' : null,
    };

    final validData = data.entries.where((e) => e.value != null && e.value!.isNotEmpty).toList();
    if (validData.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.fileMetadata, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 12),
            ...validData.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${e.key}: ', style: const TextStyle(fontWeight: FontWeight.w700)),
                    Expanded(
                      child: Text(
                        e.value!,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
