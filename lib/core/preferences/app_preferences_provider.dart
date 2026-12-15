import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/library/domain/entities/setting.dart';
import '../di/providers.dart';

enum AppLanguageMode {
  system('system'),
  en('en'),
  es('es');

  const AppLanguageMode(this.key);
  final String key;

  static AppLanguageMode fromKey(String? value) {
    for (final m in AppLanguageMode.values) {
      if (m.key == value) return m;
    }
    return AppLanguageMode.system;
  }
}

class AppPreferences {
  const AppPreferences({
    this.languageMode = AppLanguageMode.system,
    this.autoPlayOnOpen = true,
    this.skipSeconds = 10,
  });

  final AppLanguageMode languageMode;
  final bool autoPlayOnOpen;
  final int skipSeconds;

  AppPreferences copyWith({
    AppLanguageMode? languageMode,
    bool? autoPlayOnOpen,
    int? skipSeconds,
  }) {
    return AppPreferences(
      languageMode: languageMode ?? this.languageMode,
      autoPlayOnOpen: autoPlayOnOpen ?? this.autoPlayOnOpen,
      skipSeconds: skipSeconds ?? this.skipSeconds,
    );
  }
}

class AppPreferencesNotifier extends StateNotifier<AppPreferences> {
  AppPreferencesNotifier(this._ref) : super(const AppPreferences()) {
    _load();
  }

  final Ref _ref;
  static const _langKey = 'app_language';
  static const _autoPlayKey = 'player_auto_play';
  static const _skipSecKey = 'player_skip_seconds';

  Future<void> _load() async {
    try {
      final repo = _ref.read(songRepositoryProvider);
      final lang = await repo.getSetting(_langKey);
      final autoPlay = await repo.getSetting(_autoPlayKey);
      final skip = await repo.getSetting(_skipSecKey);

      final parsedSkip = int.tryParse(skip?.value ?? '');
      final validSkip = (parsedSkip != null && const [5, 10, 15, 30].contains(parsedSkip))
          ? parsedSkip
          : 10;

      state = AppPreferences(
        languageMode: AppLanguageMode.fromKey(lang?.value),
        autoPlayOnOpen: autoPlay?.value != 'false',
        skipSeconds: validSkip,
      );
    } catch (_) {}
  }

  Future<void> setLanguageMode(AppLanguageMode mode) async {
    state = state.copyWith(languageMode: mode);
    await _saveSetting(_langKey, mode.key);
  }

  Future<void> setAutoPlayOnOpen(bool enabled) async {
    state = state.copyWith(autoPlayOnOpen: enabled);
    await _saveSetting(_autoPlayKey, enabled ? 'true' : 'false');
  }

  Future<void> setSkipSeconds(int seconds) async {
    state = state.copyWith(skipSeconds: seconds);
    await _saveSetting(_skipSecKey, seconds.toString());
  }

  Future<void> _saveSetting(String key, String value) async {
    try {
      await _ref.read(songRepositoryProvider).upsertSetting(
            Setting(key: key, value: value, updatedAt: DateTime.now()),
          );
    } catch (_) {}
  }
}

final appPreferencesProvider = StateNotifierProvider<AppPreferencesNotifier, AppPreferences>(
  AppPreferencesNotifier.new,
);
