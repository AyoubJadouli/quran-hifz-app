import 'package:flutter_riverpod/flutter_riverpod.dart';

/// UI/session state: whether the user is in forced recitation mode for the current chunk.
/// When true, the ayat content should be obscured and a Revision panel shown.
final recitationModeProvider = StateProvider<bool>((ref) => false);

/// Navigation direction for slide animation in QuranDisplayPanel:
///  1 = forward (next), -1 = backward (prev), 0 = none
final navDirectionProvider = StateProvider<int>((ref) => 0);
