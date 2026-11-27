import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:crate/core/theme.dart';
import 'package:crate/state/crate_controller.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CrateController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 160),
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: CrateColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: CrateColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CRATE MUSIC DECK',
                style: TextStyle(
                    color: CrateColors.accent,
                    fontSize: 11,
                    letterSpacing: 1.4),
              ),
              const SizedBox(height: 12),
              Text(
                'Every playlist,\nready to play and save',
                style: Theme.of(context)
                    .textTheme
                    .displayMedium
                    ?.copyWith(fontSize: 40),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: const SizedBox(
                  width: double.infinity,
                  child: Text(
                    'Open Browse, paste any public Spotify playlist link, inspect every track, and save a crate.',
                    style: TextStyle(
                        color: CrateColors.textMuted,
                        fontSize: 15,
                        height: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: () => controller.setTab(AppTab.browse),
                    icon: const Icon(Icons.explore, size: 18),
                    label: const Text('Browse by Link'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => controller.setTab(AppTab.playlists),
                    icon: const Icon(Icons.library_music_outlined, size: 18),
                    label: const Text('My Playlists'),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Wrap(
                spacing: 48,
                runSpacing: 20,
                children: [
                  _Stat(
                      value: '${controller.savedPlaylists.length}',
                      label: 'Saved crates'),
                  _Stat(
                      value: '${controller.queue.length}',
                      label: 'Loaded tracks'),
                  _Stat(
                    value: '${controller.activePlaylist?.tracks.length ?? 0}',
                    label: 'In current crate',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: CrateColors.textPrimary,
                fontSize: 28,
              ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: CrateColors.textMuted, fontSize: 12)),
      ],
    );
  }
}
