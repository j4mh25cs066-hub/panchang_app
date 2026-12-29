import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/stotra_track.dart';

/// Singleton audio engine backed by `just_audio` for one-click stotra playback.
class AudioService extends ChangeNotifier {
  AudioService._internal() {
    _bindPlayerStreams();
  }

  static final AudioService instance = AudioService._internal();

  factory AudioService() => instance;

  final AudioPlayer _player = AudioPlayer();

  final ValueNotifier<StotraTrack?> currentTrackNotifier =
      ValueNotifier<StotraTrack?>(null);
  final ValueNotifier<bool> isPlayingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<Duration> positionNotifier =
      ValueNotifier<Duration>(Duration.zero);
  final ValueNotifier<Duration> durationNotifier =
      ValueNotifier<Duration>(Duration.zero);

  final List<StreamSubscription<dynamic>> _subscriptions =
      <StreamSubscription<dynamic>>[];

  StotraTrack? _failedTrack;

  StotraTrack? get currentTrack => currentTrackNotifier.value;
  bool get isPlaying => isPlayingNotifier.value;
  Duration get position => positionNotifier.value;
  Duration get duration => durationNotifier.value;
  bool get hasError => _failedTrack != null;

  String? errorMessage({bool isKannada = false}) {
    final track = _failedTrack;
    if (track == null) {
      return null;
    }
    final title = track.localizedTitle(isKannada);
    return isKannada
        ? '$title ಆಡಿಯೋ ಫೈಲ್ ಇನ್ನೂ ಲಭ್ಯವಿಲ್ಲ.'
        : 'Audio for $title is not available on this device yet.';
  }

  void clearError() {
    if (_failedTrack == null) {
      return;
    }
    _failedTrack = null;
    notifyListeners();
  }

  void _bindPlayerStreams() {
    _subscriptions.add(
      _player.playerStateStream.listen(
        (state) {
          final completed = state.processingState == ProcessingState.completed;
          final nextPlaying = state.playing && !completed;
          if (completed) {
            positionNotifier.value = Duration.zero;
          }
          if (isPlayingNotifier.value != nextPlaying) {
            isPlayingNotifier.value = nextPlaying;
            notifyListeners();
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          _handlePlaybackFailure(currentTrack, error);
        },
      ),
    );

    _subscriptions.add(
      _player.playbackEventStream.listen(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          _handlePlaybackFailure(currentTrack, error);
        },
      ),
    );

    _subscriptions.add(
      _player.positionStream.listen((pos) {
        positionNotifier.value = pos;
        notifyListeners();
      }),
    );

    _subscriptions.add(
      _player.durationStream.listen((dur) {
        if (dur != null && dur > Duration.zero) {
          durationNotifier.value = dur;
          notifyListeners();
        }
      }),
    );
  }

  void _handlePlaybackFailure(StotraTrack? track, Object error) {
    debugPrint('AudioService playback error (${track?.assetPath}): $error');
    _failedTrack = track;
    currentTrackNotifier.value = null;
    isPlayingNotifier.value = false;
    positionNotifier.value = Duration.zero;
    durationNotifier.value = Duration.zero;
    notifyListeners();
  }

  /// Starts playback immediately for a new track, or toggles play/pause if active.
  Future<void> toggleOrPlay(StotraTrack track) async {
    _failedTrack = null;

    if (currentTrack?.id == track.id) {
      await togglePlayPause();
      return;
    }

    currentTrackNotifier.value = track;
    positionNotifier.value = Duration.zero;
    durationNotifier.value = track.duration;
    notifyListeners();

    try {
      final loadedDuration = await _player.setAsset(track.assetPath);
      if (loadedDuration == null || loadedDuration <= Duration.zero) {
        _handlePlaybackFailure(track, StateError('Empty or unreadable audio asset'));
        return;
      }
      durationNotifier.value = loadedDuration;
      await _player.play();
    } catch (error) {
      _handlePlaybackFailure(track, error);
    }
  }

  /// Toggles play/pause on the currently loaded track.
  Future<void> togglePlayPause() async {
    final active = currentTrack;
    if (active == null) {
      return;
    }
    _failedTrack = null;

    try {
      if (isPlaying) {
        await _player.pause();
      } else {
        if (_player.processingState == ProcessingState.idle) {
          final loadedDuration = await _player.setAsset(active.assetPath);
          if (loadedDuration == null || loadedDuration <= Duration.zero) {
            _handlePlaybackFailure(
              active,
              StateError('Empty or unreadable audio asset'),
            );
            return;
          }
          durationNotifier.value = loadedDuration;
        } else if (_player.processingState == ProcessingState.completed) {
          await _player.seek(Duration.zero);
        }
        await _player.play();
      }
    } catch (error) {
      _handlePlaybackFailure(active, error);
    }
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> stop() async {
    await _player.stop();
    currentTrackNotifier.value = null;
    isPlayingNotifier.value = false;
    positionNotifier.value = Duration.zero;
    durationNotifier.value = Duration.zero;
    _failedTrack = null;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _player.dispose();
    currentTrackNotifier.dispose();
    isPlayingNotifier.dispose();
    positionNotifier.dispose();
    durationNotifier.dispose();
    super.dispose();
  }
}
