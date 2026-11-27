import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:crate/core/theme.dart';
import 'package:crate/state/crate_controller.dart';
import 'package:crate/ui/album_art.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CrateController>();

    return Container(
      width: 248,
      color: CrateColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: CrateColors.accent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.album, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Crate',
                  style: TextStyle(
                    color: CrateColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          _NavItem(
            icon: Icons.home_outlined,
            label: 'Home',
            selected: controller.tab == AppTab.home,
            onTap: () => controller.setTab(AppTab.home),
          ),
          _NavItem(
            icon: Icons.library_music_outlined,
            label: 'My Playlists',
            selected: controller.tab == AppTab.playlists,
            onTap: () => controller.setTab(AppTab.playlists),
          ),
          _NavItem(
            icon: Icons.explore_outlined,
            label: 'Browse',
            selected: controller.tab == AppTab.browse,
            onTap: () => controller.setTab(AppTab.browse),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(
              'SAVED CRATES',
              style: TextStyle(
                color: CrateColors.textMuted,
                fontSize: 10,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Expanded(
            child: controller.savedPlaylists.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'No saved crates yet. Browse a playlist and save it.',
                      style: TextStyle(
                          color: CrateColors.textMuted,
                          fontSize: 12,
                          height: 1.4),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: controller.savedPlaylists.length,
                    itemBuilder: (context, index) {
                      final playlist = controller.savedPlaylists[index];
                      return ListTile(
                        dense: true,
                        leading: AlbumArt(
                            url: playlist.artworkUrl, size: 36, radius: 8),
                        title: Text(
                          playlist.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: CrateColors.textPrimary, fontSize: 12),
                        ),
                        subtitle: Text(
                          '${playlist.tracks.length} songs',
                          style: const TextStyle(
                              color: CrateColors.textMuted, fontSize: 10),
                        ),
                        onTap: () => controller.openPlaylist(playlist),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: () => controller.setTab(AppTab.browse),
              icon: const Icon(Icons.link, size: 16),
              label: const Text('Paste Link'),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        selected: selected,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        selectedTileColor: CrateColors.accent.withOpacity(0.14),
        leading: Icon(
          icon,
          color: selected ? CrateColors.accent : CrateColors.textMuted,
          size: 20,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: selected ? CrateColors.textPrimary : CrateColors.textMuted,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
