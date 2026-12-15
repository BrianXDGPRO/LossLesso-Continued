import 'dart:convert';

class NavidromeConfig {
  const NavidromeConfig({
    required this.serverUrl,
    required this.username,
    required this.password,
    this.serverVersion,
    this.isOpenSubsonic = false,
  });

  final String serverUrl;
  final String username;
  final String password;
  final String? serverVersion;
  final bool isOpenSubsonic;

  String get normalizedServerUrl {
    var url = serverUrl.trim();
    if (url.isNotEmpty && !url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  bool get isValid => normalizedServerUrl.isNotEmpty && username.trim().isNotEmpty && password.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'serverUrl': serverUrl,
        'username': username,
        'password': password,
        'serverVersion': serverVersion,
        'isOpenSubsonic': isOpenSubsonic,
      };

  String encodeJson() => jsonEncode(toJson());

  static NavidromeConfig? decodeJson(String raw) {
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return NavidromeConfig(
        serverUrl: map['serverUrl'] as String? ?? '',
        username: map['username'] as String? ?? '',
        password: map['password'] as String? ?? '',
        serverVersion: map['serverVersion'] as String?,
        isOpenSubsonic: map['isOpenSubsonic'] as bool? ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  NavidromeConfig copyWith({
    String? serverUrl,
    String? username,
    String? password,
    String? serverVersion,
    bool? isOpenSubsonic,
  }) {
    return NavidromeConfig(
      serverUrl: serverUrl ?? this.serverUrl,
      username: username ?? this.username,
      password: password ?? this.password,
      serverVersion: serverVersion ?? this.serverVersion,
      isOpenSubsonic: isOpenSubsonic ?? this.isOpenSubsonic,
    );
  }
}
