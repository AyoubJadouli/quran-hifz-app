import 'package:audio_core/src/interfaces/audio_engine.dart';

class ResumePlayback {
  final AudioEngine _audio;
  ResumePlayback(this._audio);

  Future<void> execute() => _audio.resumePlayback();
}
