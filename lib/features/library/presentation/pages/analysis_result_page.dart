import 'package:audiotags/audiotags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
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
                  const SizedBox(height: 10),
                  Text(
                    analysis.notes ?? '',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _MetadataCard(song: song),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => Share.share(summary),
            icon: const Icon(Icons.share_rounded),
            label: Text(l10n.shareSummary),
          ),
        ],
      ),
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
