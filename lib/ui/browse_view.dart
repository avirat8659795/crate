import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:crate/core/theme.dart';
import 'package:crate/domain/playlist.dart';
import 'package:crate/state/crate_controller.dart';
import 'package:crate/ui/album_art.dart';
import 'package:crate/ui/track_row.dart';

class BrowseView extends StatefulWidget {
  const BrowseView({super.key});

  @override
  State<BrowseView> createState() => _BrowseViewState();
}

class _BrowseViewState extends State<BrowseView> {
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: 'https://open.spotify.com/playlist/37i9dQZF1DXcBWIGoYBM5M',
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CrateController>();
    final playlist = controller.activePlaylist;
    final errorMessage = controller.errorMessage;
    final trackCount = playlist?.tracks.length ?? 0;

    var index = 0;
    final titleIndex = index++;
    final subtitleIndex = index++;
    final topGapIndex = index++;
    final inputIndex = index++;
    final errorIndex = errorMessage != null ? index++ : null;
    final playlistGapIndex = index++;
    final noticeIndex = playlist == null ? index++ : null;
    int? headerIndex;
    int? headerGapIndex;
    int? tableHeaderIndex;
    int? trackStart;
    int? tracksGapIndex;
    int? saveIndex;
    if (playlist != null) {
      headerIndex = index++;
      headerGapIndex = index++;
      tableHeaderIndex = index++;
      trackStart = index;
      index += trackCount;
      tracksGapIndex = index++;
      saveIndex = index++;
    }

    return CustomScrollView(
      key: const Key('browse-list'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 160),
          sliver: SliverList.builder(
            itemCount: index,
            itemBuilder: (context, itemIndex) {
              if (itemIndex == titleIndex) {
                return Text(
                  'Browse Playlists',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 34),
                );
              }
              if (itemIndex == subtitleIndex) {
                return const Text(
                  'Paste a public Spotify playlist link, load a demo crate, then save it.',
                  style: TextStyle(color: CrateColors.textMuted, fontSize: 14),
                );
              }
              if (itemIndex == topGapIndex) {
                return const SizedBox(height: 22);
              }
              if (itemIndex == inputIndex) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _urlController,
                        textInputAction: TextInputAction.go,
                        onSubmitted: (_) => controller.browse(_urlController.text),
                        decoration: const InputDecoration(
                          hintText: 'https://open.spotify.com/playlist/...',
                          prefixIcon: Icon(Icons.link, size: 18, color: CrateColors.textMuted),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: controller.isLoading
                          ? null
                          : () => controller.browse(_urlController.text),
                      style: FilledButton.styleFrom(minimumSize: const Size(110, 52)),
                      child: controller.isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Browse'),
                    ),
                  ],
                );
              }
              if (errorIndex != null && itemIndex == errorIndex) {
                return Column(
                  children: [
                    const SizedBox(height: 14),
                    _Notice(message: errorMessage!, isError: true),
                  ],
                );
              }
              if (itemIndex == playlistGapIndex) {
                return const SizedBox(height: 22);
              }
              if (noticeIndex != null && itemIndex == noticeIndex) {
                return const _Notice(
                  message: 'No playlist loaded yet. Paste a link above and press Browse.',
                  isError: false,
                );
              }
              if (headerIndex != null && itemIndex == headerIndex) {
                return _PlaylistHeader(playlist: playlist!, controller: controller);
              }
              if (headerGapIndex != null && itemIndex == headerGapIndex) {
                return const SizedBox(height: 16);
              }
              if (tableHeaderIndex != null && itemIndex == tableHeaderIndex) {
                return const _TrackTableHeader();
              }
              if (trackStart != null &&
                  itemIndex >= trackStart &&
                  itemIndex < trackStart + trackCount) {
                final trackIndex = itemIndex - trackStart;
                return TrackRow(
                  track: playlist!.tracks[trackIndex],
                  index: trackIndex,
                  isActive: trackIndex == controller.currentIndex,
                  isPlaying: controller.isPlaying,
                  onTap: () => controller.playTrack(trackIndex),
                );
              }
              if (tracksGapIndex != null && itemIndex == tracksGapIndex) {
                return const SizedBox(height: 18);
              }
              if (saveIndex != null && itemIndex == saveIndex) {
                return _SaveCard(playlist: playlist!, controller: controller);
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }
}

class _PlaylistHeader extends StatelessWidget {
  const _PlaylistHeader({required this.playlist, required this.controller});

  final Playlist playlist;
  final CrateController controller;

  @override
  Widget build(BuildContext context) {
    final tracks = playlist.tracks;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: CrateColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: CrateColors.divider),
      ),
      child: Row(
        children: [
          AlbumArt(url: playlist.artworkUrl, size: 120, radius: 18),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SPOTIFY PLAYLIST',
                  style: TextStyle(color: CrateColors.accent, fontSize: 10, letterSpacing: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  playlist.title,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 6),
                Text(
                  '${tracks.length} songs · ${playlist.durationLabel}',
                  style: const TextStyle(color: CrateColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: () => controller.playTrack(0),
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: const Text('Play'),
                    ),
                    OutlinedButton.icon(
                      onPressed: controller.shuffle,
                      icon: const Icon(Icons.shuffle, size: 16),
                      label: const Text('Shuffle'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackTableHeader extends StatelessWidget {
  const _TrackTableHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CrateColors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        border: Border.all(color: CrateColors.divider),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: const Row(
        children: [
          SizedBox(width: 32, child: Text('#', style: TextStyle(color: CrateColors.textMuted, fontSize: 11))),
          SizedBox(width: 10),
          Expanded(child: Text('TITLE', style: TextStyle(color: CrateColors.textMuted, fontSize: 11))),
          Text('TIME', style: TextStyle(color: CrateColors.textMuted, fontSize: 11)),
        ],
      ),
    );
  }
}

class _SaveCard extends StatelessWidget {
  const _SaveCard({required this.playlist, required this.controller});

  final Playlist playlist;
  final CrateController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CrateColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CrateColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keep ${playlist.tracks.length} Songs',
                  style: const TextStyle(
                    color: CrateColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Save this crate to My Playlists for quick access later.',
                  style: TextStyle(color: CrateColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: () {
              final saved = controller.saveActivePlaylist();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    saved
                        ? 'Crate saved to My Playlists.'
                        : 'This crate is already in My Playlists.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.bookmark_add_outlined, size: 17),
            label: const Text('Save Crate'),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isError ? CrateColors.accent.withOpacity(0.12) : CrateColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isError ? CrateColors.accent : CrateColors.divider),
      ),
      child: Text(
        message,
        style: TextStyle(color: isError ? CrateColors.accent : CrateColors.textMuted, fontSize: 13),
      ),
    );
  }
}
