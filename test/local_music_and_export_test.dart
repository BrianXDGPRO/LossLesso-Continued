import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:losslesso/core/di/providers.dart';
import 'package:losslesso/features/fidelity_analysis/domain/fidelity_analysis.dart';
import 'package:losslesso/features/library/domain/entities/setting.dart';
import 'package:losslesso/features/library/domain/entities/song.dart';
import 'package:losslesso/features/library/domain/entities/spectrogram_cache.dart';
import 'package:losslesso/features/library/domain/repositories/song_repository.dart';
import 'package:losslesso/features/local_music/presentation/providers/local_music_provider.dart';
import 'package:losslesso/features/spectrogram/domain/spectrogram_service.dart';
import 'package:losslesso/features/spectrogram/presentation/spectrogram_colormap.dart';
import 'package:losslesso/features/spectrogram/presentation/spectrogram_export.dart';
import 'package:path/path.dart' as p;

class _FakeLocalRepo implements SongRepository {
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
  test('LocalMusicController scans nested folders and groups tracks into albums and folders', () async {
    final tempDir = await Directory.systemTemp.createTemp('losslesso_local_scan_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final albumA = Directory(p.join(tempDir.path, 'Album Alpha'))..createSync();
    final albumB = Directory(p.join(tempDir.path, 'Album Beta'))..createSync();
    await File(p.join(albumA.path, '01_track.wav')).writeAsBytes(Uint8List(64));
    await File(p.join(albumA.path, '02_track.flac')).writeAsBytes(Uint8List(64));
    await File(p.join(albumB.path, '03_track.dsf')).writeAsBytes(Uint8List(64));
    await File(p.join(albumB.path, 'notes.txt')).writeAsString('ignore me');

    final repo = _FakeLocalRepo();
    final container = ProviderContainer(
      overrides: [songRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    final controller = container.read(localMusicControllerProvider.notifier);
    await controller.selectPath(tempDir.path);

    final state = container.read(localMusicControllerProvider);
    expect(state.hasFolder, isTrue);
    expect(state.isScanning, isFalse);
    expect(state.tracks.length, 3);
    expect(state.folders.length, 2);
    expect(state.albums.length, 2);
    expect(state.tracks.any((t) => t.format == 'dsf'), isTrue);
    expect(state.tracks.any((t) => t.format == 'txt'), isFalse);

    final savedPath = await repo.getSetting('local_music_folder_path');
    expect(savedPath?.value, tempDir.path);
  });

  test('SpectrogramPngExporter renders valid PNG bytes for 44.1kHz spectrum', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dummyMatrix = Uint8List(32 * 48);
    final result = SpectrogramResult(
      channelMatrices: [dummyMatrix],
      rows: 32,
      cols: 48,
      isRealFrequency: true,
      description: 'test',
      sampleRate: 44100,
      maxFrequencyHz: 22050,
      durationSeconds: 60.0,
      feedback: 'ok',
      estimatedCutoffHz: 20500,
      autoVerdict: AuthenticityVerdict.real,
      confidence: 0.9,
      shortSummary: 'ok',
      realEvidence: const [],
      fakeEvidence: const [],
    );

    final png = await SpectrogramPngExporter.renderPngBytes(
      result: result,
      channelMode: 0,
      colormap: SpectrogramColormap.spekPro,
      minDb: -120.0,
      logFreqScale: false,
      streamHeader: 'Test Track (L) • 44.1 kHz, 16-bit, 2 ch • W:2048, F:Hann',
      width: 800,
      height: 400,
    );

    expect(png.length, greaterThan(1000));
    // PNG magic bytes
    expect(png.sublist(0, 4), equals([0x89, 0x50, 0x4E, 0x47]));
  });
}
