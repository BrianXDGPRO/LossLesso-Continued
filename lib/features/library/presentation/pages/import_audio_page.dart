import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../providers/library_controller.dart';

class ImportAudioPage extends ConsumerWidget {
  const ImportAudioPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(libraryControllerProvider);
    final controller = ref.read(libraryControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      title: l10n.importAudioFile,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PremiumSectionHeader(
              title: l10n.guidedSelection,
              subtitle: l10n.fileCopiedToInternal,
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.supportedFormats, style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    Text(l10n.supportedFormatsList),
                    const SizedBox(height: 10),
                    Text(
                      l10n.recommendationFormat,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: state.isLoading
                        ? null
                        : () async {
                            final song = await controller.importAudio();
                            if (song != null && context.mounted) {
                              context.push('/song/${song.id}');
                            }
                          },
                    icon: const Icon(Icons.upload_file_rounded),
                    label: Text(l10n.selectFile),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: state.isLoading
                        ? null
                        : () async {
                            final songs = await controller.importMultipleAudio();
                            if (songs.isNotEmpty && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.filesImportedCount(songs.length))),
                              );
                              context.go('/library');
                            }
                          },
                    icon: const Icon(Icons.library_add_rounded),
                    label: Text(l10n.multipleFiles),
                  ),
                ),
              ],
            ),
            if (state.isLoading) ...[
              const SizedBox(height: 14),
              const LinearProgressIndicator(),
            ],
            if (state.error != null) ...[
              const SizedBox(height: 12),
              Text(state.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.whatHappensNext, style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(l10n.step1),
                    Text(l10n.step2),
                    Text(l10n.step3),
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
