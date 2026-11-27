import 'package:flutter/material.dart';

import 'package:crate/core/theme.dart';

class AlbumArt extends StatelessWidget {
  const AlbumArt({super.key, this.url, this.size = 56, this.radius = 12});

  final Uri? url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final canLoad =
        url != null && (url!.scheme == 'https' || url!.scheme == 'http');
    final cacheSize = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final child = canLoad
        ? Image.network(
            url.toString(),
            fit: BoxFit.cover,
            cacheWidth: cacheSize,
            cacheHeight: cacheSize,
            semanticLabel: 'Album art',
            loadingBuilder: (context, child, progress) {
              if (progress == null) {
                return child;
              }
              return const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
            errorBuilder: (_, __, ___) => const _FallbackArt(),
          )
        : const _FallbackArt();

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: CrateColors.surfaceHigh,
        child: child,
      ),
    );
  }
}

class _FallbackArt extends StatelessWidget {
  const _FallbackArt();

  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.album, color: CrateColors.textMuted, size: 28);
  }
}
