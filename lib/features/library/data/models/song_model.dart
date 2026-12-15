import '../../domain/entities/song.dart';

class SongModel extends Song {
  const SongModel({
    required super.id,
    required super.title,
    required super.filePath,
    required super.fileName,
    required super.format,
    required super.fileSize,
    required super.importedAt,
    required super.updatedAt,
    super.artist,
    super.album,
    super.durationMs,
    super.sampleRate,
    super.bitrate,
    super.channels,
    super.bitDepth,
    super.navidromeId,
    super.artworkUrl,
  });

  factory SongModel.fromMap(Map<String, Object?> map) {
    return SongModel(
      id: map['id'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String?,
      album: map['album'] as String?,
      filePath: map['file_path'] as String,
      fileName: map['file_name'] as String,
      format: map['format'] as String,
      fileSize: map['file_size'] as int,
      durationMs: map['duration_ms'] as int?,
      sampleRate: map['sample_rate'] as int?,
      bitrate: map['bitrate'] as int?,
      channels: map['channels'] as int?,
      bitDepth: map['bit_depth'] as int?,
      navidromeId: map['navidrome_id'] as String?,
      artworkUrl: map['artwork_url'] as String?,
      importedAt: DateTime.fromMillisecondsSinceEpoch(map['imported_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'file_path': filePath,
      'file_name': fileName,
      'format': format,
      'file_size': fileSize,
      'duration_ms': durationMs,
      'sample_rate': sampleRate,
      'bitrate': bitrate,
      'channels': channels,
      'bit_depth': bitDepth,
      'navidrome_id': navidromeId,
      'artwork_url': artworkUrl,
      'imported_at': importedAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory SongModel.fromEntity(Song song) {
    return SongModel(
      id: song.id,
      title: song.title,
      artist: song.artist,
      album: song.album,
      filePath: song.filePath,
      fileName: song.fileName,
      format: song.format,
      fileSize: song.fileSize,
      durationMs: song.durationMs,
      sampleRate: song.sampleRate,
      bitrate: song.bitrate,
      channels: song.channels,
      bitDepth: song.bitDepth,
      navidromeId: song.navidromeId,
      artworkUrl: song.artworkUrl,
      importedAt: song.importedAt,
      updatedAt: song.updatedAt,
    );
  }
}
