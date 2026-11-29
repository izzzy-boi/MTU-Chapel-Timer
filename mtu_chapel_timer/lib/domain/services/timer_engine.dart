import 'dart:async';
import 'dart:math' as math;
import '../models/timer_snapshot.dart';
import '../models/timer_state.dart';
import '../../core/errors/app_exceptions.dart';

/// Callback type for timer snapshot updates
typedef TimerTickCallback = void Function(TimerSnapshot snapshot);
typedef TimerCompletedCallback = void Function();
typedef TimerStateChangedCallback = void Function(TimerState newState);

/// High-precision, drift-free monotonic countdown timer engine.
///
/// Calculations rely entirely on Dart's monotonic [Stopwatch] and accumulated
/// elapsed duration, ensuring that delayed UI frames or system sleep never cause
/// clock drift or inaccurate countdowns.
class TimerEngine {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _uiTicker;

  TimerState _state = TimerState.idle;
  int _totalDurationSeconds = 0;
  int _accumulatedElapsedMicroseconds = 0;
  String _activeEventTitle = 'No Active Event';

  int warningThresholdSeconds;
  int criticalThresholdSeconds;
  String chapelName;

  final List<TimerTickCallback> _tickListeners = [];
  final List<TimerCompletedCallback> _completedListeners = [];
  final List<TimerStateChangedCallback> _stateChangedListeners = [];

  TimerEngine({
    this.warningThresholdSeconds = 300,
    this.criticalThresholdSeconds = 60,
    this.chapelName = 'MTU Chapel',
  });

  // Getters
  TimerState get state => _state;
  int get totalDurationSeconds => _totalDurationSeconds;
  String get activeEventTitle => _activeEventTitle;

  void updateThresholds({int? warningSeconds, int? criticalSeconds, String? chapelName}) {
    if (warningSeconds != null) warningThresholdSeconds = warningSeconds;
    if (criticalSeconds != null) criticalThresholdSeconds = criticalSeconds;
    if (chapelName != null) this.chapelName = chapelName;
    _notifyTick();
  }

  /// Calculates the exact remaining seconds using monotonic stopwatch microseconds
  int get remainingSeconds {
    if (_totalDurationSeconds <= 0) return 0;
    if (_state == TimerState.completed) return 0;

    final currentRunningMicroseconds = _stopwatch.elapsedMicroseconds;
    final totalElapsedMicroseconds =
        _accumulatedElapsedMicroseconds + currentRunningMicroseconds;
    final totalElapsedSeconds = totalElapsedMicroseconds ~/ 1000000;

    final remaining = _totalDurationSeconds - totalElapsedSeconds;
    return math.max(0, remaining);
  }

  /// Generates the current snapshot
  TimerSnapshot get snapshot => TimerSnapshot(
        eventTitle: _activeEventTitle,
        remainingSeconds: remainingSeconds,
        totalDurationSeconds: _totalDurationSeconds,
        timerState: _state,
        warningThresholdSeconds: warningThresholdSeconds,
        criticalThresholdSeconds: criticalThresholdSeconds,
        chapelName: chapelName,
      );

  /// Loads a new event and duration into the timer
  void loadEvent({
    required String title,
    required int durationSeconds,
    bool autoStart = false,
  }) {
    if (durationSeconds < 0) {
      throw const ValidationException('Duration cannot be negative');
    }

    _stopTicker();
    _stopwatch.reset();
    _stopwatch.stop();

    _activeEventTitle = title;
    _totalDurationSeconds = durationSeconds;
    _accumulatedElapsedMicroseconds = 0;
    _transitionTo(TimerState.idle);

    if (autoStart && durationSeconds > 0) {
      start();
    } else {
      _notifyTick();
    }
  }

  /// Starts the countdown from Idle
  void start() {
    if (_state == TimerState.running) {
      return; // Idempotent: already running
    }
    if (_state == TimerState.paused) {
      resume();
      return;
    }
    if (_state == TimerState.completed) {
      throw const InvalidTimerStateTransitionException(
          'Cannot start a completed timer. Reset it first.');
    }
    if (_totalDurationSeconds <= 0) {
      throw const InvalidTimerStateTransitionException(
          'Cannot start a timer with 0 duration.');
    }

    _accumulatedElapsedMicroseconds = 0;
    _stopwatch.reset();
    _stopwatch.start();
    _transitionTo(TimerState.running);
    _startTicker();
    _notifyTick();
  }

