import 'timer_state.dart';
import '../../core/utils/time_formatter.dart';

/// An immutable point-in-time snapshot of the active timer.
/// Used for UI updates and inter-window synchronization.
class TimerSnapshot {
  final String eventTitle;
  final int remainingSeconds;
  final int totalDurationSeconds;
  final TimerState timerState;
  final int warningThresholdSeconds;
  final int criticalThresholdSeconds;
  final String chapelName;

  const TimerSnapshot({
    required this.eventTitle,
    required this.remainingSeconds,
    required this.totalDurationSeconds,
    required this.timerState,
    this.warningThresholdSeconds = 300,
    this.criticalThresholdSeconds = 60,
    this.chapelName = 'MTU Chapel',
  });

  /// Formatted remaining time in HH:mm:ss
  String get formattedRemaining => TimeFormatter.formatSecondsToHms(remainingSeconds);

  /// Progress fraction from 0.0 (started) to 1.0 (completed)
  double get progress {
    if (totalDurationSeconds <= 0) return 0.0;
    final elapsed = totalDurationSeconds - remainingSeconds;
    return (elapsed / totalDurationSeconds).clamp(0.0, 1.0);
  }

  /// True if remaining time is at or below warning threshold
  bool get isWarning =>
      remainingSeconds > 0 &&
      remainingSeconds <= warningThresholdSeconds &&
      remainingSeconds > criticalThresholdSeconds;

  /// True if remaining time is at or below critical threshold
  bool get isCritical =>
      remainingSeconds > 0 && remainingSeconds <= criticalThresholdSeconds;

  /// True if countdown reached zero and is completed
  bool get isCompleted =>
      timerState.isCompleted ||
      (remainingSeconds <= 0 &&
          totalDurationSeconds > 0 &&
          timerState != TimerState.idle);

  /// Initial idle snapshot
  factory TimerSnapshot.initial({String title = 'No Active Event', int duration = 0, String chapelName = 'MTU Chapel'}) {
    return TimerSnapshot(
      eventTitle: title,
      remainingSeconds: duration,
      totalDurationSeconds: duration,
      timerState: TimerState.idle,
      chapelName: chapelName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'eventTitle': eventTitle,
      'remainingSeconds': remainingSeconds,
      'totalDurationSeconds': totalDurationSeconds,
      'timerState': timerState.name,
      'warningThresholdSeconds': warningThresholdSeconds,
      'criticalThresholdSeconds': criticalThresholdSeconds,
      'chapelName': chapelName,
    };
  }

  factory TimerSnapshot.fromJson(Map<String, dynamic> json) {
    return TimerSnapshot(
      eventTitle: json['eventTitle'] as String? ?? '',
      remainingSeconds: json['remainingSeconds'] as int? ?? 0,
      totalDurationSeconds: json['totalDurationSeconds'] as int? ?? 0,
      timerState: TimerState.values.firstWhere(
        (e) => e.name == json['timerState'],
        orElse: () => TimerState.idle,
      ),
      warningThresholdSeconds: json['warningThresholdSeconds'] as int? ?? 300,
      criticalThresholdSeconds: json['criticalThresholdSeconds'] as int? ?? 60,
      chapelName: json['chapelName'] as String? ?? 'MTU Chapel',
    );
  }
}
