import 'package:flutter_test/flutter_test.dart';
import 'package:mtu_chapel_timer/domain/models/chapel_event.dart';
import 'package:mtu_chapel_timer/domain/models/chapel_programme.dart';
import 'package:mtu_chapel_timer/domain/models/display_config.dart';
import 'package:mtu_chapel_timer/domain/models/timer_snapshot.dart';
import 'package:mtu_chapel_timer/domain/models/timer_state.dart';

void main() {
  group('Domain Models Unit Tests', () {
    test('ChapelEvent serializes and deserializes correctly', () {
      const event = ChapelEvent(
        id: 'evt-100',
        title: 'Scripture Reading',
        description: 'Psalm 23',
        durationSeconds: 300,
        notes: 'Prepare reading on lectern',
        order: 2,
        status: EventStatus.upcoming,
      );

      final json = event.toJson();
      final fromJson = ChapelEvent.fromJson(json);

      expect(fromJson.id, event.id);
      expect(fromJson.title, event.title);
      expect(fromJson.description, event.description);
      expect(fromJson.durationSeconds, event.durationSeconds);
      expect(fromJson.notes, event.notes);
      expect(fromJson.order, event.order);
      expect(fromJson.status, event.status);
      expect(fromJson.formattedDuration, '00:05:00');
    });

    test('ChapelProgramme metrics calculate accurately', () {
      final prog = ChapelProgramme.createDefault();

      expect(prog.events.length, 8);
      expect(prog.totalDurationSeconds, 300 + 900 + 300 + 600 + 600 + 2100 + 300 + 300);
      expect(prog.formattedTotalDuration, contains('hr'));
      expect(prog.completedEventsCount, 0);
      expect(prog.upcomingEventsCount, 8);
    });

    test('TimerSnapshot progress calculation is clamped between 0.0 and 1.0', () {
      const snapHalf = TimerSnapshot(
        eventTitle: 'Test',
        remainingSeconds: 50,
        totalDurationSeconds: 100,
        timerState: TimerState.running,
      );
      expect(snapHalf.progress, 0.5);

      const snapComplete = TimerSnapshot(
        eventTitle: 'Test',
        remainingSeconds: 0,
        totalDurationSeconds: 100,
        timerState: TimerState.completed,
      );
      expect(snapComplete.progress, 1.0);
    });

    test('DisplayConfig round-trip JSON serialization works', () {
      const config = DisplayConfig(
        themeMode: DisplayThemeMode.light,
        warningThresholdSeconds: 240,
        criticalThresholdSeconds: 45,
        soundAlertEnabled: false,
        chapelName: 'Grace Chapel',
      );

      final json = config.toJson();
      final fromJson = DisplayConfig.fromJson(json);

      expect(fromJson.themeMode, DisplayThemeMode.light);
      expect(fromJson.warningThresholdSeconds, 240);
      expect(fromJson.criticalThresholdSeconds, 45);
      expect(fromJson.soundAlertEnabled, isFalse);
      expect(fromJson.chapelName, 'Grace Chapel');
    });
  });
}
