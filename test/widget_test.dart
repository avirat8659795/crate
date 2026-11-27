import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crate/app.dart';
import 'package:crate/data/demo_audio_source.dart';
import 'package:crate/data/demo_metadata_source.dart';
import 'package:crate/data/scored_track_matcher.dart';
import 'package:crate/state/audio_player_port.dart';
import 'package:crate/state/crate_controller.dart';

class _FakePlayer implements AudioPlayerPort {
  final StreamController<void> _complete = StreamController<void>.broadcast();
  final StreamController<String> _errors = StreamController<String>.broadcast();
  final StreamController<Duration> _positions =
      StreamController<Duration>.broadcast();
  final StreamController<Duration> _durations =
      StreamController<Duration>.broadcast();
  final played = <String>[];

  @override
  Future<void> play(String url) async => played.add(url);

  @override
  Future<void> resume() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Stream<void> get onComplete => _complete.stream;

  @override
  Stream<String> get onError => _errors.stream;

  @override
  Stream<Duration> get onPositionChanged => _positions.stream;

  @override
  Stream<Duration> get onDurationChanged => _durations.stream;

  @override
  Future<void> dispose() async {
    await _complete.close();
    await _errors.close();
    await _positions.close();
    await _durations.close();
  }
}

void main() {
  late CrateController controller;

  setUp(() {
    controller = CrateController(
      metadataSource: DemoMetadataSource(),
      audioSource: DemoAudioSource(),
      matcher: const ScoredTrackMatcher(),
    );
  });

  testWidgets('renders the browse view with an empty player', (tester) async {
    await tester
        .pumpWidget(CrateApp(controller: controller, player: _FakePlayer()));

    expect(find.text('Browse Playlists'), findsOneWidget);
    expect(find.text('Nothing playing'), findsOneWidget);
    expect(
        find.text(
            'No playlist loaded yet. Paste a link above and press Browse.'),
        findsOneWidget);
  });

  testWidgets('browse loads a crate and save feedback is accurate',
      (tester) async {
    final player = _FakePlayer();
    await tester.pumpWidget(CrateApp(controller: controller, player: player));

    await tester.tap(find.widgetWithText(FilledButton, 'Browse'));
    await tester.pumpAndSettle();

    expect(find.text('Today’s Top Hits'), findsOneWidget);
    expect(find.text('Blinding Lights'), findsWidgets);
    expect(player.played, isEmpty);

    await tester.tap(find.byTooltip('Play'));
    await tester.pumpAndSettle();
    expect(player.played, hasLength(1));

    await tester.drag(
        find.byKey(const Key('browse-list')), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('Save Crate'), findsOneWidget);

    await tester.tap(find.text('Save Crate'));
    await tester.pump();

    expect(find.text('Crate saved to My Playlists.'), findsOneWidget);
    expect(controller.savedPlaylists, hasLength(1));
  });

  testWidgets('search filters the loaded crate and plays the matching track',
      (tester) async {
    await tester
        .pumpWidget(CrateApp(controller: controller, player: _FakePlayer()));

    await tester.tap(find.widgetWithText(FilledButton, 'Browse'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('track-search')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('track-search')), 'starboy');
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('browse-list')),
        matching: find.text('Blinding Lights'),
      ),
      findsNothing,
    );
    await tester.drag(
        find.byKey(const Key('browse-list')), const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(find.text('Starboy'), findsOneWidget);

    await tester.tap(find.text('Starboy'));
    await tester.pumpAndSettle();

    expect(controller.currentTrack?.title, 'Starboy');
  });

  testWidgets('offers an explicit demo crate button', (tester) async {
    await tester
        .pumpWidget(CrateApp(controller: controller, player: _FakePlayer()));

    expect(find.text('Load demo crate'), findsOneWidget);
  });

  testWidgets('loads a playable crate when the demo button is tapped',
      (tester) async {
    final player = _FakePlayer();
    await tester.pumpWidget(CrateApp(controller: controller, player: player));

    await tester.tap(find.text('Load demo crate'));
    await tester.pumpAndSettle();

    expect(find.text('Today’s Top Hits'), findsOneWidget);
    expect(controller.queue, hasLength(4));

    expect(controller.queue.first.audioUrl, isNotNull);
  });

  testWidgets('mobile bottom navigation switches to the playlists tab',
      (tester) async {
    await tester
        .pumpWidget(CrateApp(controller: controller, player: _FakePlayer()));
    await tester.tap(find.widgetWithText(FilledButton, 'Browse'));
    await tester.pumpAndSettle();
    await tester.drag(
        find.byKey(const Key('browse-list')), const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Crate'));
    await tester.pump();

    await tester.tap(find.text('Playlists'));
    await tester.pumpAndSettle();

    expect(find.text('Crates saved from Browse, ready for playback anytime.'),
        findsOneWidget);
    expect(find.text('Today’s Top Hits'), findsOneWidget);
  });

  testWidgets('shows playback errors in the player bar outside Browse',
      (tester) async {
    const message = 'Playable audio is not configured for Spotify tracks.';

    await tester
        .pumpWidget(CrateApp(controller: controller, player: _FakePlayer()));
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    controller.reportPlaybackError(message);
    await tester.pump();

    expect(find.text(message), findsOneWidget);
  });

  testWidgets('desktop shell renders sidebar navigation', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester
        .pumpWidget(CrateApp(controller: controller, player: _FakePlayer()));

    expect(find.text('SAVED CRATES'), findsOneWidget);
    expect(find.text('Paste Link'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('CRATE MUSIC DECK'), findsOneWidget);
  });
}
