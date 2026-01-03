import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_hifz_mobile/presentation/routes/app_router.dart';
import 'package:quran_hifz_mobile/presentation/screens/home/home_screen.dart';
import 'package:quran_hifz_mobile/presentation/screens/recording/recording_screen.dart';
import 'package:quran_hifz_mobile/presentation/screens/playback/playback_screen.dart';
import 'package:quran_hifz_mobile/presentation/screens/settings/settings_screen.dart';
import 'package:quran_hifz_mobile/presentation/screens/progress/progress_screen.dart';

Widget _app(Widget home) {
  return ProviderScope(
    child: MaterialApp(
      routes: AppRoutes.routes(),
      home: home,
    ),
  );
}

void main() {
  testWidgets('HomeScreen shows menu and navigates', (tester) async {
    await tester.pumpWidget(_app(const HomeScreen()));

    expect(find.text('Quran Hifz'), findsOneWidget);
    expect(find.text('Recording'), findsOneWidget);
    expect(find.text('Playback'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Navigate to Recording
    await tester.tap(find.text('Recording'));
    await tester.pumpAndSettle();
    expect(find.byType(RecordingScreen), findsOneWidget);

    // Navigate back and to Playback
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Playback'));
    await tester.pumpAndSettle();
    expect(find.byType(PlaybackScreen), findsOneWidget);

    // Navigate to Settings
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    // Navigate to Progress
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgressScreen), findsOneWidget);
  });
}
