import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/providers.dart';
import '../../features/library/domain/entities/setting.dart';

enum AppThemeType {
  light('light'),
  dark('dark'),
  banana('banana'),
  oled('oled');

  const AppThemeType(this.key);

  final String key;

  static AppThemeType fromKey(String? value) {
    for (final t in AppThemeType.values) {
      if (t.key == value) return t;
    }
    return AppThemeType.dark;
  }
}

class ThemeNotifier extends StateNotifier<AppThemeType> {
  ThemeNotifier(this._ref) : super(AppThemeType.dark) {
    _loadSaved();
  }

  final Ref _ref;
  static const _settingKey = 'app_theme';

  Future<void> _loadSaved() async {
    try {
      final repo = _ref.read(songRepositoryProvider);
      final saved = await repo.getSetting(_settingKey);
      if (saved != null) {
        state = AppThemeType.fromKey(saved.value);
      }
    } catch (_) {
      // Keep default dark theme if DB is not ready (e.g., widget tests).
    }
  }

  Future<void> changeTheme(AppThemeType type) async {
    state = type;
    try {
      await _ref.read(songRepositoryProvider).upsertSetting(
            Setting(
              key: _settingKey,
              value: type.key,
              updatedAt: DateTime.now(),
            ),
          );
    } catch (_) {}
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, AppThemeType>((ref) {
  return ThemeNotifier(ref);
});
