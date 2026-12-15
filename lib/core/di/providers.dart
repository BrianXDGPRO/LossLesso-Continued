import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/fidelity_analysis/domain/fidelity_analyzer_service.dart';
import '../../features/import_audio/services/audio_import_service.dart';
import '../../features/import_audio/services/dsf_converter_service.dart';
import '../../features/library/data/datasources/song_local_datasource.dart';
import '../../features/library/data/repositories/song_repository_impl.dart';
import '../../features/library/domain/repositories/song_repository.dart';
import '../../features/navidrome/data/navidrome_api_service.dart';
import '../../features/spectrogram/domain/spectrogram_service.dart';
import '../db/app_database.dart';
import '../file/local_file_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final localFileServiceProvider = Provider<LocalFileService>((ref) => LocalFileService());

final audioImportServiceProvider = Provider<AudioImportService>(
  (ref) => AudioImportService(ref.watch(localFileServiceProvider)),
);

final fidelityAnalyzerServiceProvider = Provider<FidelityAnalyzerService>(
  (ref) => FidelityAnalyzerService(),
);

final dsfConverterServiceProvider = Provider<DsfConverterService>(
  (ref) => DsfConverterService(),
);

final dsfTempWavProvider = StateProvider.family<String?, String>((ref, songId) => null);

final spectrogramServiceProvider = Provider<SpectrogramService>((ref) => SpectrogramService());

final navidromeApiServiceProvider = Provider<NavidromeApiService>((ref) => NavidromeApiService());

final songLocalDataSourceProvider = Provider<SongLocalDataSource>(
  (ref) => SongLocalDataSource(ref.watch(appDatabaseProvider)),
);

final songRepositoryProvider = Provider<SongRepository>(
  (ref) => SongRepositoryImpl(ref.watch(songLocalDataSourceProvider)),
);
