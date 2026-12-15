import 'dart:io';
import 'dart:typed_data';
import 'package:audiotags/audiotags.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../../../core/file/local_file_service.dart';
import '../../library/domain/entities/song.dart';

class AudioImportService {
  AudioImportService(this._localFileService);

  final LocalFileService _localFileService;
  final _uuid = const Uuid();

  Future<Song?> importFromDevice() async {
    final selectedPath = await _localFileService.pickAudioFile();
    if (selectedPath == null) return null;
    return _copyAndBuildSong(selectedPath);
  }

  Future<List<Song>> importMultipleFromDevice() async {
    final selectedPaths = await _localFileService.pickAudioFiles();
    if (selectedPaths.isEmpty) return const [];

    final imported = <Song>[];
    for (final path in selectedPaths) {
      final song = await _copyAndBuildSong(path);
      if (song != null) {
        imported.add(song);
      }
    }
    return imported;
  }

  Future<Song?> _copyAndBuildSong(String selectedPath) async {
    String copiedPath;
    try {
      copiedPath = await _localFileService.copyIntoAppLibrary(selectedPath);
    } catch (_) {
      return null;
    }

    return importLocalFile(copiedPath);
  }

  Future<Song?> importLocalFile(
    String filePath, {
    String? title,
    String? artist,
    String? album,
    String? navidromeId,
    String? artworkUrl,
    int? sampleRate,
    int? bitrate,
    int? bitDepth,
    int? channels,
    int? durationMs,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) return null;

    final stats = await file.stat();
    final now = DateTime.now();
    final fileName = p.basename(filePath);
    final ext = p.extension(filePath).replaceAll('.', '').toLowerCase();

    _ParsedMetadata? metadata;
    try {
      // DSF header is tiny (~512 bytes). Others use up to 4MB for chunk scanning.
      // Never read the whole file into memory.
      final headerSize = ext == 'dsf' ? 512 : (4 * 1024 * 1024);
      final raf = await file.open(mode: FileMode.read);
      final fileLength = await raf.length();
      final readSize = headerSize < fileLength ? headerSize : fileLength;
      final bytes = await raf.read(readSize);
      await raf.close();
      metadata = _parseMetadata(ext, bytes, stats.size);
    } catch (_) {
      metadata = null;
    }

    Tag? tag;
    if (ext != 'dsf' && ext != 'dff') {
      try {
        tag = await AudioTags.read(filePath);
      } catch (_) {
        tag = null;
      }
    }

    final resolvedTitle = (title != null && title.trim().isNotEmpty)
        ? title.trim()
        : (tag?.title != null && tag!.title!.trim().isNotEmpty)
            ? tag.title!.trim()
            : p.basenameWithoutExtension(fileName);

    final resolvedArtist = (artist != null && artist.trim().isNotEmpty)
        ? artist.trim()
        : (tag?.trackArtist ?? tag?.albumArtist);

    final resolvedAlbum = (album != null && album.trim().isNotEmpty) ? album.trim() : tag?.album;

    final tagDurationMs = (tag?.duration != null && tag!.duration! > 0) ? tag.duration! * 1000 : null;
    final resolvedDurationMs = durationMs ?? metadata?.durationMs ?? tagDurationMs;
    final resolvedSampleRate = sampleRate ?? metadata?.sampleRate ?? _estimateSampleRate(ext);
    final resolvedChannels = channels ?? metadata?.channels ?? 2;
    final resolvedBitDepth = bitDepth ?? metadata?.bitDepth ?? _estimateBitDepth(ext);

    int? resolvedBitrate = bitrate ?? metadata?.bitrate;
    if (resolvedBitrate == null && resolvedDurationMs != null && resolvedDurationMs > 0) {
      resolvedBitrate = ((stats.size * 8 * 1000) / resolvedDurationMs).round();
    }
    resolvedBitrate ??= _estimateBitrateBySize(stats.size);

    return Song(
      id: _uuid.v4(),
      title: resolvedTitle,
      artist: resolvedArtist,
      album: resolvedAlbum,
      filePath: filePath,
      fileName: fileName,
      format: ext,
      fileSize: stats.size,
      importedAt: now,
      updatedAt: now,
      durationMs: resolvedDurationMs,
      bitrate: resolvedBitrate,
      sampleRate: resolvedSampleRate,
      channels: resolvedChannels,
      bitDepth: resolvedBitDepth,
      navidromeId: navidromeId,
      artworkUrl: artworkUrl,
    );
  }

