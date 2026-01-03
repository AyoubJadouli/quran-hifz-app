import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/top_bar/top_bar.dart';
import '../../widgets/quran/quran_display_panel.dart';
import '../../widgets/recordings/recordings_panel.dart'; // TODO: Create this
import '../../widgets/controls/control_dock.dart'; // TODO: Create this

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const TopBar(),
      body: Column(
        children: [
          const QuranDisplayPanel(),
          Flexible(
            fit: FlexFit.loose,
            child: SizedBox(
              height: 240,
              child: const RecordingsPanel(),
            ),
          ), // Bounded height; shrinks if space is tight to avoid overflow
          const ControlDock(), // Fixed dock; do not expand to avoid unbounded constraints
        ],
      ),
    );
  }
}
