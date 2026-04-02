import 'dart:io';

import 'package:flutter/material.dart';

import '../../features/library/domain/entities/song.dart';

class SongArtwork extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final artworkPath = _resolveArtworkPath(song.filePath);
    final radius = BorderRadius.circular(borderRadius);

    if (artworkPath != null) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.file(
          File(artworkPath),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(context),
        ),
      );
    }

    return _fallback(context);
  }

  Widget _fallback(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F1A2B), Color(0xFF13283F), Color(0xFF0A1020)],
        ),
      ),
      child: Icon(
        Icons.album,
        color: Theme.of(context).colorScheme.primary,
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
