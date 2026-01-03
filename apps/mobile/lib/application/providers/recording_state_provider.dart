import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the most recently saved recording file path (if any)
final lastRecordingPathProvider = StateProvider<String?>((ref) => null);
