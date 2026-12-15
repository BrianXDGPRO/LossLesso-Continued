import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:losslesso/app/app.dart';
import 'package:losslesso/core/di/providers.dart';
import 'package:losslesso/features/fidelity_analysis/domain/fidelity_analysis.dart';
import 'package:losslesso/features/library/domain/entities/setting.dart';
import 'package:losslesso/features/library/domain/entities/song.dart';
import 'package:losslesso/features/library/domain/entities/spectrogram_cache.dart';
import 'package:losslesso/features/library/domain/repositories/song_repository.dart';

class _InMemorySongRepository implements SongRepository {
  final List<Song> _songs = [];
  final List<FidelityAnalysis> _analyses = [];
  final Map<String, Setting> _settings = {};

  @override
  Future<void> clearAllSpectrogramCaches() async {}

  @override
  Future<void> deleteSong(String id) async {
    _songs.removeWhere((s) => s.id == id);
  }

  @override
  Future<void> deleteSpectrogramCacheBySongId(String songId) async {}

  @override
  Future<List<SpectrogramCache>> getAllSpectrogramCaches() async => const [];

  @override
  Future<List<FidelityAnalysis>> getAnalyses() async => _analyses;

  @override
  Future<Map<String, FidelityAnalysis>> getLatestAnalysesMap() async => {
        for (final a in _analyses) a.songId: a,
      };

  @override
  Future<FidelityAnalysis?> getLatestAnalysisBySongId(String songId) async => null;

  @override
  Future<Setting?> getSetting(String key) async => _settings[key];

  @override
  Future<Song?> getSongById(String id) async =>
      _songs.where((s) => s.id == id).firstOrNull;

  @override
  Future<Song?> getSongByNavidromeId(String navidromeId) async => null;

  @override
  Future<List<Song>> getSongs() async => _songs;

  @override
  Future<SpectrogramCache?> getSpectrogramCacheBySongId(String songId) async => null;

  @override
  Future<void> saveAnalysis(FidelityAnalysis analysis) async => _analyses.add(analysis);

  @override
  Future<void> saveSpectrogramCache(SpectrogramCache cache) async {}

  @override
  Future<void> upsertSetting(Setting setting) async => _settings[setting.key] = setting;

  @override
  Future<void> upsertSong(Song song) async => _songs.add(song);
}

void main() {
  testWidgets('renders LOSSLESSO in English when OS locale is en', (WidgetTester tester) async {
    await tester.binding.setLocale('en', 'US');

    final fakeRepo = _InMemorySongRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          songRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: const LosslessoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LOSSLESSO'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Tracks'), findsOneWidget);
    expect(find.text('Avg score'), findsOneWidget);
    expect(find.text('Pistas'), findsNothing);
    expect(find.text('Score prom.'), findsNothing);

    await tester.tap(find.text('Preferences'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Color palette'), 250.0);
    await tester.pumpAndSettle();
    expect(find.text('Color palette'), findsOneWidget);
    expect(find.text('Classic (Spek)'), findsOneWidget);
    expect(find.text('Paleta de color'), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
  });

  testWidgets('renders LOSSLESSO in Spanish when OS locale is es', (WidgetTester tester) async {
    await tester.binding.setLocale('es', 'MX');
    addTearDown(() => tester.binding.setLocale('en', 'US'));

    final fakeRepo = _InMemorySongRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          songRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: const LosslessoApp(),
      ),
    );
    await tester.binding.setLocale('es', 'MX');
    await tester.pumpAndSettle();

    expect(find.text('Pistas'), findsOneWidget);
    expect(find.text('Score prom.'), findsOneWidget);
    expect(find.text('Tracks'), findsNothing);

    await tester.tap(find.text('Preferencias'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Paleta de color'), 250.0);
    await tester.pumpAndSettle();
    expect(find.text('Paleta de color'), findsOneWidget);
    expect(find.text('Clásico (Spek)'), findsOneWidget);
    expect(find.text('Color palette'), findsNothing);
  });
}
