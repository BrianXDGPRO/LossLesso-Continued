class NavidromeServerInfo {
  const NavidromeServerInfo({
    required this.serverVersion,
    required this.isOpenSubsonic,
    this.type,
  });

  final String serverVersion;
  final bool isOpenSubsonic;
  final String? type;
}

class NavidromeArtist {
  const NavidromeArtist({
    required this.id,
    required this.name,
    this.albumCount = 0,
    this.coverArt,
  });

  final String id;
  final String name;
  final int albumCount;
  final String? coverArt;

  factory NavidromeArtist.fromJson(Map<String, dynamic> json) {
    return NavidromeArtist(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? 'Artista desconocido',
      albumCount: (json['albumCount'] as num?)?.toInt() ?? 0,
      coverArt: json['coverArt']?.toString(),
    );
  }
}

class NavidromeAlbum {
  const NavidromeAlbum({
    required this.id,
    required this.name,
    required this.artist,
    this.artistId,
    this.coverArt,
    this.songCount = 0,
    this.durationSec = 0,
    this.year,
    this.genre,
  });

  final String id;
  final String name;
  final String artist;
  final String? artistId;
  final String? coverArt;
  final int songCount;
  final int durationSec;
  final int? year;
  final String? genre;

  factory NavidromeAlbum.fromJson(Map<String, dynamic> json) {
    return NavidromeAlbum(
      id: json['id']?.toString() ?? '',
      name: (json['name'] ?? json['title'] ?? 'Álbum').toString(),
      artist: (json['artist'] ?? 'Varios artistas').toString(),
      artistId: json['artistId']?.toString(),
      coverArt: json['coverArt']?.toString(),
      songCount: (json['songCount'] as num?)?.toInt() ?? 0,
      durationSec: (json['duration'] as num?)?.toInt() ?? 0,
      year: (json['year'] as num?)?.toInt(),
      genre: json['genre'] as String?,
    );
  }
}

class NavidromeTrack {
  const NavidromeTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.albumId,
    this.trackNumber,
    this.durationSec = 0,
    this.bitRateKbps,
    this.samplingRate,
    this.bitDepth,
    this.channelCount,
    this.suffix = '',
    this.contentType,
    this.size,
    this.coverArt,
    this.path,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String? albumId;
  final int? trackNumber;
  final int durationSec;
  final int? bitRateKbps;
  final int? samplingRate;
  final int? bitDepth;
  final int? channelCount;
  final String suffix;
  final String? contentType;
  final int? size;
  final String? coverArt;
  final String? path;

  bool get isLossless {
    final s = suffix.toLowerCase();
    return s == 'flac' || s == 'wav' || s == 'alac' || s == 'aiff' || s == 'aif' || s == 'dsf' || s == 'dff' || s == 'wv' || s == 'ape';
  }

  bool get isHiRes {
    return isLossless && ((samplingRate ?? 0) > 48000 || (bitDepth ?? 0) > 16 || suffix.toLowerCase() == 'dsf');
  }

  String get qualityBadge {
    final fmt = suffix.isNotEmpty ? suffix.toUpperCase() : 'AUDIO';
    if (isLossless) {
      if (bitDepth != null && samplingRate != null) {
        final khz = (samplingRate! / 1000.0);
        final khzStr = khz == khz.roundToDouble() ? '${khz.round()}' : khz.toStringAsFixed(1);
        return '$fmt $bitDepth/$khzStr';
      }
      if (bitRateKbps != null && bitRateKbps! > 0) return '$fmt ${bitRateKbps}k';
      return fmt;
    }
    if (bitRateKbps != null && bitRateKbps! > 0) return '$fmt ${bitRateKbps}k';
    return fmt;
  }

  factory NavidromeTrack.fromJson(Map<String, dynamic> json) {
    return NavidromeTrack(
      id: json['id']?.toString() ?? '',
      title: (json['title'] ?? 'Pista').toString(),
      artist: (json['artist'] ?? 'Artista desconocido').toString(),
      album: (json['album'] ?? '').toString(),
      albumId: json['albumId']?.toString(),
      trackNumber: (json['track'] as num?)?.toInt(),
      durationSec: (json['duration'] as num?)?.toInt() ?? 0,
      bitRateKbps: (json['bitRate'] as num?)?.toInt(),
      samplingRate: (json['samplingRate'] as num?)?.toInt(),
      bitDepth: (json['bitDepth'] as num?)?.toInt(),
      channelCount: (json['channelCount'] as num?)?.toInt(),
      suffix: (json['suffix'] ?? '').toString().toLowerCase(),
      contentType: json['contentType'] as String?,
      size: (json['size'] as num?)?.toInt(),
      coverArt: json['coverArt']?.toString(),
      path: json['path'] as String?,
    );
  }
}

class NavidromePlaylist {
  const NavidromePlaylist({
    required this.id,
    required this.name,
    this.songCount = 0,
    this.durationSec = 0,
    this.coverArt,
    this.comment,
  });

  final String id;
  final String name;
  final int songCount;
  final int durationSec;
  final String? coverArt;
  final String? comment;

  factory NavidromePlaylist.fromJson(Map<String, dynamic> json) {
    return NavidromePlaylist(
      id: json['id']?.toString() ?? '',
      name: (json['name'] ?? 'Playlist').toString(),
      songCount: (json['songCount'] as num?)?.toInt() ?? 0,
      durationSec: (json['duration'] as num?)?.toInt() ?? 0,
      coverArt: json['coverArt']?.toString(),
      comment: json['comment'] as String?,
    );
  }
}

class NavidromeSearchResult {
  const NavidromeSearchResult({
    this.artists = const [],
    this.albums = const [],
    this.songs = const [],
  });

  final List<NavidromeArtist> artists;
  final List<NavidromeAlbum> albums;
  final List<NavidromeTrack> songs;

  bool get isEmpty => artists.isEmpty && albums.isEmpty && songs.isEmpty;
}
