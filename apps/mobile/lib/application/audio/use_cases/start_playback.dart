import 'package:audio_core/src/interfaces/audio_engine.dart';

class StartPlayback {
  final AudioEngine _audio;
  StartPlayback(this._audio);

  Future<void> execute(String filePath, {double speed = 1.0}) {
    return _audio.startPlayback(filePath, speed: speed);
  }
}
