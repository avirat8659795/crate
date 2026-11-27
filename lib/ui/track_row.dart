import 'package:flutter/material.dart';

import 'package:crate/core/theme.dart';
import 'package:crate/domain/track.dart';

class TrackRow extends StatelessWidget {
  const TrackRow({
    super.key,
    required this.track,
    required this.index,
    required this.isActive,
    required this.isPlaying,
    required this.onTap,
  });

  final Track track;
  final int index;
  final bool isActive;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isActive ? CrateColors.accent : CrateColors.textPrimary;

    return Tooltip(
      message: isActive && isPlaying
          ? 'Pause ${track.title}'
          : 'Play ${track.title} by ${track.artist}',
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: SizedBox(
          width: 32,
          child: isActive && isPlaying
              ? const _PlayingIndicator()
              : Text(
                  '${index + 1}'.padLeft(2, '0'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: CrateColors.textMuted,
                  ),
                ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                    fontSize: 14),
              ),
            ),
            if (track.explicit)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: const Text(
                  'E',
                  style: TextStyle(
                      fontSize: 9,
                      fontFamily: 'monospace',
                      color: CrateColors.textMuted),
                ),
              ),
          ],
        ),
        subtitle: Text(
          track.artist,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: CrateColors.textMuted, fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              track.durationLabel,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: CrateColors.textMuted,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isActive && isPlaying
                  ? Icons.pause_circle_outline
                  : Icons.play_circle_outline,
              size: 16,
              color: foreground,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayingIndicator extends StatelessWidget {
  const _PlayingIndicator();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 18,
      height: 16,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Bar(height: 10),
          SizedBox(width: 2),
          _Bar(height: 16),
          SizedBox(width: 2),
          _Bar(height: 12),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: height,
      decoration: BoxDecoration(
        color: CrateColors.accent,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
