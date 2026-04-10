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
      bottomNavIndex: 2,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: SingleChildScrollView(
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
                      const SizedBox(height: 8),
                      Text(l10n.recommendationFormat),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: state.isLoading
                    ? null
                    : () async {
                        final song = await controller.importAudio();
                        if (song != null && context.mounted) {
                          context.push('/song/${song.id}');
                        }
                      },
                icon: const Icon(Icons.upload_file),
                label: Text(l10n.selectFile),
              ),
              if (state.error != null) ...[
                const SizedBox(height: 12),
                Text(state.error!, style: const TextStyle(color: Colors.redAccent)),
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
      ),
    );
  }
}
