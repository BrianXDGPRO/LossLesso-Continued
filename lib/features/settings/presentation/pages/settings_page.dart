import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/preferences/app_preferences_provider.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../../library/presentation/providers/library_controller.dart';
import '../../../navidrome/presentation/providers/navidrome_provider.dart';
import '../../../navidrome/presentation/widgets/navidrome_connect_dialog.dart';
import '../../../spectrogram/domain/fft_engine.dart';
import '../../../spectrogram/presentation/spectrogram_colormap.dart';
import '../../../spectrogram/presentation/spectrogram_preferences_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  static final Uri _forkGithubUri = Uri.parse('https://github.com/BrianXDGPRO/LossLesso-Continued');
  static final Uri _luisGithubUri = Uri.parse('https://github.com/LuisNafate');
  static final Uri _brianGithubUri = Uri.parse('https://github.com/BrianXDGPRO/');
  int _cacheBytes = 0;

  @override
  void initState() {
    super.initState();
    _refreshCacheSize();
  }

  Future<void> _refreshCacheSize() async {
    final bytes = await ref.read(libraryControllerProvider.notifier).getSpectrogramCacheSizeBytes();
    if (mounted) {
      setState(() => _cacheBytes = bytes);
    }
  }

  Future<void> _openUrl(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    final appPrefs = ref.watch(appPreferencesProvider);
    final appPrefsNotifier = ref.read(appPreferencesProvider.notifier);
    final specPrefs = ref.watch(spectrogramPreferencesProvider);
    final specNotifier = ref.read(spectrogramPreferencesProvider.notifier);
    final navidrome = ref.watch(navidromeControllerProvider);
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      title: l10n.preferences,
      showBack: false,
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          PremiumSectionHeader(
            title: l10n.visualTheme,
            subtitle: l10n.themeSubtitle,
          ),
          Card(
            child: Column(
              children: [
                for (final item in [
                  (AppThemeType.dark, l10n.darkTheme, const Color(0xFF090D12), const Color(0xFF00D1B2)),
                  (AppThemeType.light, l10n.lightTheme, const Color(0xFFF3F6FA), const Color(0xFF00A892)),
                  (AppThemeType.banana, l10n.bananaTheme, const Color(0xFFFEFCE8), const Color(0xFFEAB308)),
                  (AppThemeType.oled, l10n.oledTheme, const Color(0xFF000000), const Color(0xFF38BDF8)),
                ])
                  ListTile(
                    leading: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: item.$3,
                        shape: BoxShape.circle,
                        border: Border.all(color: item.$4, width: 2.5),
                      ),
                    ),
                    title: Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
                    trailing: currentTheme == item.$1
                        ? Icon(Icons.check_circle_rounded, color: Theme.of(context).colorScheme.primary)
                        : const Icon(Icons.circle_outlined, size: 20),
                    onTap: () => themeNotifier.changeTheme(item.$1),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // App Language card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.appLanguageTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(
                    l10n.appLanguageSubtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.68),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.langSystem),
                        selected: appPrefs.languageMode == AppLanguageMode.system,
                        onSelected: (_) => appPrefsNotifier.setLanguageMode(AppLanguageMode.system),
                      ),
                      ChoiceChip(
                        label: const Text('English'),
                        selected: appPrefs.languageMode == AppLanguageMode.en,
                        onSelected: (_) => appPrefsNotifier.setLanguageMode(AppLanguageMode.en),
                      ),
                      ChoiceChip(
                        label: const Text('Español'),
                        selected: appPrefs.languageMode == AppLanguageMode.es,
                        onSelected: (_) => appPrefsNotifier.setLanguageMode(AppLanguageMode.es),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Playback settings section
          PremiumSectionHeader(
            title: l10n.playbackSettingsTitle,
            subtitle: l10n.playbackSettingsSubtitle,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.autoPlayTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(l10n.autoPlaySubtitle),
                    value: appPrefs.autoPlayOnOpen,
                    onChanged: appPrefsNotifier.setAutoPlayOnOpen,
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.skipIntervalTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: const [5, 10, 15, 30]
                        .map(
                          (sec) => ChoiceChip(
                            label: Text('${sec}s'),
                            selected: appPrefs.skipSeconds == sec,
                            onSelected: (_) => appPrefsNotifier.setSkipSeconds(sec),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          PremiumSectionHeader(
            title: l10n.spectrogramHdTitle,
            subtitle: l10n.spectrogramHdSubtitle,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.colorPalette, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: SpectrogramColormap.values
                        .map(
                          (c) => ChoiceChip(
                            label: Text(c.localizedLabel(l10n)),
                            selected: specPrefs.colormap == c,
                            onSelected: (_) => specNotifier.setColormap(c),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(l10n.dynamicRangeTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      (-120.0, l10n.realDbLabel),
                      (-100.0, '-100 dB'),
                      (-90.0, l10n.contrastDbLabel),
                    ]
                        .map(
                          (item) => ChoiceChip(
                            label: Text(item.$2),
                            selected: specPrefs.minDb == item.$1,
                            onSelected: (_) => specNotifier.setMinDb(item.$1),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(l10n.fftQualityTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.fftQualityHd),
                        selected: specPrefs.hdResolution,
                        onSelected: (_) => specNotifier.setHdResolution(true),
                      ),
                      ChoiceChip(
                        label: Text(l10n.fftQualityFast),
                        selected: !specPrefs.hdResolution,
                        onSelected: (_) => specNotifier.setHdResolution(false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(l10n.fftWindowTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('Hann (Spek)'),
                        selected: specPrefs.windowType == FftWindowType.hann,
                        onSelected: (_) => specNotifier.setWindowType(FftWindowType.hann),
                      ),
                      ChoiceChip(
                        label: const Text('Blackman-Harris'),
                        selected: specPrefs.windowType == FftWindowType.blackmanHarris,
                        onSelected: (_) => specNotifier.setWindowType(FftWindowType.blackmanHarris),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.logFreqScaleTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(l10n.logFreqScaleSubtitle),
                    value: specPrefs.logFreqScale,
                    onChanged: specNotifier.setLogFreqScale,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.showCutoffLineTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(l10n.showCutoffLineSubtitle),
                    value: specPrefs.showCutoffLine,
                    onChanged: specNotifier.setShowCutoffLine,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.playbackSyncLineTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(l10n.playbackSyncLineSubtitle),
                    value: specPrefs.showPlaybackLine,
                    onChanged: specNotifier.setShowPlaybackLine,
                  ),
                  const SizedBox(height: 6),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.cleaning_services_outlined),
                    title: Text(l10n.spectrogramCacheTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(l10n.cacheUsedMb((_cacheBytes / (1024 * 1024)).toStringAsFixed(2))),
                    trailing: TextButton(
                      onPressed: () async {
                        await ref.read(libraryControllerProvider.notifier).clearAllSpectrogramCaches();
                        await _refreshCacheSize();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.spectrogramCacheCleared)),
                          );
                        }
                      },
                      child: Text(l10n.clear),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          PremiumSectionHeader(
            title: l10n.navidromeServerTitle,
            subtitle: l10n.navidromeServerSubtitle,
          ),
          Card(
            child: ListTile(
              leading: Icon(
                navidrome.isConnected ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                color: navidrome.isConnected ? const Color(0xFF00D68F) : null,
              ),
              title: Text(
                navidrome.isConnected ? navidrome.config!.normalizedServerUrl : l10n.notConnected,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                navidrome.isConnected
                    ? l10n.userLabel(navidrome.config!.username)
                    : l10n.tapToConfigureNavidrome,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => NavidromeConnectDialog.show(context),
            ),
          ),

          const SizedBox(height: 16),

          PremiumSectionHeader(
            title: l10n.credits,
            subtitle: l10n.creditsSubtitle,
          ),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    l10n.devAndDesign,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Luis Nafate', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('github.com/LuisNafate'),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _openUrl(_luisGithubUri),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('BrianXDGPRO', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('github.com/BrianXDGPRO'),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _openUrl(_brianGithubUri),
                ),
              ],
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.code),
              title: const Text('GitHub'),
              subtitle: const Text('github.com/BrianXDGPRO/LossLesso-Continued'),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _openUrl(_forkGithubUri),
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
    );
  }
}
