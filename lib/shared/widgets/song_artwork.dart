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
  static final Map<String, Uint8List?> _artworkCache = {};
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
    if (oldWidget.song.id != widget.song.id) {
      _loadArtwork();
    }
  }

  Future<void> _loadArtwork() async {
    final path = widget.song.filePath;
    if (_artworkCache.containsKey(path)) {
      if (mounted) {
        setState(() {
          _pixels = _artworkCache[path];
          _loading = false;
        });
      }
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final tag = await AudioTags.read(path);
      Uint8List? finalBytes;

      if (tag != null && tag.pictures.isNotEmpty) {
        finalBytes = tag.pictures.first.bytes;
      } else {
        // Fallback backward compat check
        final localPath = _resolveArtworkPath(path);
        if (localPath != null && File(localPath).existsSync()) {
          finalBytes = await File(localPath).readAsBytes();
        }
      }

      _artworkCache[path] = finalBytes;

      if (mounted) {
        setState(() {
          _pixels = finalBytes;
          _loading = false;
        });
      }
    } catch (e) {
      _artworkCache[path] = null;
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
    if (_loading) {
      // Return a skeleton fallback while loading to avoid layout shifts jumping
      return _fallback(context);
    }

    final radius = BorderRadius.circular(widget.borderRadius);

    if (_pixels != null) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.memory(
          _pixels!,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => _fallback(context),
        ),
      );
    }

    return _fallback(context);
  }

  Widget _fallback(BuildContext context) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F1A2B), Color(0xFF13283F), Color(0xFF0A1020)],
        ),
      ),
      child: Icon(
        Icons.album,
        color: Theme.of(context).colorScheme.primary,
        size: widget.size * 0.45,
      ),
    );
  }
}

String? resolveArtworkPathForSong(Song song) => _resolveArtworkPath(song.filePath);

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
