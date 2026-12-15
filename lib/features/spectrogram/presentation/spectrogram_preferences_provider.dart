import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../../library/domain/entities/setting.dart';
import '../domain/fft_engine.dart';
import 'spectrogram_colormap.dart';

class SpectrogramPreferences {
  const SpectrogramPreferences({
    this.colormap = SpectrogramColormap.spekPro,
    this.minDb = -120.0,
    this.logFreqScale = false,
    this.showPlaybackLine = true,
    this.showCutoffLine = true,
    this.hdResolution = true,
    this.windowType = FftWindowType.hann,
  });

  final SpectrogramColormap colormap;
  final double minDb;
  final bool logFreqScale;
  final bool showPlaybackLine;
  final bool showCutoffLine;
  final bool hdResolution;
  final FftWindowType windowType;

  SpectrogramPreferences copyWith({
    SpectrogramColormap? colormap,
    double? minDb,
    bool? logFreqScale,
    bool? showPlaybackLine,
    bool? showCutoffLine,
    bool? hdResolution,
    FftWindowType? windowType,
  }) {
    return SpectrogramPreferences(
      colormap: colormap ?? this.colormap,
      minDb: minDb ?? this.minDb,
      logFreqScale: logFreqScale ?? this.logFreqScale,
      showPlaybackLine: showPlaybackLine ?? this.showPlaybackLine,
      showCutoffLine: showCutoffLine ?? this.showCutoffLine,
      hdResolution: hdResolution ?? this.hdResolution,
      windowType: windowType ?? this.windowType,
    );
  }
}

class SpectrogramPreferencesNotifier extends StateNotifier<SpectrogramPreferences> {
  SpectrogramPreferencesNotifier(this._ref) : super(const SpectrogramPreferences()) {
    _load();
  }

  final Ref _ref;
  static const _colormapKey = 'spec_colormap';
  static const _minDbKey = 'spec_min_db';
  static const _logKey = 'spec_log_scale';
  static const _playbackLineKey = 'spec_playback_line';
  static const _cutoffLineKey = 'spec_cutoff_line';
  static const _hdResolutionKey = 'spec_hd_resolution';
  static const _windowTypeKey = 'spec_window_type';

  Future<void> _load() async {
    try {
      final repo = _ref.read(songRepositoryProvider);
      final cmap = await repo.getSetting(_colormapKey);
      final minDb = await repo.getSetting(_minDbKey);
      final log = await repo.getSetting(_logKey);
      final playbackLine = await repo.getSetting(_playbackLineKey);
      final cutoffLine = await repo.getSetting(_cutoffLineKey);
      final hdRes = await repo.getSetting(_hdResolutionKey);
      final winType = await repo.getSetting(_windowTypeKey);

      state = SpectrogramPreferences(
        colormap: SpectrogramColormap.fromKey(cmap?.value),
        minDb: double.tryParse(minDb?.value ?? '') ?? -120.0,
        logFreqScale: log?.value == 'true',
        showPlaybackLine: playbackLine?.value != 'false',
        showCutoffLine: cutoffLine?.value != 'false',
        hdResolution: hdRes?.value != 'false',
        windowType: winType != null ? FftWindowType.fromKey(winType.value) : FftWindowType.hann,
      );
    } catch (_) {}
  }

  Future<void> setColormap(SpectrogramColormap map) async {
    state = state.copyWith(colormap: map);
    await _saveSetting(_colormapKey, map.key);
  }

  Future<void> setMinDb(double minDb) async {
    state = state.copyWith(minDb: minDb);
    await _saveSetting(_minDbKey, minDb.toStringAsFixed(0));
  }

  Future<void> setLogFreqScale(bool logScale) async {
    state = state.copyWith(logFreqScale: logScale);
    await _saveSetting(_logKey, logScale ? 'true' : 'false');
  }

  Future<void> setShowPlaybackLine(bool enabled) async {
    state = state.copyWith(showPlaybackLine: enabled);
    await _saveSetting(_playbackLineKey, enabled ? 'true' : 'false');
  }

  Future<void> setShowCutoffLine(bool enabled) async {
    state = state.copyWith(showCutoffLine: enabled);
    await _saveSetting(_cutoffLineKey, enabled ? 'true' : 'false');
  }

  Future<void> setHdResolution(bool hd) async {
    state = state.copyWith(hdResolution: hd);
    await _saveSetting(_hdResolutionKey, hd ? 'true' : 'false');
  }

  Future<void> setWindowType(FftWindowType type) async {
    state = state.copyWith(windowType: type);
    await _saveSetting(_windowTypeKey, type.key);
  }

  Future<void> _saveSetting(String key, String value) async {
    try {
      await _ref.read(songRepositoryProvider).upsertSetting(
            Setting(key: key, value: value, updatedAt: DateTime.now()),
          );
    } catch (_) {}
  }
}

final spectrogramPreferencesProvider =
    StateNotifierProvider<SpectrogramPreferencesNotifier, SpectrogramPreferences>(
  SpectrogramPreferencesNotifier.new,
);
