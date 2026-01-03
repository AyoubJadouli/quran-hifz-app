import 'package:audio_core/src/interfaces/audio_engine.dart';

class StopPlayback {
  final AudioEngine _audio;
  StopPlayback(this._audio);

  Future<void> execute() => _audio.stopPlayback();
}
