import 'package:flutter/material.dart';
import '../data/deck_cover.dart';

class DeckCoverTile extends StatelessWidget {
  /// true: показувати фото з assets/images (якщо вони є),
  /// false: лише кольорові плитки з емодзі.
  static const bool usePhotos = false;

  final String name;
  final String emoji;
  final double size;

  const DeckCoverTile({
    super.key,
    required this.name,
    required this.emoji,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    final cover = CoverResolver.forName(name);
    final radius = size * 0.28;

    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: cover.colors,
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.48)),
    );

    if (!usePhotos) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        cover.photoPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}