  _ParsedMetadata? _parseMetadata(String ext, Uint8List bytes, int fileSize) {
    try {
      if (ext == 'wav') return _parseWavMetadata(bytes);
      if (ext == 'dsf') return _parseDsfMetadata(bytes, fileSize);
      if (ext == 'flac') return _parseFlacMetadata(bytes, fileSize);
    } catch (_) {}
    return null;
  }

  _ParsedMetadata? _parseFlacMetadata(Uint8List bytes, int fileSize) {
    if (bytes.length < 42) return null;
    if (String.fromCharCodes(bytes.sublist(0, 4)) != 'fLaC') return null;

    int offset = 4;
    while (offset + 4 <= bytes.length) {
      final header = bytes[offset];
      final isLast = (header & 0x80) != 0;
      final blockType = header & 0x7F;
      final length = (bytes[offset + 1] << 16) | (bytes[offset + 2] << 8) | bytes[offset + 3];
      final dataOffset = offset + 4;

      if (dataOffset + length > bytes.length) return null;

      if (blockType == 0 && length >= 34) {
        final q = dataOffset + 10;
        if (q + 8 > bytes.length) return null;

        final sampleRate = (bytes[q] << 12) | (bytes[q + 1] << 4) | ((bytes[q + 2] & 0xF0) >> 4);
        final channels = ((bytes[q + 2] & 0x0E) >> 1) + 1;
        final bitDepth = (((bytes[q + 2] & 0x01) << 4) | ((bytes[q + 3] & 0xF0) >> 4)) + 1;
        final totalSamples = ((bytes[q + 3] & 0x0F) << 32) |
            (bytes[q + 4] << 24) |
            (bytes[q + 5] << 16) |
            (bytes[q + 6] << 8) |
            bytes[q + 7];

        if (sampleRate <= 0 || channels <= 0 || bitDepth <= 0) return null;

        final durationMs = totalSamples > 0 ? ((totalSamples / sampleRate) * 1000).round() : null;
        final bitrate = durationMs != null && durationMs > 0 ? ((fileSize * 8 * 1000) / durationMs).round() : null;

        return _ParsedMetadata(
          sampleRate: sampleRate,
          channels: channels,
          bitDepth: bitDepth,
          durationMs: durationMs,
          bitrate: bitrate,
        );
      }

      offset = dataOffset + length;
      if (isLast) break;
    }

    return null;
  }

