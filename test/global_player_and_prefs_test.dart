import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:losslesso/core/di/providers.dart';
import 'package:losslesso/core/preferences/app_preferences_provider.dart';
import 'package:losslesso/features/fidelity_analysis/domain/fidelity_analysis.dart';
import 'package:losslesso/features/fidelity_analysis/domain/fidelity_analyzer_service.dart';
import 'package:losslesso/features/library/domain/entities/setting.dart';
import 'package:losslesso/features/library/domain/entities/song.dart';
import 'package:losslesso/features/library/domain/entities/spectrogram_cache.dart';
import 'package:losslesso/features/library/domain/repositories/song_repository.dart';
import 'package:losslesso/features/navidrome/domain/entities/navidrome_models.dart';
import 'package:losslesso/features/player/presentation/providers/global_player_provider.dart';
import 'package:losslesso/features/spectrogram/domain/fft_engine.dart';
import 'package:losslesso/features/spectrogram/presentation/spectrogram_preferences_provider.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import 'package:losslesso/shared/widgets/mini_player_bar.dart';

class _InMemoryRepo implements SongRepository {
  final Map<String, Setting> _settings = {};

  @override
  Future<void> clearAllSpectrogramCaches() async {}

  @override
  Future<void> deleteSong(String id) async {}

  @override
  Future<void> deleteSpectrogramCacheBySongId(String songId) async {}

  @override
  Future<List<SpectrogramCache>> getAllSpectrogramCaches() async => const [];

  @override
  Future<List<FidelityAnalysis>> getAnalyses() async => const [];

  @override
  Future<Map<String, FidelityAnalysis>> getLatestAnalysesMap() async => const {};

  @override
  Future<FidelityAnalysis?> getLatestAnalysisBySongId(String songId) async => null;

  @override
  Future<Setting?> getSetting(String key) async => _settings[key];

  @override
  Future<Song?> getSongById(String id) async => null;

  @override
  Future<Song?> getSongByNavidromeId(String navidromeId) async => null;

  @override
  Future<List<Song>> getSongs() async => const [];

  @override
  Future<SpectrogramCache?> getSpectrogramCacheBySongId(String songId) async => null;

  @override
  Future<void> saveAnalysis(FidelityAnalysis analysis) async {}

  @override
  Future<void> saveSpectrogramCache(SpectrogramCache cache) async {}

  @override
  Future<void> upsertSetting(Setting setting) async => _settings[setting.key] = setting;

  @override
  Future<void> upsertSong(Song song) async {}
}

