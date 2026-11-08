import 'package:flutter_test/flutter_test.dart';
import 'package:mtu_chapel_timer/core/errors/app_exceptions.dart';
import 'package:mtu_chapel_timer/domain/models/timer_state.dart';
import 'package:mtu_chapel_timer/domain/services/timer_engine.dart';

void main() {
  group('TimerEngine Unit Tests', () {
    late TimerEngine engine;

    setUp(() {
      engine = TimerEngine(
        warningThresholdSeconds: 300,
        criticalThresholdSeconds: 60,
        chapelName: 'Test Chapel',
      );
    });

    tearDown(() {
      engine.dispose();
    });

    test('Initial state is idle with zero remaining', () {
      expect(engine.state, TimerState.idle);
      expect(engine.remainingSeconds, 0);
      expect(engine.totalDurationSeconds, 0);
    });

    test('loadEvent correctly sets duration and title in idle state', () {
      engine.loadEvent(title: 'Opening Prayer', durationSeconds: 300);

      expect(engine.state, TimerState.idle);
      expect(engine.activeEventTitle, 'Opening Prayer');
      expect(engine.totalDurationSeconds, 300);
      expect(engine.remainingSeconds, 300);
      expect(engine.snapshot.formattedRemaining, '00:05:00');
    });

    test('Negative duration throws ValidationException', () {
      expect(
        () => engine.loadEvent(title: 'Invalid', durationSeconds: -10),
        throwsA(isA<ValidationException>()),
      );
    });

    test('Cannot start a timer with 0 duration', () {
      expect(
        () => engine.start(),
        throwsA(isA<InvalidTimerStateTransitionException>()),
      );
    });

    test('start() moves to Running and ticks', () async {
      engine.loadEvent(title: 'Praise & Worship', durationSeconds: 10);
      engine.start();

      expect(engine.state, TimerState.running);
      expect(engine.snapshot.timerState, TimerState.running);
    });

    test('pause() freezes time and resume() continues from exact elapsed', () async {
      engine.loadEvent(title: 'Sermon', durationSeconds: 100);
      engine.start();

      await Future.delayed(const Duration(milliseconds: 150));
      engine.pause();

      expect(engine.state, TimerState.paused);
      final remainingAtPause = engine.remainingSeconds;

      // Wait while paused: remaining time must NOT change!
      await Future.delayed(const Duration(milliseconds: 100));
      expect(engine.remainingSeconds, remainingAtPause);

      // Resume: must continue from frozen remaining time, NOT restart from 100!
      engine.resume();
      expect(engine.state, TimerState.running);
      expect(engine.remainingSeconds, lessThanOrEqualTo(remainingAtPause));
    });

    test('reset() restores original duration and idle state', () async {
      engine.loadEvent(title: 'Announcements', durationSeconds: 300);
      engine.start();

      await Future.delayed(const Duration(milliseconds: 100));
      engine.reset();

      expect(engine.state, TimerState.idle);
      expect(engine.remainingSeconds, 300);
    });

    test('Completes when remaining reaches 0 and fires listeners', () async {
      bool completedFired = false;
      engine.addCompletedListener(() {
        completedFired = true;
      });

      // 1-second countdown
      engine.loadEvent(title: 'Brief Test', durationSeconds: 1);
      engine.start();

      // Wait for completion (1 second + ticker margin)
      await Future.delayed(const Duration(milliseconds: 1200));

      expect(engine.state, TimerState.completed);
      expect(engine.remainingSeconds, 0);
      expect(completedFired, isTrue);

      // Starting completed timer directly must throw InvalidTimerStateTransitionException
      expect(
        () => engine.start(),
        throwsA(isA<InvalidTimerStateTransitionException>()),
      );
    });

    test('Threshold flags trigger accurately in snapshot', () {
      engine.loadEvent(title: 'Warning Test', durationSeconds: 200); // <= 300 (warning)
      expect(engine.snapshot.isWarning, isTrue);
      expect(engine.snapshot.isCritical, isFalse);

      engine.loadEvent(title: 'Critical Test', durationSeconds: 30); // <= 60 (critical)
      expect(engine.snapshot.isCritical, isTrue);
      expect(engine.snapshot.isWarning, isFalse);
    });

    test('addMinutes and addSeconds seamlessly extend countdown', () {
      engine.loadEvent(title: 'Sermon', durationSeconds: 600); // 10 min
      expect(engine.remainingSeconds, 600);

      engine.addMinutes(5); // Add 5 minutes (300s)
      expect(engine.remainingSeconds, 900); // 15 min
      expect(engine.totalDurationSeconds, 900);

      engine.addSeconds(30);
      expect(engine.remainingSeconds, 930);
    });

    test('addMinutes on completed timer revives it to active running state', () async {
      engine.loadEvent(title: 'Short', durationSeconds: 1);
      engine.start();
      await Future.delayed(const Duration(milliseconds: 1200));
      expect(engine.state, TimerState.completed);
      expect(engine.remainingSeconds, 0);

      // Add 2 minutes to revive
      engine.addMinutes(2);
      expect(engine.state, TimerState.running);
      expect(engine.remainingSeconds, 120);
    });
  });
}
