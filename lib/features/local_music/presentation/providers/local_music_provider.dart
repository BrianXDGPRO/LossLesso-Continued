import 'dart:io';

import 'package:audiotags/audiotags.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/di/providers.dart';
import '../../../library/domain/entities/setting.dart';
import '../../../library/domain/entities/song.dart';
import '../../../library/presentation/providers/library_controller.dart';
import '../../domain/entities/local_music_models.dart';

class LocalMusicState {
  const LocalMusicState({
    this.rootPath,
    this.isScanning = false,
    this.scannedCount = 0,
    this.error,
    this.permissionDenied = false,
    this.tracks = const [],
    this.albums = const [],
    this.artists = const [],
    this.folders = const [],
    this.searchQuery = '',
  });

  final String? rootPath;
  final bool isScanning;
  final int scannedCount;
  final String? error;
  final bool permissionDenied;
  final List<LocalTrack> tracks;
  final List<LocalAlbum> albums;
  final List<LocalArtist> artists;
  final List<LocalFolder> folders;
  final String searchQuery;

  bool get hasFolder => rootPath != null && rootPath!.isNotEmpty;

  LocalMusicState copyWith({
    String? rootPath,
    bool clearRootPath = false,
    bool? isScanning,
    int? scannedCount,
    String? error,
    bool clearError = false,
    bool? permissionDenied,
    List<LocalTrack>? tracks,
    List<LocalAlbum>? albums,
    List<LocalArtist>? artists,
    List<LocalFolder>? folders,
    String? searchQuery,
  }) {
    return LocalMusicState(
      rootPath: clearRootPath ? null : (rootPath ?? this.rootPath),
      isScanning: isScanning ?? this.isScanning,
      scannedCount: scannedCount ?? this.scannedCount,
      error: clearError ? null : (error ?? this.error),
      permissionDenied: permissionDenied ?? this.permissionDenied,
      tracks: tracks ?? this.tracks,
      albums: albums ?? this.albums,
      artists: artists ?? this.artists,
      folders: folders ?? this.folders,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class LocalMusicController extends StateNotifier<LocalMusicState> {
  LocalMusicController(this._ref) : super(const LocalMusicState()) {
    _loadSavedFolder();
  }

  final Ref _ref;
  static const _folderSettingKey = 'local_music_folder_path';
  int _scanToken = 0;

  Future<void> _loadSavedFolder() async {
    try {
      final setting = await _ref.read(songRepositoryProvider).getSetting(_folderSettingKey);
      if (setting != null && setting.value.isNotEmpty) {
        state = state.copyWith(rootPath: setting.value, clearError: true);
        await scanFolder(setting.value);
      }
    } catch (_) {}
  }

  Future<bool> _ensureAudioReadPermission() async {
    if (!Platform.isAndroid) return true;
    try {
      final audioStatus = await Permission.audio.status;
      if (audioStatus.isGranted) return true;
      final audioReq = await Permission.audio.request();
      if (audioReq.isGranted) return true;

      final storageStatus = await Permission.storage.status;
      if (storageStatus.isGranted) return true;
      final storageReq = await Permission.storage.request();
      return storageReq.isGranted;
    } catch (_) {
      // Fall back to direct file read attempt if platform permission plugin is unavailable.
      return true;
    }
  }

  Future<void> pickFolder() async {
    final granted = await _ensureAudioReadPermission();
    final selected = await FilePicker.platform.getDirectoryPath();
    if (selected == null || selected.isEmpty) return;

    if (!granted && Platform.isAndroid) {
      // Still attempt listing in case scoped/legacy access permits the chosen folder.
    }
    await selectPath(selected);
  }

  Future<void> selectPath(String path) async {
    final granted = await _ensureAudioReadPermission();
    await _ref.read(songRepositoryProvider).upsertSetting(
          Setting(key: _folderSettingKey, value: path, updatedAt: DateTime.now()),
        );
    state = state.copyWith(
      rootPath: path,
      clearError: true,
      permissionDenied: !granted,
    );
    await scanFolder(path);
  }

  Future<void> clearFolder() async {
    ++_scanToken;
    await _ref.read(songRepositoryProvider).upsertSetting(
          Setting(key: _folderSettingKey, value: '', updatedAt: DateTime.now()),
        );
    state = const LocalMusicState();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> refresh() async {
    final path = state.rootPath;
    if (path == null || path.isEmpty) return;
    await _ensureAudioReadPermission();
    await scanFolder(path);
  }

  Future<void> scanFolder(String rootPath) async {
    final token = ++_scanToken;
    state = state.copyWith(
      isScanning: true,
      scannedCount: 0,
      clearError: true,
      permissionDenied: false,
    );

    try {
      final dir = Directory(rootPath);
      if (!await dir.exists()) {
        if (!mounted || token != _scanToken) return;
        state = state.copyWith(
          isScanning: false,
          tracks: const [],
          albums: const [],
          artists: const [],
          folders: const [],
        );
        return;
      }

      final audioFiles = <File>[];
      await _collectAudioFiles(dir, audioFiles, token);
      if (!mounted || token != _scanToken) return;

      final tracks = <LocalTrack>[];
      for (int i = 0; i < audioFiles.length; i++) {
        if (!mounted || token != _scanToken) return;
        final file = audioFiles[i];
        final track = await _readTrack(file);
        if (track != null) {
          tracks.add(track);
        }
        if ((i + 1) % 12 == 0 || i + 1 == audioFiles.length) {
          state = state.copyWith(scannedCount: tracks.length);
          await Future<void>.delayed(Duration.zero);
        }
      }

      if (!mounted || token != _scanToken) return;
      tracks.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));

      final grouped = _groupTracks(tracks);
      state = state.copyWith(
        isScanning: false,
        scannedCount: tracks.length,
        tracks: tracks,
        albums: grouped.albums,
        artists: grouped.artists,
        folders: grouped.folders,
      );
    } catch (e) {
      if (!mounted || token != _scanToken) return;
      final isPermErr = e is FileSystemException && (e.osError?.errorCode == 13);
      state = state.copyWith(
        isScanning: false,
        permissionDenied: isPermErr,
        error: isPermErr ? null : e.toString(),
      );
    }
  }

  Future<void> _collectAudioFiles(Directory dir, List<File> out, int token) async {
    try {
      await for (final entity in dir.list(recursive: false, followLinks: false)) {
        if (token != _scanToken) return;
        final name = p.basename(entity.path);
        if (name.startsWith('.')) continue;

        if (entity is Directory) {
          await _collectAudioFiles(entity, out, token);
        } else if (entity is File) {
          final ext = p.extension(entity.path).replaceFirst('.', '').toLowerCase();
          if (LocalTrack.isSupportedExtension(ext)) {
            out.add(entity);
          }
        }
      }
    } on FileSystemException {
      // Skip protected OS subfolders (e.g. Android/data) quietly.
    }
  }

  Future<LocalTrack?> _readTrack(File file) async {
    try {
      final stat = await file.stat();
      final fileName = p.basename(file.path);
      final ext = p.extension(file.path).replaceFirst('.', '').toLowerCase();
      final folderPath = p.dirname(file.path);
      final folderName = p.basename(folderPath);

      Tag? tag;
      if (ext != 'dsf' && ext != 'dff') {
        try {
          tag = await AudioTags.read(file.path);
        } catch (_) {
          tag = null;
        }
      }

      final title = (tag?.title != null && tag!.title!.trim().isNotEmpty)
          ? tag.title!.trim()
          : p.basenameWithoutExtension(fileName);
      final artist = (tag?.trackArtist != null && tag!.trackArtist!.trim().isNotEmpty)
          ? tag.trackArtist!.trim()
          : (tag?.albumArtist != null && tag!.albumArtist!.trim().isNotEmpty)
              ? tag.albumArtist!.trim()
              : folderName;
      final album = (tag?.album != null && tag!.album!.trim().isNotEmpty)
          ? tag.album!.trim()
          : folderName;
      final durSec = tag?.duration ?? 0;
      final bitrateKbps = durSec > 0 ? ((stat.size * 8) / (durSec * 1000)).round() : null;

      return LocalTrack(
        path: file.path,
        fileName: fileName,
        title: title,
        artist: artist,
        album: album,
        folderName: folderName,
        folderPath: folderPath,
        format: ext,
        fileSize: stat.size,
        modifiedAt: stat.modified,
        durationSec: durSec,
        bitrateKbps: bitrateKbps,
      );
    } catch (_) {
      return null;
    }
  }

  ({
    List<LocalAlbum> albums,
    List<LocalArtist> artists,
    List<LocalFolder> folders,
  }) _groupTracks(List<LocalTrack> tracks) {
    final albumMap = <String, List<LocalTrack>>{};
    final artistMap = <String, List<LocalTrack>>{};
    final folderMap = <String, List<LocalTrack>>{};

    for (final t in tracks) {
      final albKey = '${t.album.toLowerCase()}::${t.artist.toLowerCase()}';
      albumMap.putIfAbsent(albKey, () => <LocalTrack>[]).add(t);
      artistMap.putIfAbsent(t.artist.toLowerCase(), () => <LocalTrack>[]).add(t);
      folderMap.putIfAbsent(t.folderPath, () => <LocalTrack>[]).add(t);
    }

    final albums = albumMap.entries.map((entry) {
      final list = List<LocalTrack>.from(entry.value)
        ..sort((a, b) => a.fileName.toLowerCase().compareTo(b.fileName.toLowerCase()));
      final first = list.first;
      return LocalAlbum(
        id: entry.key,
        name: first.album,
        artist: first.artist,
        coverTrackPath: first.path,
        coverFormat: first.format,
        tracks: list,
      );
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final artists = artistMap.entries.map((entry) {
      final list = List<LocalTrack>.from(entry.value)
        ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      final first = list.first;
      final distinctAlbums = list.map((t) => t.album.toLowerCase()).toSet().length;
      return LocalArtist(
        id: entry.key,
        name: first.artist,
        coverTrackPath: first.path,
        coverFormat: first.format,
        albumCount: distinctAlbums,
        tracks: list,
      );
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final folders = folderMap.entries.map((entry) {
      final list = List<LocalTrack>.from(entry.value)
        ..sort((a, b) => a.fileName.toLowerCase().compareTo(b.fileName.toLowerCase()));
      final first = list.first;
      return LocalFolder(
        path: entry.key,
        name: first.folderName,
        coverTrackPath: first.path,
        coverFormat: first.format,
        tracks: list,
      );
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return (albums: albums, artists: artists, folders: folders);
  }

  /// Registers a local external audio file directly in the SQLite library in-place
  /// (without duplicating it on disk) so it can be audited in the Spectrogram screen.
  Future<Song?> ensureRegisteredInLibrary(LocalTrack track) async {
    final libSongs = _ref.read(libraryControllerProvider).songs;
    final existing = libSongs.where((s) => s.filePath == track.path).firstOrNull;
    if (existing != null) return existing;

    final song = await _ref.read(audioImportServiceProvider).importLocalFile(
          track.path,
          title: track.title,
          artist: track.artist,
          album: track.album,
          durationMs: track.durationSec > 0 ? track.durationSec * 1000 : null,
        );
    if (song == null) return null;

    await _ref.read(songRepositoryProvider).upsertSong(song);
    await _ref.read(libraryControllerProvider.notifier).load();
    _ref.invalidate(analysesHistoryProvider);
    return song;
  }
}

final localMusicControllerProvider =
    StateNotifierProvider<LocalMusicController, LocalMusicState>(
  LocalMusicController.new,
);
