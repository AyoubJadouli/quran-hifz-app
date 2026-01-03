import 'package:audio_core/src/interfaces/audio_engine.dart';

class PausePlayback {
  final AudioEngine _audio;
  PausePlayback(this._audio);

  Future<void> execute() => _audio.pausePlayback();
}
