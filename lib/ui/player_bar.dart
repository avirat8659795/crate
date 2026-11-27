import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:crate/core/theme.dart';
import 'package:crate/state/crate_controller.dart';
import 'package:crate/ui/album_art.dart';

class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CrateController>();
    final track = controller.currentTrack;

    return Container(
      decoration: BoxDecoration(
        color: CrateColors.surface.withOpacity(0.96),
        border: const Border(top: BorderSide(color: CrateColors.divider)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (controller.errorMessage != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                controller.errorMessage!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: CrateColors.accent, fontSize: 11),
              ),
            ),
          ValueListenableBuilder<double>(
            valueListenable: controller.progress,
            builder: (context, progress, _) =>
                _ProgressLine(progress: track == null ? 0 : progress),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                if (track != null)
                  AlbumArt(url: track.artworkUrl, size: 44, radius: 10),
                if (track != null) const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        track?.title ?? 'Nothing playing',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: CrateColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        track?.artist ?? 'Browse a playlist to start',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: CrateColors.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const _PlayerControls(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      color: Colors.white.withOpacity(0.08),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: progress.clamp(0.0, 1.0),
          heightFactor: 1,
          child: Container(color: CrateColors.accent),
        ),
      ),
    );
  }
}

class _PlayerControls extends StatelessWidget {
  const _PlayerControls();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CrateController>();
    final hasQueue = controller.queue.isNotEmpty;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: hasQueue ? controller.previous : null,
          icon: const Icon(Icons.skip_previous, size: 20),
          tooltip: 'Previous',
        ),
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
              color: CrateColors.accent, shape: BoxShape.circle),
          child: IconButton(
            onPressed: hasQueue ? controller.togglePlay : null,
            icon: Icon(
              controller.isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: 20,
            ),
            tooltip: controller.isPlaying ? 'Pause' : 'Play',
          ),
        ),
        IconButton(
          onPressed: hasQueue ? controller.next : null,
          icon: const Icon(Icons.skip_next, size: 20),
          tooltip: 'Next',
        ),
      ],
    );
  }
}
