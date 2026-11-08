/// Formal states for the Chapel Timer state machine
enum TimerState {
  idle,
  running,
  paused,
  completed;

  bool get isIdle => this == TimerState.idle;
  bool get isRunning => this == TimerState.running;
  bool get isPaused => this == TimerState.paused;
  bool get isCompleted => this == TimerState.completed;

  String get label {
    switch (this) {
      case TimerState.idle:
        return 'IDLE';
      case TimerState.running:
        return 'RUNNING';
      case TimerState.paused:
        return 'PAUSED';
      case TimerState.completed:
        return 'TIME UP';
    }
  }
}

/// Lifecycle status for an activity/event within a service programme
enum EventStatus {
  upcoming,
  active,
  completed,
  skipped;

  bool get isUpcoming => this == EventStatus.upcoming;
  bool get isActive => this == EventStatus.active;
  bool get isCompleted => this == EventStatus.completed;
  bool get isSkipped => this == EventStatus.skipped;

  String get label {
    switch (this) {
      case EventStatus.upcoming:
        return 'Upcoming';
      case EventStatus.active:
        return 'Active';
      case EventStatus.completed:
        return 'Completed';
      case EventStatus.skipped:
        return 'Skipped';
    }
  }
}
