class Song {
  const Song({
    required this.id,
    required this.title,
    required this.filePath,
    required this.fileName,
    required this.format,
    required this.fileSize,
    required this.importedAt,
    required this.updatedAt,
    this.artist,
    this.album,
    this.durationMs,
    this.sampleRate,
    this.bitrate,
    this.channels,
    this.bitDepth,
    this.navidromeId,
    this.artworkUrl,
  });

  final String id;
  final String title;
  final String? artist;
  final String? album;
  final String filePath;
  final String fileName;
  final String format;
  final int fileSize;
  final int? durationMs;
  final int? sampleRate;
  final int? bitrate;
  final int? channels;
  final int? bitDepth;
  final String? navidromeId;
  final String? artworkUrl;
  final DateTime importedAt;
  final DateTime updatedAt;

  bool get isNavidrome => navidromeId != null && navidromeId!.isNotEmpty;

  bool get isLossless {
    final ext = format.toLowerCase();
    return ext == 'wav' ||
        ext == 'flac' ||
        ext == 'alac' ||
        ext == 'dsf' ||
        ext == 'dff' ||
        ext == 'aiff' ||
        ext == 'aif' ||
        ext == 'wv' ||
        ext == 'ape';
  }

  bool get isHiRes {
    final sr = sampleRate ?? 0;
    final bd = bitDepth ?? 0;
    return isLossless && (sr > 48000 || bd > 16 || format.toLowerCase() == 'dsf' || format.toLowerCase() == 'dff');
  }

  Song copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    String? filePath,
    String? fileName,
    String? format,
    int? fileSize,
    int? durationMs,
    int? sampleRate,
    int? bitrate,
    int? channels,
    int? bitDepth,
    String? navidromeId,
    String? artworkUrl,
    DateTime? importedAt,
    DateTime? updatedAt,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      format: format ?? this.format,
      fileSize: fileSize ?? this.fileSize,
      durationMs: durationMs ?? this.durationMs,
      sampleRate: sampleRate ?? this.sampleRate,
      bitrate: bitrate ?? this.bitrate,
      channels: channels ?? this.channels,
      bitDepth: bitDepth ?? this.bitDepth,
      navidromeId: navidromeId ?? this.navidromeId,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      importedAt: importedAt ?? this.importedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