  _ParsedMetadata? _parseWavMetadata(Uint8List bytes) {
    if (bytes.length < 44) return null;
    if (String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF') return null;
    if (String.fromCharCodes(bytes.sublist(8, 12)) != 'WAVE') return null;

    int offset = 12;
    int? channels;
    int? sampleRate;
    int? bitDepth;
    int? byteRate;
    int dataSize = 0;

    while (offset + 8 <= bytes.length) {
      final chunkId = String.fromCharCodes(bytes.sublist(offset, offset + 4));
      final chunkSize = _readUint32LE(bytes, offset + 4);
      final chunkData = offset + 8;

      if (chunkId == 'fmt ' && chunkData + 16 <= bytes.length) {
        channels = _readUint16LE(bytes, chunkData + 2);
        sampleRate = _readUint32LE(bytes, chunkData + 4);
        byteRate = _readUint32LE(bytes, chunkData + 8);
        bitDepth = _readUint16LE(bytes, chunkData + 14);
      }

      if (chunkId == 'data') {
        dataSize = chunkSize;
        break;
      }

      offset = chunkData + chunkSize + (chunkSize.isOdd ? 1 : 0);
    }

    if (sampleRate == null || channels == null || bitDepth == null) return null;

    final durationMs = (byteRate != null && byteRate > 0 && dataSize > 0) ? ((dataSize / byteRate) * 1000).round() : null;
    final bitrate = byteRate != null && byteRate > 0 ? byteRate * 8 : null;

    return _ParsedMetadata(
      sampleRate: sampleRate,
      channels: channels,
      bitDepth: bitDepth,
      durationMs: durationMs,
      bitrate: bitrate,
    );
  }

  _ParsedMetadata? _parseDsfMetadata(Uint8List bytes, int fileSize) {
    if (bytes.length < 80) return null;

    if (bytes[0] != 0x44 || bytes[1] != 0x53 || bytes[2] != 0x44 || bytes[3] != 0x20) {
      return null;
    }

    final bd = ByteData.sublistView(bytes);

    int fmtIndex = -1;
    final searchLimit = bytes.length - 52;
    for (int i = 0; i < searchLimit; i++) {
      if (bytes[i] == 0x66 && bytes[i + 1] == 0x6D && bytes[i + 2] == 0x74 && bytes[i + 3] == 0x20) {
        fmtIndex = i;
        break;
      }
    }

    if (fmtIndex < 0 || fmtIndex + 52 > bytes.length) return null;

    try {
      final channels = bd.getUint32(fmtIndex + 24, Endian.little);
      final sampleRate = bd.getUint32(fmtIndex + 28, Endian.little);
      final bitsPerSample = bd.getUint32(fmtIndex + 32, Endian.little);
      final sampleCount = bd.getUint64(fmtIndex + 36, Endian.little);

      if (channels <= 0 || sampleRate <= 0 || bitsPerSample <= 0) return null;

      final durationMs = sampleRate > 0 ? ((sampleCount / sampleRate) * 1000).round() : null;
      final bitrate = sampleRate * channels * bitsPerSample;

      return _ParsedMetadata(
        sampleRate: sampleRate,
        channels: channels,
        bitDepth: bitsPerSample,
        durationMs: durationMs != null && durationMs > 0 ? durationMs : null,
        bitrate: bitrate > 0 ? bitrate : _estimateBitrateBySize(fileSize),
      );
    } catch (_) {
      return _ParsedMetadata(
        sampleRate: 2822400,
        channels: 2,
        bitDepth: 1,
        durationMs: null,
        bitrate: _estimateBitrateBySize(fileSize),
      );
    }
  }

  int _readUint16LE(Uint8List bytes, int offset) => bytes[offset] | (bytes[offset + 1] << 8);

  int _readUint32LE(Uint8List bytes, int offset) =>
      bytes[offset] | (bytes[offset + 1] << 8) | (bytes[offset + 2] << 16) | (bytes[offset + 3] << 24);

  int _estimateBitrateBySize(int size) {
    if (size > 55 * 1024 * 1024) return 320000;
    if (size > 25 * 1024 * 1024) return 256000;
    if (size > 10 * 1024 * 1024) return 192000;
    return 128000;
  }

  int _estimateSampleRate(String ext) {
    switch (ext) {
      case 'dsf':
      case 'dff':
        return 2822400;
      default:
        return 44100;
    }
  }

  int _estimateBitDepth(String ext) {
    switch (ext) {
      case 'dsf':
      case 'dff':
        return 1;
      case 'wav':
      case 'aiff':
      case 'aif':
        return 24;
      default:
        return 16;
    }
  }
}

class _ParsedMetadata {
  const _ParsedMetadata({
    required this.sampleRate,
    required this.channels,
    required this.bitDepth,
    required this.durationMs,
    required this.bitrate,
  });

  final int sampleRate;
  final int channels;
  final int bitDepth;
  final int? durationMs;
  final int? bitrate;
}
