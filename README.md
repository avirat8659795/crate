# Crate

A Flutter music deck inspired by Spotube and InnerTune. The same codebase targets Linux desktop and the web; Android can be added later.

## Current behavior

- Paste a public Spotify playlist URL in Browse to load a demo crate.
- Browse tracks, play/pause/skip, shuffle, and save a crate to My Playlists.
- Metadata and audio are demo fixtures (SoundHelix sample MP3s and picsum artwork), not real Spotify/YouTube data.
- Saving a crate only stores it in memory for the current session. Audio downloads and export are not implemented.

## Development

Requires Flutter 3.24.5 / Dart 3.5.4.

```bash
flutter pub get
flutter test
flutter analyze
flutter run -d linux
flutter run -d chrome
```

Linux builds need CMake, Ninja, GTK 3 development headers, and pkg-config:

```bash
sudo apt-get update
sudo apt-get install -y cmake ninja-build libgtk-3-dev pkg-config
```

## Web build

```bash
flutter build web --release
```

The release output is `build/web`. `vercel.json` installs Flutter 3.24.5 during the Vercel build, builds the web release, and rewrites SPA routes to `index.html`.

## Architecture

- `lib/domain`: `Track`, `Playlist`, `MetadataSource`, `AudioSource`, `TrackMatcher`.
- `lib/data`: URL parsing, scoring matcher, demo metadata/audio implementations.
- `lib/state`: `CrateController` for UI state and `PlaybackService` for audio playback.
- `lib/ui`: responsive shell, sidebar, bottom navigation, views, and player bar.
