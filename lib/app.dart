import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:crate/core/theme.dart';
import 'package:crate/data/demo_audio_source.dart';
import 'package:crate/data/scored_track_matcher.dart';
import 'package:crate/data/vercel_spotify_metadata_source.dart';
import 'package:crate/state/audio_player_port.dart';
import 'package:crate/state/crate_controller.dart';
import 'package:crate/ui/app_shell.dart';

class CrateApp extends StatefulWidget {
  const CrateApp({super.key, this.controller, this.player});

  final CrateController? controller;
  final AudioPlayerPort? player;

  @override
  State<CrateApp> createState() => _CrateAppState();
}

class _CrateAppState extends State<CrateApp> {
  late final CrateController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        CrateController(
          metadataSource: VercelSpotifyMetadataSource(),
          audioSource: DemoAudioSource(),
          matcher: const ScoredTrackMatcher(),
        );
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CrateController>.value(
      value: _controller,
      child: MaterialApp(
        title: 'Crate',
        debugShowCheckedModeBanner: false,
        theme: CrateTheme.dark,
        home: AppShell(player: widget.player),
      ),
    );
  }
}
