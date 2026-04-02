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
  final DateTime importedAt;
  final DateTime updatedAt;
}
