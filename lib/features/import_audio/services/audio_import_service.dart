import 'dart:io';
import 'dart:typed_data';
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

    final copiedPath = await _localFileService.copyIntoAppLibrary(selectedPath);
    final file = File(copiedPath);
    final stats = await file.stat();

    final now = DateTime.now();
    final fileName = p.basename(copiedPath);
    final ext = p.extension(copiedPath).replaceAll('.', '').toLowerCase();
    // Read only the first 4MB to prevent OutOfMemoryError crashes on massive DSF/FLAC files
    final raf = await file.open(mode: FileMode.read);
    final bytes = await raf.read(4 * 1024 * 1024);
    await raf.close();

    final metadata = _parseMetadata(ext, bytes, stats.size);

    final sampleRate = metadata?.sampleRate ?? _estimateSampleRate(ext);
    final channels = metadata?.channels ?? 2;
    final bitDepth = metadata?.bitDepth ?? _estimateBitDepth(ext);
    final durationMs = metadata?.durationMs;
    final bitrate = metadata?.bitrate ?? _estimateBitrateBySize(stats.size);

    return Song(
      id: _uuid.v4(),
      title: p.basenameWithoutExtension(fileName),
      filePath: copiedPath,
      fileName: fileName,
      format: ext,
      fileSize: stats.size,
      importedAt: now,
      updatedAt: now,
      durationMs: durationMs,
      bitrate: bitrate,
      sampleRate: sampleRate,
      channels: channels,
      bitDepth: bitDepth,
    );
  }

  _ParsedMetadata? _parseMetadata(String ext, Uint8List bytes, int fileSize) {
    if (ext == 'wav') return _parseWavMetadata(bytes);
    if (ext == 'dsf') return _parseDsfMetadata(bytes, fileSize);
    if (ext == 'flac') return _parseFlacMetadata(bytes, fileSize);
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

      if (dataOffset + length > bytes.length) {
        return null;
      }

      if (blockType == 0 && length >= 34) {
        final p = dataOffset + 10;
        final sampleRate =
            (bytes[p] << 12) | (bytes[p + 1] << 4) | ((bytes[p + 2] & 0xF0) >> 4);
        final channels = ((bytes[p + 2] & 0x0E) >> 1) + 1;
        final bitDepth = (((bytes[p + 2] & 0x01) << 4) | ((bytes[p + 3] & 0xF0) >> 4)) + 1;
        final totalSamples = ((bytes[p + 3] & 0x0F) << 32) |
            (bytes[p + 4] << 24) |
            (bytes[p + 5] << 16) |
            (bytes[p + 6] << 8) |
            bytes[p + 7];

        if (sampleRate <= 0 || channels <= 0 || bitDepth <= 0) {
          return null;
        }

        final durationMs = totalSamples > 0
            ? ((totalSamples / sampleRate) * 1000).round()
            : null;
        final bitrate = durationMs != null && durationMs > 0
            ? ((fileSize * 8 * 1000) / durationMs).round()
            : null;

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

    final durationMs = (byteRate != null && byteRate > 0 && dataSize > 0)
        ? ((dataSize / byteRate) * 1000).round()
        : null;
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
    if (String.fromCharCodes(bytes.sublist(0, 4)) != 'DSD ') return null;

    final fmtIndex = _indexOfAscii(bytes, 'fmt ');
    if (fmtIndex < 0 || fmtIndex + 52 > bytes.length) return null;

    final channels = _readUint32LE(bytes, fmtIndex + 24);
    final sampleRate = _readUint32LE(bytes, fmtIndex + 28);
    final bitsPerSample = _readUint32LE(bytes, fmtIndex + 32);
    final sampleCount = _readUint64LE(bytes, fmtIndex + 36);

    if (channels <= 0 || sampleRate <= 0 || bitsPerSample <= 0) return null;

    final durationMs = ((sampleCount / sampleRate) * 1000).round();
    final bitrate = sampleRate * channels * bitsPerSample;

    return _ParsedMetadata(
      sampleRate: sampleRate,
      channels: channels,
      bitDepth: bitsPerSample,
      durationMs: durationMs > 0 ? durationMs : null,
      bitrate: bitrate > 0 ? bitrate : _estimateBitrateBySize(fileSize),
    );
  }

  int _indexOfAscii(Uint8List bytes, String value) {
    final pattern = value.codeUnits;
    for (int i = 0; i <= bytes.length - pattern.length; i++) {
      bool match = true;
      for (int j = 0; j < pattern.length; j++) {
        if (bytes[i + j] != pattern[j]) {
          match = false;
          break;
        }
      }
      if (match) return i;
    }
    return -1;
  }

  int _readUint16LE(Uint8List bytes, int offset) {
    return bytes[offset] | (bytes[offset + 1] << 8);
  }

  int _readUint32LE(Uint8List bytes, int offset) {
    return bytes[offset] |
        (bytes[offset + 1] << 8) |
        (bytes[offset + 2] << 16) |
        (bytes[offset + 3] << 24);
  }

  int _readUint64LE(Uint8List bytes, int offset) {
    return bytes[offset] |
        (bytes[offset + 1] << 8) |
        (bytes[offset + 2] << 16) |
        (bytes[offset + 3] << 24) |
        (bytes[offset + 4] << 32) |
        (bytes[offset + 5] << 40) |
        (bytes[offset + 6] << 48) |
        (bytes[offset + 7] << 56);
  }

  int _estimateBitrateBySize(int size) {
    if (size > 55 * 1024 * 1024) return 320000;
    if (size > 25 * 1024 * 1024) return 256000;
    if (size > 10 * 1024 * 1024) return 192000;
    return 128000;
  }

  int _estimateSampleRate(String ext) {
    switch (ext) {
      case 'dsf':
        return 2822400;
      case 'wav':
      case 'flac':
        return 44100;
      default:
        return 44100;
    }
  }

  int _estimateBitDepth(String ext) {
    switch (ext) {
      case 'dsf':
        return 1;
      case 'wav':
        return 24;
      case 'flac':
        return 16;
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
