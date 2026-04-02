import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../providers/library_controller.dart';

class AnalysisResultPage extends ConsumerWidget {
  const AnalysisResultPage({super.key, required this.songId});

  final String songId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(libraryControllerProvider);
    final filtered = state.songs.where((s) => s.id == songId).toList();
    final song = filtered.isEmpty ? null : filtered.first;
    final analysis = state.latestBySongId[songId];

    if (song == null || analysis == null) {
      return const Scaffold(body: Center(child: Text('No hay datos de analisis.')));
    }

    final summary = 'LOSSLESSO\nCancion: ${song.title}\nFormato: ${song.format}\nScore: ${analysis.fidelityScore.toStringAsFixed(1)}\nClasificacion: ${analysis.fidelityLabel.name}';

    return AppScaffold(
      title: 'Resultado de analisis',
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0F14), Color(0xFF111824)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            PremiumSectionHeader(
              title: song.title,
              subtitle: 'Resumen tecnico del analisis realizado localmente.',
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ScoreRow(score: analysis.fidelityScore, label: analysis.fidelityLabel.name),
                    const SizedBox(height: 14),
                    Text('Codec: ${analysis.codecType}'),
                    Text('Heuristica: ${analysis.heuristicVersion}'),
                    const SizedBox(height: 10),
                    Text(analysis.notes ?? '', style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => Share.share(summary),
              icon: const Icon(Icons.share),
              label: const Text('Compartir resumen'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.score, required this.label});

  final double score;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(colors: [Theme.of(context).colorScheme.primary.withValues(alpha: 0.2), Theme.of(context).colorScheme.secondary.withValues(alpha: 0.18)]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(score.toStringAsFixed(1), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('Clasificacion: $label', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
