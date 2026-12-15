import 'dart:collection';
import 'dart:io';
import 'dart:typed_data';

import 'package:audiotags/audiotags.dart';
import 'package:flutter/material.dart';

import '../../features/library/domain/entities/song.dart';

class SongArtwork extends StatefulWidget {
  const SongArtwork({
    super.key,
    required this.song,
    this.size = 52,
    this.borderRadius = 14,
  });

  final Song song;
  final double size;
  final double borderRadius;

  @override
  State<SongArtwork> createState() => _SongArtworkState();
}

class _SongArtworkState extends State<SongArtwork> {
  static const int _maxCacheEntries = 60;
  static final LinkedHashMap<String, Uint8List?> _artworkCache = LinkedHashMap<String, Uint8List?>();

  Uint8List? _pixels;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadArtwork();
  }

  @override
  void didUpdateWidget(covariant SongArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.song.id != widget.song.id || oldWidget.song.filePath != widget.song.filePath) {
      _loadArtwork();
    }
  }

  void _putCache(String path, Uint8List? bytes) {
    if (_artworkCache.containsKey(path)) {
      _artworkCache.remove(path);
    } else if (_artworkCache.length >= _maxCacheEntries) {
      _artworkCache.remove(_artworkCache.keys.first);
    }
    _artworkCache[path] = bytes;
  }

  Future<void> _loadArtwork() async {
    final path = widget.song.filePath;
    if (_artworkCache.containsKey(path)) {
      final cached = _artworkCache.remove(path);
      _artworkCache[path] = cached;
      if (mounted) {
        setState(() {
          _pixels = cached;
          _loading = false;
        });
      }
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      Uint8List? finalBytes;
      final ext = widget.song.format.toLowerCase();
      if (ext != 'dsf' && ext != 'dff') {
        final tag = await AudioTags.read(path);
        if (tag != null && tag.pictures.isNotEmpty) {
          finalBytes = tag.pictures.first.bytes;
        }
      }

      if (finalBytes == null) {
        final localPath = _resolveArtworkPath(path);
        if (localPath != null && File(localPath).existsSync()) {
          finalBytes = await File(localPath).readAsBytes();
        }
      }

      _putCache(path, finalBytes);

      if (mounted) {
        setState(() {
          _pixels = finalBytes;
          _loading = false;
        });
      }
    } catch (_) {
      _putCache(path, null);
      if (mounted) {
        setState(() {
          _pixels = null;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);
    final decodeDim = (widget.size * 3).round().clamp(64, 512);

    if (!_loading && _pixels != null) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.memory(
          _pixels!,
          width: widget.size,
          height: widget.size,
          cacheWidth: decodeDim,
          cacheHeight: decodeDim,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => _networkOrFallback(context, radius, decodeDim),
        ),
      );
    }

    if (widget.song.artworkUrl != null && widget.song.artworkUrl!.isNotEmpty) {
      return _networkOrFallback(context, radius, decodeDim);
    }

    return _fallback(context);
  }

  Widget _networkOrFallback(BuildContext context, BorderRadius radius, int decodeDim) {
    final url = widget.song.artworkUrl;
    if (url == null || url.isEmpty) return _fallback(context);
    return ClipRRect(
      borderRadius: radius,
      child: Image.network(
        url,
        width: widget.size,
        height: widget.size,
        cacheWidth: decodeDim,
        cacheHeight: decodeDim,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(context),
      ),
    );
  }

  Widget _fallback(BuildContext context) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.22),
            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.14),
            Theme.of(context).colorScheme.surface,
          ],
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Icon(
        Icons.album_rounded,
        color: Theme.of(context).colorScheme.primary,
        size: widget.size * 0.48,
      ),
    );
  }
}

class NetworkArtwork extends StatelessWidget {
  const NetworkArtwork({
    super.key,
    required this.url,
    this.size = 52,
    this.borderRadius = 12,
    this.icon = Icons.album_rounded,
    this.expand = false,
  });

  final String? url;
  final double size;
  final double borderRadius;
  final IconData icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final decodeDim = expand ? 480 : (size * 3).round().clamp(64, 600);
    if (url == null || url!.isEmpty) {
      return _fallback(context, radius);
    }
    return ClipRRect(
      borderRadius: radius,
      child: Image.network(
        url!,
        width: expand ? double.infinity : size,
        height: expand ? double.infinity : size,
        cacheWidth: decodeDim,
        cacheHeight: decodeDim,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(context, radius),
      ),
    );
  }

  Widget _fallback(BuildContext context, BorderRadius radius) {
    return Container(
      width: expand ? double.infinity : size,
      height: expand ? double.infinity : size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
            Theme.of(context).colorScheme.surface,
          ],
        ),
      ),
      child: Icon(
        icon,
        color: Theme.of(context).colorScheme.primary,
        size: expand ? 44 : size * 0.45,
      ),
    );
  }
}

