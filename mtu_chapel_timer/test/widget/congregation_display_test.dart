import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtu_chapel_timer/domain/models/display_config.dart';
import 'package:mtu_chapel_timer/domain/models/timer_snapshot.dart';
import 'package:mtu_chapel_timer/domain/models/timer_state.dart';
import 'package:mtu_chapel_timer/presentation/congregation/congregation_display_screen.dart';

void main() {
  group('CongregationDisplayScreen Widget Tests', () {
    testWidgets('Renders public information clearly without leaking private notes', (tester) async {
      const snapshot = TimerSnapshot(
        eventTitle: 'Sermon',
        remainingSeconds: 2100,
        totalDurationSeconds: 2100,
        timerState: TimerState.running,
        chapelName: 'MTU Chapel',
      );

      const config = DisplayConfig(
        themeMode: DisplayThemeMode.dark,
        chapelName: 'MTU Chapel',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: CongregationDisplayScreen(
            snapshot: snapshot,
            config: config,
          ),
        ),
      );

      // Verify Public branding, event title, and huge countdown
      expect(find.text('MTU CHAPEL'), findsOneWidget);
      expect(find.text('SERMON'), findsOneWidget);
      expect(find.text('00:35:00'), findsOneWidget);

      // Critical Privacy verification: NO operator notes, edit buttons, or controls must exist!
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.text('Private Operator Notes'), findsNothing);
      expect(find.text('Reset Timer'), findsNothing);
      expect(find.text('Next Event'), findsNothing);
      expect(find.text('Skip Event'), findsNothing);
    });

    testWidgets('Displays PAUSED badge when timer is paused', (tester) async {
      const snapshot = TimerSnapshot(
        eventTitle: 'Choir Ministration',
        remainingSeconds: 300,
        totalDurationSeconds: 600,
        timerState: TimerState.paused,
      );

      const config = DisplayConfig(showPausedIndicator: true);

      await tester.pumpWidget(
        const MaterialApp(
          home: CongregationDisplayScreen(
            snapshot: snapshot,
            config: config,
          ),
        ),
      );

      expect(find.text('PAUSED'), findsOneWidget);
    });

    testWidgets('Displays TIME EXPIRED badge when timer reaches completion', (tester) async {
      const snapshot = TimerSnapshot(
        eventTitle: 'Announcements',
        remainingSeconds: 0,
        totalDurationSeconds: 300,
        timerState: TimerState.completed,
      );

      const config = DisplayConfig();

      await tester.pumpWidget(
        const MaterialApp(
          home: CongregationDisplayScreen(
            snapshot: snapshot,
            config: config,
          ),
        ),
      );

      expect(find.text('TIME EXPIRED'), findsOneWidget);
      expect(find.text('00:00:00'), findsOneWidget);
    });
  });
}
