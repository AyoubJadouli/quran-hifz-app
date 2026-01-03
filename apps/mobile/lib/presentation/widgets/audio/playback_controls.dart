import 'package:flutter/material.dart';

class PlaybackControls extends StatelessWidget {
  final Future<void> Function() onPlay;
  final Future<void> Function() onPause;
  final Future<void> Function() onResume;
  final Future<void> Function() onStop;

  const PlaybackControls({
    super.key,
    required this.onPlay,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(icon: const Icon(Icons.play_arrow), onPressed: onPlay),
        IconButton(icon: const Icon(Icons.pause), onPressed: onPause),
        IconButton(icon: const Icon(Icons.play_circle_outline), onPressed: onResume),
        IconButton(icon: const Icon(Icons.stop), onPressed: onStop),
      ],
    );
  }
}