  /// Pauses the countdown at the exact remaining time
  void pause() {
    if (_state != TimerState.running) {
      return; // Only running timers can be paused
    }

    _stopwatch.stop();
    _accumulatedElapsedMicroseconds += _stopwatch.elapsedMicroseconds;
    _stopwatch.reset();
    _stopTicker();

    _transitionTo(TimerState.paused);
    _notifyTick();
  }

  /// Resumes the countdown from where it was paused
  void resume() {
    if (_state != TimerState.paused) {
      return; // Only paused timers can be resumed
    }
    if (remainingSeconds <= 0) {
      _complete();
      return;
    }

    _stopwatch.reset();
    _stopwatch.start();
    _transitionTo(TimerState.running);
    _startTicker();
    _notifyTick();
  }

  /// Restores the active event to its original duration
  void reset() {
    _stopTicker();
    _stopwatch.reset();
    _stopwatch.stop();
    _accumulatedElapsedMicroseconds = 0;

    _transitionTo(TimerState.idle);
    _notifyTick();
  }

  /// Adds additional time in seconds to the current timer session.
  /// Seamlessly extends running, paused, completed, or idle countdowns.
  void addSeconds(int seconds) {
    if (seconds <= 0) return;

    _totalDurationSeconds += seconds;

    // If the timer was completed, adding time revives it back to active running countdown
    if (_state == TimerState.completed) {
      _accumulatedElapsedMicroseconds = (_totalDurationSeconds - seconds) * 1000000;
      _stopwatch.reset();
      _stopwatch.start();
      _transitionTo(TimerState.running);
      _startTicker();
    }

    _notifyTick();
  }

  /// Convenience helper to add extra minutes to the current session
  void addMinutes(int minutes) => addSeconds(minutes * 60);

  /// Completes the countdown immediately
  void completeNow() {
    _complete();
  }

  /// Internal handler when countdown reaches zero
  void _complete() {
    _stopTicker();
    _stopwatch.reset();
    _stopwatch.stop();
    _accumulatedElapsedMicroseconds = _totalDurationSeconds * 1000000;

    _transitionTo(TimerState.completed);
    _notifyTick();

    for (final listener in [..._completedListeners]) {
      listener();
    }
  }

  /// Starts the periodic UI refresh ticker (every 50ms for smooth 20fps responsiveness)
  void _startTicker() {
    _stopTicker();
    _uiTicker = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (_state == TimerState.running) {
        if (remainingSeconds <= 0) {
          _complete();
        } else {
          _notifyTick();
        }
      }
    });
  }

  void _stopTicker() {
    _uiTicker?.cancel();
    _uiTicker = null;
  }

  void _transitionTo(TimerState newState) {
    if (_state != newState) {
      _state = newState;
      for (final listener in [..._stateChangedListeners]) {
        listener(newState);
      }
    }
  }

  void _notifyTick() {
    final current = snapshot;
    for (final listener in [..._tickListeners]) {
      listener(current);
    }
  }

  // Listener management
  void addTickListener(TimerTickCallback listener) => _tickListeners.add(listener);
  void removeTickListener(TimerTickCallback listener) => _tickListeners.remove(listener);

  void addCompletedListener(TimerCompletedCallback listener) =>
      _completedListeners.add(listener);
  void removeCompletedListener(TimerCompletedCallback listener) =>
      _completedListeners.remove(listener);

  void addStateChangedListener(TimerStateChangedCallback listener) =>
      _stateChangedListeners.add(listener);
  void removeStateChangedListener(TimerStateChangedCallback listener) =>
      _stateChangedListeners.remove(listener);

  void dispose() {
    _stopTicker();
    _stopwatch.stop();
    _tickListeners.clear();
    _completedListeners.clear();
    _stateChangedListeners.clear();
  }
}
