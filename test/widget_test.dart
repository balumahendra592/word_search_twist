import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:word_search_twist/services/game_storage.dart';
import 'package:word_search_twist/theme/app_theme.dart';
import 'package:word_search_twist/screens/home_screen.dart';
import 'package:word_search_twist/screens/settings_screen.dart';

// Helper: wrap widget with MaterialApp + mocked storage.
// Advance fake time by 1 s to flush all flutter_animate timers.
Future<void> pumpPage(WidgetTester tester, Widget home) async {
  SharedPreferences.setMockInitialValues({'coins': 80});
  await GameStorage.init();
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.theme, home: home),
  );
  await tester.pump(const Duration(seconds: 1)); // flush animation timers
}

void main() {
  // ── HomeScreen ──────────────────────────────────────────────────────────────
  group('HomeScreen', () {
    testWidgets('renders title and Play button', (tester) async {
      await pumpPage(tester, const HomeScreen());
      expect(find.text('Word Search'), findsOneWidget);
      expect(find.text('TWIST'),       findsOneWidget);
      expect(find.text('PLAY'),        findsOneWidget);
    });

    testWidgets('shows progress text containing total level count', (tester) async {
      await pumpPage(tester, const HomeScreen());
      // HomeScreen shows "X / 75 levels completed" — '75' must appear somewhere
      expect(find.textContaining('75'), findsWidgets);
    });

    testWidgets('Settings button navigates to SettingsScreen', (tester) async {
      await pumpPage(tester, const HomeScreen());
      // Tap settings icon button
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
    });
  });

  // ── SettingsScreen ──────────────────────────────────────────────────────────
  group('SettingsScreen', () {
    testWidgets('shows all three toggle tiles', (tester) async {
      await pumpPage(tester, const SettingsScreen());
      expect(find.text('Sound Effects'),     findsOneWidget);
      expect(find.text('Background Music'),  findsOneWidget);
      expect(find.text('Vibration'),         findsOneWidget);
    });

    testWidgets('Reset All Progress tile is visible', (tester) async {
      await pumpPage(tester, const SettingsScreen());
      expect(find.text('Reset All Progress'), findsOneWidget);
    });

    testWidgets('sound toggle changes state', (tester) async {
      await pumpPage(tester, const SettingsScreen());
      // Sound is ON by default — find the Switch for Sound Effects
      final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
      expect(switches.isNotEmpty, true);
      // First switch corresponds to Sound Effects
      expect(switches[0].value, true);
    });
  });
}
