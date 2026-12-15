import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/entities/navidrome_config.dart';
import '../domain/entities/navidrome_models.dart';

class NavidromeApiException implements Exception {
  const NavidromeApiException(this.message, {this.code});

  final String message;
  final int? code;

  @override
  String toString() => code != null ? 'NavidromeError($code): $message' : message;
}

class NavidromeApiService {
  NavidromeApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const String _apiVersion = '1.16.1';
  static const String _clientName = 'LossLesso';
  static const _saltChars = 'abcdefghijklmnopqrstuvwxyz0123456789';

  String generateSalt({int length = 12, Random? random}) {
    final rng = random ?? Random.secure();
    return List.generate(length, (_) => _saltChars[rng.nextInt(_saltChars.length)]).join();
  }

  String computeToken(String password, String salt) {
    final digest = md5.convert(utf8.encode('$password$salt'));
    return digest.toString();
  }

  Map<String, String> buildAuthParams(NavidromeConfig config, {String? fixedSalt}) {
    final salt = fixedSalt ?? generateSalt();
    final token = computeToken(config.password, salt);
    return <String, String>{
      'u': config.username.trim(),
      't': token,
      's': salt,
      'v': _apiVersion,
      'c': _clientName,
      'f': 'json',
    };
  }

  Uri buildEndpointUri(
    NavidromeConfig config,
    String endpoint, {
    Map<String, String> extraParams = const {},
    String? fixedSalt,
  }) {
    final base = config.normalizedServerUrl;
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint.substring(1) : endpoint;
    final auth = buildAuthParams(config, fixedSalt: fixedSalt);
    final merged = <String, String>{...auth, ...extraParams};
    return Uri.parse('$base/rest/$cleanEndpoint').replace(queryParameters: merged);
  }

  String buildCoverArtUrl(NavidromeConfig config, String coverArtId, {int size = 500}) {
    return buildEndpointUri(
      config,
      'getCoverArt.view',
      extraParams: {'id': coverArtId, 'size': size.toString()},
    ).toString();
  }

  String buildStreamUrl(NavidromeConfig config, String songId, {bool raw = true}) {
    return buildEndpointUri(
      config,
      'stream.view',
      extraParams: {
        'id': songId,
        if (raw) 'format': 'raw',
      },
    ).toString();
  }

  String buildDownloadUrl(NavidromeConfig config, String songId) {
    return buildEndpointUri(
      config,
      'download.view',
      extraParams: {'id': songId},
    ).toString();
  }

  Future<Map<String, dynamic>> _getSubsonic(
    NavidromeConfig config,
    String endpoint, {
    Map<String, String> params = const {},
    Duration timeout = const Duration(seconds: 15),
  }) async {
    if (config.normalizedServerUrl.isEmpty) {
      throw const NavidromeApiException('Ingresa la URL del servidor Navidrome.');
    }
    final uri = buildEndpointUri(config, endpoint, extraParams: params);

    http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const NavidromeApiException('Tiempo de espera agotado al conectar con Navidrome.');
    } on SocketException catch (e) {
      throw NavidromeApiException('No se pudo conectar al servidor: ${e.message}');
    } catch (e) {
      throw NavidromeApiException('Error de red: $e');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NavidromeApiException(
        'Respuesta HTTP ${response.statusCode} del servidor.',
        code: response.statusCode,
      );
    }

