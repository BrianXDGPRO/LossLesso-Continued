import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../../library/presentation/providers/library_controller.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(libraryControllerProvider.notifier);

    return AppScaffold(
      title: 'Historial',
      bottomNavIndex: 3,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0F14), Color(0xFF101820)],
          ),
        ),
        child: FutureBuilder(
          future: controller.loadHistory(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const PremiumSectionHeader(
                  title: 'Analisis guardados',
                  subtitle: 'Consulta el historial local de resultados ejecutados anteriormente.',
                ),
                if (items.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Sin analisis guardados'),
                    ),
                  )
                else
                  ...items.map(
                    (a) => Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
                          child: const Icon(Icons.analytics_outlined),
                        ),
                        title: Text(a.fidelityLabel.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('Score ${a.fidelityScore.toStringAsFixed(1)} • ${a.heuristicVersion}'),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