void main() {
  group('PlaybackTrack & GlobalPlayerState', () {
    final now = DateTime(2026, 1, 1);
    final localSong = Song(
      id: 'song-1',
      title: 'Test Track',
      artist: 'Artist A',
      filePath: '/music/test.flac',
      fileName: 'test.flac',
      format: 'flac',
      fileSize: 1024,
      importedAt: now,
      updatedAt: now,
      navidromeId: 'nd-42',
    );

    test('matchesSong matches by song id, navidromeId, and filePath', () {
      final bySong = PlaybackTrack(
        id: 'song-1',
        title: 'Test Track',
        artist: 'Artist A',
        qualityBadge: 'FLAC',
        song: localSong,
        filePath: '/music/test.flac',
      );
      expect(bySong.matchesSong(localSong), isTrue);

      final byStream = PlaybackTrack(
        id: 'nd-42',
        title: 'Test Track',
        artist: 'Artist A',
        qualityBadge: 'STREAM RAW',
        navidromeTrack: const NavidromeTrack(
          id: 'nd-42',
          title: 'Test Track',
          artist: 'Artist A',
          album: 'Album',
          albumId: 'alb-1',
          durationSec: 215,
          suffix: 'flac',
          contentType: 'audio/flac',
          size: 2048,
        ),
        fallbackDurationSec: 215.0,
      );
      expect(byStream.matchesSong(localSong), isTrue);
      expect(byStream.matchesNavidromeTrackId('nd-42'), isTrue);

      final otherSong = localSong.copyWith(
        id: 'song-2',
        filePath: '/music/other.flac',
        navidromeId: 'nd-999',
      );
      expect(byStream.matchesSong(otherSong), isFalse);
    });

    test('GlobalPlayerState durationSeconds uses duration or fallback', () {
      const idle = GlobalPlayerState();
      expect(idle.hasTrack, isFalse);
      expect(idle.durationSeconds, 0.0);

      const withFallback = GlobalPlayerState(
        currentTrack: PlaybackTrack(
          id: '1',
          title: 'A',
          artist: 'B',
          qualityBadge: 'FLAC',
          fallbackDurationSec: 180.5,
        ),
      );
      expect(withFallback.durationSeconds, 180.5);

      final withExact = withFallback.copyWith(duration: const Duration(seconds: 200));
      expect(withExact.durationSeconds, 200.0);
    });
  });

  group('SpectrogramPreferencesNotifier', () {
    test('defaults showPlaybackLine to true and persists updates', () async {
      final repo = _InMemoryRepo();
      final container = ProviderContainer(
        overrides: [songRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      expect(container.read(spectrogramPreferencesProvider).showPlaybackLine, isTrue);

      await container.read(spectrogramPreferencesProvider.notifier).setShowPlaybackLine(false);
      expect(container.read(spectrogramPreferencesProvider).showPlaybackLine, isFalse);
      final saved = await repo.getSetting('spec_playback_line');
      expect(saved?.value, 'false');

      // Reload from repo into a fresh container
      final container2 = ProviderContainer(
        overrides: [songRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container2.dispose);
      container2.read(spectrogramPreferencesProvider);
      await Future<void>.delayed(Duration.zero);
      expect(container2.read(spectrogramPreferencesProvider).showPlaybackLine, isFalse);
    });

    test('persists showCutoffLine, hdResolution, and windowType', () async {
      final repo = _InMemoryRepo();
      final container = ProviderContainer(
        overrides: [songRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final init = container.read(spectrogramPreferencesProvider);
      expect(init.showCutoffLine, isTrue);
      expect(init.hdResolution, isTrue);
      expect(init.windowType, FftWindowType.hann);

      final notifier = container.read(spectrogramPreferencesProvider.notifier);
      await notifier.setShowCutoffLine(false);
      await notifier.setHdResolution(false);
      await notifier.setWindowType(FftWindowType.blackmanHarris);

      final container2 = ProviderContainer(
        overrides: [songRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container2.dispose);
      container2.read(spectrogramPreferencesProvider);
      await Future<void>.delayed(Duration.zero);

      final reloaded = container2.read(spectrogramPreferencesProvider);
      expect(reloaded.showCutoffLine, isFalse);
      expect(reloaded.hdResolution, isFalse);
      expect(reloaded.windowType, FftWindowType.blackmanHarris);
    });
  });

  group('AppPreferencesNotifier & AppLanguageMode', () {
    test('roundtrips AppLanguageMode keys and persists language, autoPlay, and skipSeconds', () async {
      for (final mode in AppLanguageMode.values) {
        expect(AppLanguageMode.fromKey(mode.key), equals(mode));
      }

      final repo = _InMemoryRepo();
      final container = ProviderContainer(
        overrides: [songRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final init = container.read(appPreferencesProvider);
      expect(init.languageMode, AppLanguageMode.system);
      expect(init.autoPlayOnOpen, isTrue);
      expect(init.skipSeconds, 10);

      final notifier = container.read(appPreferencesProvider.notifier);
      await notifier.setLanguageMode(AppLanguageMode.es);
      await notifier.setAutoPlayOnOpen(false);
      await notifier.setSkipSeconds(30);

      final container2 = ProviderContainer(
        overrides: [songRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container2.dispose);
      container2.read(appPreferencesProvider);
      await Future<void>.delayed(Duration.zero);

      final reloaded = container2.read(appPreferencesProvider);
      expect(reloaded.languageMode, AppLanguageMode.es);
      expect(reloaded.autoPlayOnOpen, isFalse);
      expect(reloaded.skipSeconds, 30);
    });
  });

  group('FidelityAnalyzerService explain & analyze', () {
    test('breakdown scores match analyze total across FLAC Hi-Res, WAV CD, DSD, and MP3', () {
      final service = FidelityAnalyzerService();
      final now = DateTime(2026, 1, 1);

      final samples = [
        Song(
          id: '1',
          title: 'Hi-Res',
          filePath: '/a.flac',
          fileName: 'a.flac',
          format: 'flac',
          fileSize: 1000,
          importedAt: now,
          updatedAt: now,
          bitrate: 2800000,
          sampleRate: 96000,
          bitDepth: 24,
        ),
        Song(
          id: '2',
          title: 'CD',
          filePath: '/b.wav',
          fileName: 'b.wav',
          format: 'wav',
          fileSize: 1000,
          importedAt: now,
          updatedAt: now,
          bitrate: 1411200,
          sampleRate: 44100,
          bitDepth: 16,
        ),
        Song(
          id: '3',
          title: 'DSD',
          filePath: '/c.dsf',
          fileName: 'c.dsf',
          format: 'dsf',
          fileSize: 1000,
          importedAt: now,
          updatedAt: now,
          bitrate: 5644800,
          sampleRate: 2822400,
          bitDepth: 1,
        ),
        Song(
          id: '4',
          title: 'MP3',
          filePath: '/d.mp3',
          fileName: 'd.mp3',
          format: 'mp3',
          fileSize: 1000,
          importedAt: now,
          updatedAt: now,
          bitrate: 128000,
          sampleRate: 44100,
          bitDepth: 16,
        ),
      ];

      for (final song in samples) {
        final breakdown = service.explain(song);
        final analysis = service.analyze(song: song, analysisId: 'aid-${song.id}');
        expect(breakdown.totalScore, equals(analysis.fidelityScore));
        expect(
          breakdown.formatScore +
              breakdown.bitrateScore +
              breakdown.sampleRateScore +
              breakdown.bitDepthScore,
          equals(breakdown.totalScore),
        );
      }
    });
  });

  testWidgets('MiniPlayerBar shrink-wraps in Scaffold.bottomNavigationBar without collapsing body',
      (WidgetTester tester) async {
    final activeController = GlobalPlayerController(
      const GlobalPlayerState(
        currentTrack: PlaybackTrack(
          id: 'track-1',
          title: 'Active Background Track',
          artist: 'Studio Artist',
          qualityBadge: 'FLAC • 970 kbps',
          fallbackDurationSec: 180,
        ),
        isPlaying: true,
        position: Duration(seconds: 12),
        duration: Duration(minutes: 3),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          globalPlayerProvider.overrideWith((ref) => activeController),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(child: Text('MAIN_BODY')),
            bottomNavigationBar: SafeArea(top: false, child: MiniPlayerBar()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MAIN_BODY'), findsOneWidget);
    expect(find.text('Active Background Track'), findsOneWidget);
    expect(tester.getSize(find.byType(MiniPlayerBar)).height, lessThan(100));
    expect(tester.getSize(find.text('MAIN_BODY')).height, greaterThan(0));
  });
}
