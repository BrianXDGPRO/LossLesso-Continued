import '../../../../core/file/local_file_service.dart';

class LocalTrack {
  const LocalTrack({
    required this.path,
    required this.fileName,
    required this.title,
    required this.artist,
    required this.album,
    required this.folderName,
    required this.folderPath,
    required this.format,
    required this.fileSize,
    required this.modifiedAt,
    this.durationSec = 0,
    this.sampleRate,
    this.bitrateKbps,
    this.bitDepth,
    this.channels,
  });

  final String path;
  final String fileName;
  final String title;
  final String artist;
  final String album;
  final String folderName;
  final String folderPath;
  final String format;
  final int fileSize;
  final DateTime modifiedAt;
  final int durationSec;
  final int? sampleRate;
  final int? bitrateKbps;
  final int? bitDepth;
  final int? channels;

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
    return isLossless &&
        ((sampleRate ?? 0) > 48000 ||
            (bitDepth ?? 0) > 16 ||
            format.toLowerCase() == 'dsf' ||
            format.toLowerCase() == 'dff');
  }

  String get qualityBadge {
    final ext = format.toUpperCase();
    final parts = <String>[ext];
    if (bitDepth != null && sampleRate != null && sampleRate! > 0) {
      parts.add('$bitDepth/${(sampleRate! / 1000).toStringAsFixed(1)}');
    } else if (sampleRate != null && sampleRate! > 0) {
      parts.add('${(sampleRate! / 1000).toStringAsFixed(1)} kHz');
    } else if (bitrateKbps != null && bitrateKbps! > 0) {
      parts.add('$bitrateKbps kbps');
    }
    return parts.join(' • ');
  }

  static bool isSupportedExtension(String extWithoutDot) {
    return LocalFileService.supportedExtensions.contains(extWithoutDot.toLowerCase());
  }
}

class LocalAlbum {
  const LocalAlbum({
    required this.id,
    required this.name,
    required this.artist,
    required this.coverTrackPath,
    required this.coverFormat,
    required this.tracks,
  });

  final String id;
  final String name;
  final String artist;
  final String? coverTrackPath;
  final String coverFormat;
  final List<LocalTrack> tracks;

  int get songCount => tracks.length;
}

class LocalArtist {
  const LocalArtist({
    required this.id,
    required this.name,
    required this.coverTrackPath,
    required this.coverFormat,
    required this.albumCount,
    required this.tracks,
  });

  final String id;
  final String name;
  final String? coverTrackPath;
  final String coverFormat;
  final int albumCount;
  final List<LocalTrack> tracks;
}

class LocalFolder {
  const LocalFolder({
    required this.path,
    required this.name,
    required this.coverTrackPath,
    required this.coverFormat,
    required this.tracks,
  });

  final String path;
  final String name;
  final String? coverTrackPath;
  final String coverFormat;
  final List<LocalTrack> tracks;

  int get songCount => tracks.length;
}
