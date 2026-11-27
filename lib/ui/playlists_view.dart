import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:crate/core/theme.dart';
import 'package:crate/state/crate_controller.dart';
import 'package:crate/ui/album_art.dart';

class PlaylistsView extends StatelessWidget {
  const PlaylistsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CrateController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 160),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Playlists',
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(fontSize: 34),
            ),
            const SizedBox(height: 6),
            const Text(
              'Crates saved from Browse, ready for playback anytime.',
              style: TextStyle(color: CrateColors.textMuted, fontSize: 14),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => controller.setTab(AppTab.browse),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Browse More'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (controller.savedPlaylists.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: CrateColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: CrateColors.divider),
            ),
            child: const Column(
              children: [
                Icon(Icons.library_music_outlined,
                    size: 40, color: CrateColors.textMuted),
                SizedBox(height: 16),
                Text(
                  'No saved crates yet',
                  style: TextStyle(
                      color: CrateColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text(
                  'Browse a playlist and save it to see it here.',
                  style: TextStyle(color: CrateColors.textMuted, fontSize: 13),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 420,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              mainAxisExtent: 92,
            ),
            itemCount: controller.savedPlaylists.length,
            itemBuilder: (context, index) {
              final playlist = controller.savedPlaylists[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: CrateColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: CrateColors.divider),
                ),
                child: Row(
                  children: [
                    AlbumArt(url: playlist.artworkUrl, size: 56, radius: 12),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            playlist.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: CrateColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${playlist.tracks.length} songs · ${playlist.durationLabel}',
                            style: const TextStyle(
                                color: CrateColors.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => controller.openPlaylist(playlist),
                      child: const Text('Open'),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
