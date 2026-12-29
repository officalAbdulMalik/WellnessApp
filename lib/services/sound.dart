import 'package:audioplayers/audioplayers.dart';

/// Background sound for a session.
abstract class SoundService {
  /// Starts [name] ('Waves', 'Rain', 'Hum') on a loop. Returns false when the
  /// sound could not be played. 'Off' stops the sound and returns true.
  Future<bool> play(String name, double volume);

  Future<void> setVolume(double volume);

  Future<void> pause();

  Future<void> resume();

  Future<void> stop();
}

class LoopSound implements SoundService {
  AudioPlayer? _player;
  bool _playing = false;

  @override
  Future<bool> play(String name, double volume) async {
    if (name == 'Off') {
      await stop();
      return true;
    }
    try {
      final player = _player ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.play(AssetSource('audio/${name.toLowerCase()}.wav'), volume: volume);
      _playing = true;
      return true;
    } on Object {
      _playing = false;
      return false;
    }
  }

  Future<void> _quietly(Future<void> Function(AudioPlayer p) run) async {
    final player = _player;
    if (player == null) return;
    try {
      await run(player);
    } on Object {
      // A sound problem must never stop the session.
    }
  }

  @override
  Future<void> setVolume(double volume) => _quietly((p) => p.setVolume(volume));

  @override
  Future<void> pause() => _quietly((p) => p.pause());

  @override
  Future<void> resume() => _quietly((p) async {
    if (_playing) await p.resume();
  });

  @override
  Future<void> stop() async {
    _playing = false;
    await _quietly((p) => p.stop());
  }
}

/// Used in tests and where audio is not wanted.
class SilentSound implements SoundService {
  String? playing;

  @override
  Future<bool> play(String name, double volume) async {
    playing = name == 'Off' ? null : name;
    return true;
  }

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> stop() async => playing = null;
}
