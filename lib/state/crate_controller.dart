import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:crate/domain/matcher.dart';
import 'package:crate/domain/playlist.dart';
import 'package:crate/domain/source.dart';
import 'package:crate/domain/track.dart';

enum AppTab { home, playlists, browse }

class CrateController extends ChangeNotifier {
  CrateController({
    required this.metadataSource,
    required this.audioSource,
    required this.matcher,
  });

  static const _fetchTimeout = Duration(seconds: 15);

  final MetadataSource metadataSource;
  final AudioSource audioSource;
  final TrackMatcher matcher;
  final Random _random = Random();
  final ValueNotifier<double> progress = ValueNotifier<double>(0);

  AppTab _tab = AppTab.browse;
  Playlist? _activePlaylist;
  List<Track> _queue = <Track>[];
  int _currentIndex = 0;
  bool _isPlaying = false;
  bool _isLoading = false;
  String? _errorMessage;
  List<Playlist> _savedPlaylists = <Playlist>[];
  int _browseGeneration = 0;

  AppTab get tab => _tab;
  Playlist? get activePlaylist => _activePlaylist;
  List<Track> get queue => List<Track>.unmodifiable(_queue);
  Track? get currentTrack => _queue.isEmpty ? null : _queue[_currentIndex];
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  String get sourceName => metadataSource.name;
  String? get errorMessage => _errorMessage;
  List<Playlist> get savedPlaylists =>
      List<Playlist>.unmodifiable(_savedPlaylists);

  void setTab(AppTab tab) {
    if (_tab == tab) {
      return;
    }
    _tab = tab;
    notifyListeners();
  }

  void _invalidatePendingBrowse() {
    _browseGeneration++;
    _isLoading = false;
  }

  Future<void> browse(String input) async {
    final generation = ++_browseGeneration;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final playlist =
          await metadataSource.fetchPlaylist(input).timeout(_fetchTimeout);
      if (generation != _browseGeneration) {
        return;
      }
      _activePlaylist = playlist;
      _queue = List<Track>.unmodifiable(playlist.tracks);
      _currentIndex = 0;
      _isPlaying = false;
      resetProgress();
    } on SourceException catch (error) {
      if (generation == _browseGeneration) {
        _errorMessage = error.message;
      }
    } on TimeoutException {
      if (generation == _browseGeneration) {
        _errorMessage = 'That playlist took too long to load. Try again.';
      }
    } catch (_) {
      if (generation == _browseGeneration) {
        _errorMessage = 'Unable to load this playlist. Try again.';
      }
    } finally {
      if (generation == _browseGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void openPlaylist(Playlist playlist) {
    _invalidatePendingBrowse();
    _activePlaylist = playlist;
    _queue = List<Track>.unmodifiable(playlist.tracks);
    _currentIndex = 0;
    _isPlaying = false;
    _errorMessage = null;
    _tab = AppTab.browse;
    resetProgress();
    notifyListeners();
  }

  void playTrack(int index) {
    if (index < 0 || index >= _queue.length) {
      return;
    }
    _invalidatePendingBrowse();
    _currentIndex = index;
    _isPlaying = true;
    _errorMessage = null;
    resetProgress();
    notifyListeners();
  }

  void shuffle() {
    if (_queue.isEmpty) {
      return;
    }
    _invalidatePendingBrowse();
    final next = _random.nextInt(_queue.length);
    _currentIndex = next == _currentIndex ? (next + 1) % _queue.length : next;
    _isPlaying = true;
    _errorMessage = null;
    resetProgress();
    notifyListeners();
  }

  void next() {
    if (_queue.isEmpty) {
      return;
    }
    _invalidatePendingBrowse();
    _currentIndex = (_currentIndex + 1) % _queue.length;
    _isPlaying = true;
    _errorMessage = null;
    resetProgress();
    notifyListeners();
  }

  void previous() {
    if (_queue.isEmpty) {
      return;
    }
    _invalidatePendingBrowse();
    _currentIndex = (_currentIndex - 1 + _queue.length) % _queue.length;
    _isPlaying = true;
    _errorMessage = null;
    resetProgress();
    notifyListeners();
  }

  void togglePlay() {
    if (_queue.isEmpty) {
      return;
    }
    _isPlaying = !_isPlaying;
    _errorMessage = null;
    notifyListeners();
  }

  void reportPlaybackError(String message) {
    _errorMessage = message;
    _isPlaying = false;
    resetProgress();
    notifyListeners();
  }

  bool saveActivePlaylist() {
    final playlist = _activePlaylist;
    if (playlist == null ||
        _savedPlaylists.any((saved) => saved.id == playlist.id)) {
      return false;
    }
    _savedPlaylists = <Playlist>[..._savedPlaylists, playlist];
    notifyListeners();
    return true;
  }

  List<Track> searchTracks(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return queue;
    }
    return _queue
        .where(
          (track) =>
              track.title.toLowerCase().contains(normalized) ||
              track.artist.toLowerCase().contains(normalized),
        )
        .toList();
  }

  Future<TrackAudio?> resolveCurrentAudio() async {
    final track = currentTrack;
    if (track == null) {
      return null;
    }
    return audioSource.resolve(track);
  }

  void updateProgress(Duration position, Duration duration) {
    if (duration.inMilliseconds <= 0) {
      return;
    }
    final next =
        (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
    if ((progress.value - next).abs() > 0.005) {
      progress.value = next;
    }
  }

  void resetProgress() {
    progress.value = 0;
  }

  @override
  void dispose() {
    progress.dispose();
    super.dispose();
  }
}
