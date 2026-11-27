# Crate

A Flutter music deck inspired by Spotube and InnerTune. The same codebase targets Linux desktop and the web; Android can be added later.

## Current behavior

- Paste a public Spotify playlist URL in Browse to load real playlist metadata when Vercel credentials are configured.
- Use "Load demo crate" to load a working sample crate with streamable SoundHelix audio.
- Browse tracks, search the loaded crate, play/pause/skip, shuffle, and save a crate to My Playlists.
- Real Spotify tracks include metadata only; playable audio needs a YouTube/SpotiSaver-style adapter.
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

For Linux desktop real playlist metadata, pass the deployed API base at build time:

```bash
flutter run -d linux --dart-define=CRATE_API_BASE=https://your-domain.vercel.app
```

Linux builds need CMake, Ninja, GTK 3 development headers, and pkg-config:

```bash
sudo apt-get update
sudo apt-get install -y cmake ninja-build libgtk-3-dev pkg-config
```

## Web build

```bash
flutter build web --release --csp
```

The release output is `build/web`. `vercel.json` installs Flutter 3.24.5 during the Vercel build, builds the web release, rewrites SPA routes to `index.html`, and serves `/api/spotify-playlist` as a Vercel function.

## Vercel credentials

Set these project environment variables to enable real Spotify playlist metadata:

- `SPOTIFY_CLIENT_ID`
- `SPOTIFY_CLIENT_SECRET`

Create them in the Spotify Developer Dashboard and add `https://your-domain.vercel.app/api/spotify-playlist` only if your Spotify app configuration requires a redirect URI. Without these variables, Browse returns a clear setup message and the demo crate still works.

## Architecture

- `lib/domain`: `Track`, `Playlist`, `MetadataSource`, `AudioSource`, `TrackMatcher`.
- `lib/data`: URL parsing, scoring matcher, demo metadata/audio implementations.
- `lib/state`: `CrateController` for UI state and `PlaybackService` for audio playback.
- `lib/ui`: responsive shell, sidebar, bottom navigation, views, and player bar.
