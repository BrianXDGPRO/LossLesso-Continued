import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static final Uri _githubUri = Uri.parse('https://github.com/LuisNafate/LossLesso');

  Future<void> _openGithub() async {
    await launchUrl(_githubUri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      title: l10n.preferences,
      bottomNavIndex: 4,
      body: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            PremiumSectionHeader(
              title: l10n.visualTheme,
              subtitle: l10n.themeSubtitle,
            ),
            Card(
              child: Column(
                children: [
                  RadioListTile<AppThemeType>(
                    title: Text(l10n.darkTheme),
                    value: AppThemeType.dark,
                    groupValue: currentTheme,
                    onChanged: (val) => themeNotifier.changeTheme(val!),
                  ),
                  RadioListTile<AppThemeType>(
                    title: Text(l10n.lightTheme),
                    value: AppThemeType.light,
                    groupValue: currentTheme,
                    onChanged: (val) => themeNotifier.changeTheme(val!),
                  ),
                  RadioListTile<AppThemeType>(
                    title: Text(l10n.bananaTheme),
                    value: AppThemeType.banana,
                    groupValue: currentTheme,
                    onChanged: (val) => themeNotifier.changeTheme(val!),
                  ),
                  RadioListTile<AppThemeType>(
                    title: Text(l10n.oledTheme),
                    value: AppThemeType.oled,
                    groupValue: currentTheme,
                    onChanged: (val) => themeNotifier.changeTheme(val!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            PremiumSectionHeader(
              title: l10n.credits,
              subtitle: l10n.creditsSubtitle,
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(l10n.devAndDesign),
                subtitle: const Text('Luis Nafate'),
                trailing: const Icon(Icons.open_in_new),
                onTap: _openGithub,
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bug_report_outlined),
                title: Text(l10n.betaTester),
                subtitle: const Text('BrianXDGPRO'),
                trailing: const Icon(Icons.open_in_new),
                onTap: () async {
                  await launchUrl(Uri.parse('https://bio.link/brianxdg'), mode: LaunchMode.externalApplication);
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.code),
                title: const Text('GitHub'),
                subtitle: const Text('github.com/LuisNafate/LossLesso'),
                trailing: const Icon(Icons.open_in_new),
                onTap: _openGithub,
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.graphic_eq),
                title: Text(l10n.analysisEngine),
                subtitle: Text(l10n.analysisEngineSubtitle),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.graphic_eq),
                title: Text(l10n.spectrogram),
                subtitle: Text(l10n.spectrogramSettingsSubtitle),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                l10n.madeWithLove,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