    return parseSubsonicResponseBody(utf8.decode(response.bodyBytes));
  }

  /// Parses raw JSON body from a Subsonic/OpenSubsonic REST response.
  static Map<String, dynamic> parseSubsonicResponseBody(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const NavidromeApiException('Respuesta inválida del servidor.');
    }
    final subsonic = decoded['subsonic-response'];
    if (subsonic is! Map<String, dynamic>) {
      throw const NavidromeApiException('El servidor no devolvió un payload Subsonic válido.');
    }
    final status = subsonic['status'] as String? ?? 'failed';
    if (status != 'ok') {
      final err = subsonic['error'];
      if (err is Map<String, dynamic>) {
        final code = (err['code'] as num?)?.toInt();
        final msg = (err['message'] as String?) ?? 'Error desconocido de Subsonic';
        throw NavidromeApiException(msg, code: code);
      }
      throw const NavidromeApiException('Autenticación o petición rechazada por Navidrome.');
    }
    return subsonic;
  }

  Future<NavidromeServerInfo> ping(NavidromeConfig config) async {
    final data = await _getSubsonic(config, 'ping.view', timeout: const Duration(seconds: 10));
    return NavidromeServerInfo(
      serverVersion: (data['serverVersion'] ?? data['version'] ?? 'Subsonic').toString(),
      isOpenSubsonic: data['openSubsonic'] as bool? ?? false,
      type: data['type'] as String?,
    );
  }

  Future<List<NavidromeAlbum>> getAlbumList(
    NavidromeConfig config, {
    String type = 'newest',
    int size = 30,
    int offset = 0,
  }) async {
    final data = await _getSubsonic(
      config,
      'getAlbumList2.view',
      params: {
        'type': type,
        'size': size.toString(),
        'offset': offset.toString(),
      },
    );
    final listWrapper = data['albumList2'] as Map<String, dynamic>?;
    final rawAlbums = listWrapper?['album'] as List<dynamic>? ?? const [];
    return rawAlbums.whereType<Map<String, dynamic>>().map(NavidromeAlbum.fromJson).toList();
  }

  Future<({NavidromeAlbum album, List<NavidromeTrack> tracks})> getAlbum(
    NavidromeConfig config,
    String albumId,
  ) async {
    final data = await _getSubsonic(
      config,
      'getAlbum.view',
      params: {'id': albumId},
    );
    final albumMap = data['album'] as Map<String, dynamic>?;
    if (albumMap == null) {
      throw const NavidromeApiException('Álbum no encontrado.');
    }
    final album = NavidromeAlbum.fromJson(albumMap);
    final rawSongs = albumMap['song'] as List<dynamic>? ?? const [];
    final tracks = rawSongs.whereType<Map<String, dynamic>>().map(NavidromeTrack.fromJson).toList();
    return (album: album, tracks: tracks);
  }

  Future<List<NavidromeArtist>> getArtists(NavidromeConfig config) async {
    final data = await _getSubsonic(config, 'getArtists.view');
    final artistsWrapper = data['artists'] as Map<String, dynamic>?;
    final indexes = artistsWrapper?['index'] as List<dynamic>? ?? const [];
    final result = <NavidromeArtist>[];
    for (final idx in indexes) {
      if (idx is Map<String, dynamic>) {
        final rawList = idx['artist'] as List<dynamic>? ?? const [];
        for (final a in rawList) {
          if (a is Map<String, dynamic>) {
            result.add(NavidromeArtist.fromJson(a));
          }
        }
      }
    }
    return result;
  }

  Future<({NavidromeArtist artist, List<NavidromeAlbum> albums})> getArtist(
    NavidromeConfig config,
    String artistId,
  ) async {
    final data = await _getSubsonic(config, 'getArtist.view', params: {'id': artistId});
    final artistMap = data['artist'] as Map<String, dynamic>?;
    if (artistMap == null) {
      throw const NavidromeApiException('Artista no encontrado.');
    }
    final artist = NavidromeArtist.fromJson(artistMap);
    final rawAlbums = artistMap['album'] as List<dynamic>? ?? const [];
    final albums = rawAlbums.whereType<Map<String, dynamic>>().map(NavidromeAlbum.fromJson).toList();
    return (artist: artist, albums: albums);
  }

  Future<List<NavidromePlaylist>> getPlaylists(NavidromeConfig config) async {
    final data = await _getSubsonic(config, 'getPlaylists.view');
    final wrapper = data['playlists'] as Map<String, dynamic>?;
    final rawList = wrapper?['playlist'] as List<dynamic>? ?? const [];
    return rawList.whereType<Map<String, dynamic>>().map(NavidromePlaylist.fromJson).toList();
  }

  Future<({NavidromePlaylist playlist, List<NavidromeTrack> tracks})> getPlaylist(
    NavidromeConfig config,
    String playlistId,
  ) async {
    final data = await _getSubsonic(config, 'getPlaylist.view', params: {'id': playlistId});
    final plMap = data['playlist'] as Map<String, dynamic>?;
    if (plMap == null) {
      throw const NavidromeApiException('Playlist no encontrada.');
    }
    final playlist = NavidromePlaylist.fromJson(plMap);
    final rawEntries = plMap['entry'] as List<dynamic>? ?? const [];
    final tracks = rawEntries.whereType<Map<String, dynamic>>().map(NavidromeTrack.fromJson).toList();
    return (playlist: playlist, tracks: tracks);
  }

  Future<NavidromeSearchResult> search(NavidromeConfig config, String query) async {
    final data = await _getSubsonic(
      config,
      'search3.view',
      params: {
        'query': query.trim(),
        'artistCount': '15',
        'albumCount': '20',
        'songCount': '40',
      },
    );
    final resultMap = data['searchResult3'] as Map<String, dynamic>?;
    if (resultMap == null) return const NavidromeSearchResult();

    final artists = (resultMap['artist'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(NavidromeArtist.fromJson)
        .toList();
    final albums = (resultMap['album'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(NavidromeAlbum.fromJson)
        .toList();
    final songs = (resultMap['song'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(NavidromeTrack.fromJson)
        .toList();

    return NavidromeSearchResult(artists: artists, albums: albums, songs: songs);
  }

  /// Streams untouched original audio from `download.view` straight to app library disk (zero RAM buffering).
  Future<String> downloadTrack(
    NavidromeConfig config,
    NavidromeTrack track, {
    void Function(double progress)? onProgress,
  }) async {
    final uri = Uri.parse(buildDownloadUrl(config, track.id));
    final request = http.Request('GET', uri);
    final streamed = await _client.send(request).timeout(const Duration(seconds: 30));

    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw NavidromeApiException(
        'Error al descargar pista (HTTP ${streamed.statusCode}).',
        code: streamed.statusCode,
      );
    }

    final appDir = await getApplicationDocumentsDirectory();
    final libraryDir = Directory(p.join(appDir.path, 'library'));
    if (!await libraryDir.exists()) {
      await libraryDir.create(recursive: true);
    }

    final safeTitle = track.title.replaceAll(RegExp(r'[^a-zA-Z0-9._ -]'), '_').trim();
    final safeExt = track.suffix.isNotEmpty ? track.suffix.toLowerCase() : 'flac';
    final fileName = '${safeTitle.isEmpty ? track.id : safeTitle}.$safeExt';
    var destPath = p.join(libraryDir.path, fileName);
    if (await File(destPath).exists()) {
      destPath = p.join(libraryDir.path, 'nd_${track.id}_$fileName');
    }

    final file = File(destPath);
    final sink = file.openWrite();
    final totalBytes = streamed.contentLength ?? track.size ?? 0;
    int received = 0;

    try {
      await for (final chunk in streamed.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (totalBytes > 0 && onProgress != null) {
          onProgress((received / totalBytes).clamp(0.0, 1.0));
        }
      }
      await sink.flush();
      await sink.close();
      return destPath;
    } catch (e) {
      try {
        await sink.close();
      } catch (_) {}
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
      rethrow;
    }
  }
}