String? resolveArtworkPathForSong(Song song) => _resolveArtworkPath(song.filePath);

/// Artwork widget for unimported local audio files (reads embedded tag art with
/// bounded LRU cache or sibling `cover.jpg` / `folder.jpg`).
class LocalFileArtwork extends StatefulWidget {
  const LocalFileArtwork({
    super.key,
    required this.filePath,
    this.format = '',
    this.size = 52,
    this.borderRadius = 12,
    this.icon = Icons.album_rounded,
    this.expand = false,
  });

  final String? filePath;
  final String format;
  final double size;
  final double borderRadius;
  final IconData icon;
  final bool expand;

  @override
  State<LocalFileArtwork> createState() => _LocalFileArtworkState();
}

class _LocalFileArtworkState extends State<LocalFileArtwork> {
  static const int _maxCacheEntries = 60;
  static final LinkedHashMap<String, Uint8List?> _localArtCache =
      LinkedHashMap<String, Uint8List?>();

  Uint8List? _pixels;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadArtwork();
  }

  @override
  void didUpdateWidget(covariant LocalFileArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath) {
      _loadArtwork();
    }
  }

  void _putCache(String path, Uint8List? bytes) {
    if (_localArtCache.containsKey(path)) {
      _localArtCache.remove(path);
    } else if (_localArtCache.length >= _maxCacheEntries) {
      _localArtCache.remove(_localArtCache.keys.first);
    }
    _localArtCache[path] = bytes;
  }

  Future<void> _loadArtwork() async {
    final path = widget.filePath;
    if (path == null || path.isEmpty) {
      if (mounted) {
        setState(() {
          _pixels = null;
          _loading = false;
        });
      }
      return;
    }

    if (_localArtCache.containsKey(path)) {
      final cached = _localArtCache.remove(path);
      _localArtCache[path] = cached;
      if (mounted) {
        setState(() {
          _pixels = cached;
          _loading = false;
        });
      }
      return;
    }

    if (mounted) setState(() => _loading = true);
    try {
      Uint8List? bytes;
      final ext = widget.format.isNotEmpty
          ? widget.format.toLowerCase()
          : path.split('.').last.toLowerCase();
      if (ext != 'dsf' && ext != 'dff') {
        final tag = await AudioTags.read(path);
        if (tag != null && tag.pictures.isNotEmpty) {
          bytes = tag.pictures.first.bytes;
        }
      }
      if (bytes == null) {
        final sibling = _resolveArtworkPath(path);
        if (sibling != null && File(sibling).existsSync()) {
          bytes = await File(sibling).readAsBytes();
        }
      }
      _putCache(path, bytes);
      if (mounted) {
        setState(() {
          _pixels = bytes;
          _loading = false;
        });
      }
    } catch (_) {
      _putCache(path, null);
      if (mounted) {
        setState(() {
          _pixels = null;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);
    final decodeDim = widget.expand ? 480 : (widget.size * 3).round().clamp(64, 512);
    if (!_loading && _pixels != null) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.memory(
          _pixels!,
          width: widget.expand ? double.infinity : widget.size,
          height: widget.expand ? double.infinity : widget.size,
          cacheWidth: decodeDim,
          cacheHeight: decodeDim,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => _fallback(context, radius),
        ),
      );
    }
    return _fallback(context, radius);
  }

  Widget _fallback(BuildContext context, BorderRadius radius) {
    return Container(
      width: widget.expand ? double.infinity : widget.size,
      height: widget.expand ? double.infinity : widget.size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.22),
            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.14),
            Theme.of(context).colorScheme.surface,
          ],
        ),
        border: widget.expand
            ? null
            : Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)),
      ),
      child: Icon(
        widget.icon,
        color: Theme.of(context).colorScheme.primary,
        size: widget.expand ? 44 : widget.size * 0.45,
      ),
    );
  }
}

String? _resolveArtworkPath(String audioPath) {
  final audioFile = File(audioPath);
  final parent = audioFile.parent.path;
  final baseName = audioFile.uri.pathSegments.last.split('.').first;

  final candidates = <String>[
    '$parent${Platform.pathSeparator}$baseName.jpg',
    '$parent${Platform.pathSeparator}$baseName.jpeg',
    '$parent${Platform.pathSeparator}$baseName.png',
    '$parent${Platform.pathSeparator}cover.jpg',
    '$parent${Platform.pathSeparator}cover.png',
    '$parent${Platform.pathSeparator}folder.jpg',
    '$parent${Platform.pathSeparator}folder.png',
  ];

  for (final path in candidates) {
    if (File(path).existsSync()) {
      return path;
    }
  }

  return null;
}
