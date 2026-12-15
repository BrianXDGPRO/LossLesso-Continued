import 'package:flutter/material.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import '../../features/fidelity_analysis/domain/fidelity_analysis.dart';
import '../../features/library/domain/entities/song.dart';
import 'song_artwork.dart';

class AudioCard extends StatelessWidget {
  const AudioCard({
    super.key,
    required this.song,
    required this.analysis,
    required this.onTap,
    required this.onDelete,
  });

  final Song song;
  final FidelityAnalysis? analysis;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final bitrateKbps = ((song.bitrate ?? 0) / 1000).round();
    final srKhz = song.sampleRate != null ? '${(song.sampleRate! / 1000).toStringAsFixed(1)} kHz' : null;
    final tierColor = song.isHiRes
        ? const Color(0xFFFFB300)
        : song.isLossless
            ? cs.primary
            : cs.secondary;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SongArtwork(song: song, size: 52, borderRadius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                          ),
                        ),
                        if (song.isNavidrome)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Icon(Icons.cloud_done_outlined, size: 14, color: cs.primary),
                          ),
                      ],
                    ),
                    if (song.artist != null && song.artist!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        song.artist!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.72)),
                      ),
                    ],
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: tierColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            song.isHiRes ? 'HI-RES ${song.format.toUpperCase()}' : song.format.toUpperCase(),
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: tierColor),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            [
                              if (srKhz != null) srKhz,
                              if (bitrateKbps > 0) '$bitrateKbps kbps',
                            ].join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.65)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (analysis != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${analysis!.fidelityScore.toStringAsFixed(0)}/100',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: cs.primary),
                      ),
                    ),
                  const SizedBox(height: 4),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    onPressed: onDelete,
                    tooltip: l10n.delete,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
