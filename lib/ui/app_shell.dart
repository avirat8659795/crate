import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:crate/core/theme.dart';
import 'package:crate/state/audio_player_port.dart';
import 'package:crate/state/crate_controller.dart';
import 'package:crate/state/playback_service.dart';
import 'package:crate/ui/browse_view.dart';
import 'package:crate/ui/home_view.dart';
import 'package:crate/ui/player_bar.dart';
import 'package:crate/ui/playlists_view.dart';
import 'package:crate/ui/sidebar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.player});

  final AudioPlayerPort? player;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final PlaybackService _playbackService;

  @override
  void initState() {
    super.initState();
    _playbackService = PlaybackService(
      context.read<CrateController>(),
      player: widget.player,
    );
  }

  @override
  void dispose() {
    unawaited(_playbackService.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  const Sidebar(),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                            child: _Content(
                                controller: context.watch<CrateController>())),
                        const PlayerBar(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            backgroundColor: CrateColors.background,
            elevation: 0,
            title: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: CrateColors.accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.album, color: Colors.white, size: 15),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Crate',
                  style: TextStyle(
                      color: CrateColors.textPrimary,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.link, color: CrateColors.accent),
                tooltip: 'Paste link',
                onPressed: () =>
                    context.read<CrateController>().setTab(AppTab.browse),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                  child:
                      _Content(controller: context.watch<CrateController>())),
              const SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [PlayerBar(), _BottomNav()],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.controller});

  final CrateController controller;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: AppTab.values.indexOf(controller.tab),
      children: const [
        HomeView(),
        PlaylistsView(),
        BrowseView(),
      ],
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CrateController>();

    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: Color(0xFF0F1014),
        border: Border(top: BorderSide(color: CrateColors.divider)),
      ),
      child: Row(
        children: [
          _NavButton(
            icon: Icons.home_outlined,
            label: 'Home',
            selected: controller.tab == AppTab.home,
            onTap: () => controller.setTab(AppTab.home),
          ),
          _NavButton(
            icon: Icons.library_music_outlined,
            label: 'Playlists',
            selected: controller.tab == AppTab.playlists,
            onTap: () => controller.setTab(AppTab.playlists),
          ),
          _NavButton(
            icon: Icons.explore_outlined,
            label: 'Browse',
            selected: controller.tab == AppTab.browse,
            onTap: () => controller.setTab(AppTab.browse),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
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
    final color = selected ? CrateColors.accent : CrateColors.textMuted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
