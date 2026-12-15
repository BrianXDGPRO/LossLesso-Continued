import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:losslesso/features/navidrome/data/navidrome_api_service.dart';
import 'package:losslesso/features/navidrome/domain/entities/navidrome_config.dart';
import 'package:losslesso/features/navidrome/domain/entities/navidrome_models.dart';

void main() {
  group('NavidromeConfig & Subsonic Auth', () {
    test('normalizes server URL cleanly', () {
      const cfg1 = NavidromeConfig(serverUrl: '192.168.1.50:4533/', username: 'u', password: 'p');
      const cfg2 = NavidromeConfig(serverUrl: 'https://music.example.com///', username: 'u', password: 'p');
      expect(cfg1.normalizedServerUrl, equals('http://192.168.1.50:4533'));
      expect(cfg2.normalizedServerUrl, equals('https://music.example.com'));
    });

    test('computes salted MD5 token according to Subsonic v1.16.1 spec', () {
      final api = NavidromeApiService();
      const cfg = NavidromeConfig(
        serverUrl: 'http://10.0.2.2:4533',
        username: 'brian',
        password: 'secret_password',
      );
      const salt = 'abc123salt';
      final expectedToken = md5.convert(utf8.encode('secret_password$salt')).toString();

      final params = api.buildAuthParams(cfg, fixedSalt: salt);
      expect(params['u'], equals('brian'));
      expect(params['s'], equals(salt));
      expect(params['t'], equals(expectedToken));
      expect(params['v'], equals('1.16.1'));
      expect(params['c'], equals('LossLesso'));
      expect(params['f'], equals('json'));

      final randomSalt = api.generateSalt(random: Random(42));
      expect(randomSalt.length, equals(12));
    });

    test('builds raw stream and coverArt URLs properly', () {
      final api = NavidromeApiService();
      const cfg = NavidromeConfig(
        serverUrl: 'http://10.0.2.2:4533',
        username: 'user',
        password: 'pw',
      );

      final streamUri = Uri.parse(api.buildStreamUrl(cfg, 'track-99', raw: true));
      expect(streamUri.path, equals('/rest/stream.view'));
      expect(streamUri.queryParameters['id'], equals('track-99'));
      expect(streamUri.queryParameters['format'], equals('raw'));

      final coverUri = Uri.parse(api.buildCoverArtUrl(cfg, 'al-12', size: 600));
      expect(coverUri.path, equals('/rest/getCoverArt.view'));
      expect(coverUri.queryParameters['id'], equals('al-12'));
      expect(coverUri.queryParameters['size'], equals('600'));
    });
  });

  group('Subsonic JSON parsing & error handling', () {
    test('parses valid subsonic-response and throws NavidromeApiException on error', () {
      const okJson = '''
      {
        "subsonic-response": {
          "status": "ok",
          "version": "1.16.1",
          "openSubsonic": true,
          "serverVersion": "0.53.3"
        }
      }
      ''';
      final parsed = NavidromeApiService.parseSubsonicResponseBody(okJson);
      expect(parsed['serverVersion'], equals('0.53.3'));
      expect(parsed['openSubsonic'], isTrue);

      const errJson = '''
      {
        "subsonic-response": {
          "status": "failed",
          "error": { "code": 40, "message": "Wrong username or password" }
        }
      }
      ''';
      expect(
        () => NavidromeApiService.parseSubsonicResponseBody(errJson),
        throwsA(
          isA<NavidromeApiException>()
              .having((e) => e.code, 'code', 40)
              .having((e) => e.message, 'message', contains('Wrong username')),
        ),
      );
    });

    test('parses NavidromeTrack with lossless & hi-res quality badges', () {
      final hiRes = NavidromeTrack.fromJson({
        'id': 't1',
        'title': 'Take Five',
        'artist': 'Dave Brubeck',
        'album': 'Time Out',
        'suffix': 'flac',
        'samplingRate': 96000,
        'bitDepth': 24,
        'bitRate': 2850,
      });
      expect(hiRes.isLossless, isTrue);
      expect(hiRes.isHiRes, isTrue);
      expect(hiRes.qualityBadge, equals('FLAC 24/96'));

      final mp3 = NavidromeTrack.fromJson({
        'id': 't2',
        'title': 'Demo',
        'suffix': 'mp3',
        'bitRate': 320,
      });
      expect(mp3.isLossless, isFalse);
      expect(mp3.isHiRes, isFalse);
      expect(mp3.qualityBadge, equals('MP3 320k'));
    });
  });
}
