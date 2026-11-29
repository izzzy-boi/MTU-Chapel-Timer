import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/repositories/settings_repository.dart';
import '../domain/models/display_config.dart';
import '../domain/models/timer_snapshot.dart';
import '../domain/models/timer_state.dart';
import '../domain/services/audio_service.dart';
import '../domain/services/timer_engine.dart';
import 'programme_controller.dart';
import 'window_manager_service.dart';

/// Central coordinator managing timer actions, event transitions,
/// congregation display synchronization, and user preferences.
class TimerController extends ChangeNotifier {
  final TimerEngine timerEngine;
  final ProgrammeController programmeController;
  final WindowManagerService windowManagerService;
  final AudioService audioService;
  final SettingsRepository settingsRepository;

  DisplayConfig _displayConfig = const DisplayConfig();
  bool _isAutoProgressionEnabled = false;
  String? _lastLoadedEventId;

  TimerController({
    required this.timerEngine,
    required this.programmeController,
    required this.windowManagerService,
    required this.audioService,
    required this.settingsRepository,
  }) {
    _init();
  }

  // Getters
  TimerSnapshot get snapshot => timerEngine.snapshot;
  TimerState get state => timerEngine.state;
  DisplayConfig get displayConfig => _displayConfig;
  bool get isAutoProgressionEnabled => _isAutoProgressionEnabled;
  bool get isDisplayOpen => windowManagerService.isDisplayOpen;

  void _init() {
    // Listen to timer ticks to broadcast to UI and sub-window
    timerEngine.addTickListener((snapshot) {
      notifyListeners();
      windowManagerService.syncSnapshot(snapshot, _displayConfig);
    });

    // Listen to timer completion
    timerEngine.addCompletedListener(() async {
      programmeController.markCurrentCompleted();
      await audioService.playCompletionAlert();
      _syncToDisplay();

      if (_isAutoProgressionEnabled) {
        nextEvent(autoStartNext: true);
      }
    });

    // When active event changes in programme controller, load into timer engine
    programmeController.addListener(_onProgrammeChanged);
  }

  /// Initial load of settings and active event
  Future<void> initialize() async {
    _displayConfig = await settingsRepository.loadDisplayConfig();
    _isAutoProgressionEnabled = _displayConfig.autoProgressNextEvent;
    audioService.setEnabled(_displayConfig.soundAlertEnabled);

    timerEngine.updateThresholds(
      warningSeconds: _displayConfig.warningThresholdSeconds,
      criticalSeconds: _displayConfig.criticalThresholdSeconds,
      chapelName: _displayConfig.chapelName,
    );

    _loadCurrentEventIntoTimer();
    notifyListeners();
  }

  void _onProgrammeChanged() {
    final currentActive = programmeController.activeEvent;
    final currentActiveId = currentActive?.id;

    // If the active event ID changed (e.g. operator selected another event, or next/prev was called):
    if (currentActiveId != _lastLoadedEventId) {
      _loadCurrentEventIntoTimer();
      return;
    }

    // If the active event is still the same:
    // Only refresh if the timer is in the idle state (e.g. duration was edited in the dialog).
    // If the timer is completed, running, or paused, preserve that state until the operator
    // explicitly advances to the next event or resets it.
    if (timerEngine.state == TimerState.idle) {
      _loadCurrentEventIntoTimer();
    }
  }

  void _loadCurrentEventIntoTimer() {
    final active = programmeController.activeEvent;
    _lastLoadedEventId = active?.id;
    if (active != null) {
      timerEngine.loadEvent(
        title: active.title,
        durationSeconds: active.durationSeconds,
      );
    } else {
      timerEngine.loadEvent(
        title: 'No Active Event',
        durationSeconds: 0,
      );
    }
    notifyListeners();
    _syncToDisplay();
  }

  /// Broadcasts the latest timer snapshot to the congregation sub-window
  void _syncToDisplay() {
    if (!windowManagerService.isDisplayOpen) {
      unawaited(windowManagerService.openCongregationDisplay(
        initialSnapshot: timerEngine.snapshot,
        displayConfig: _displayConfig,
      ));
    } else {
      unawaited(windowManagerService.syncSnapshot(
        timerEngine.snapshot,
        _displayConfig,
      ));
    }
  }

  /// Adds additional minutes to the active timer session in real time.
  /// Seamlessly extends countdowns whether running, paused, completed, or idle.
  void addAdditionalMinutes(int minutes) {
    if (minutes <= 0) return;
    final additionalSeconds = minutes * 60;
    timerEngine.addMinutes(minutes);

    // Also update the active event model so service statistics and timeline remain accurate
    final active = programmeController.activeEvent;
    if (active != null) {
      programmeController.updateEvent(
        active.copyWith(durationSeconds: active.durationSeconds + additionalSeconds),
      );
    }

    notifyListeners();
    _syncToDisplay();
  }

  /// Explicitly selects and begins a countdown for a chosen activity by index
  Future<void> startEventByIndex(int index) async {
    programmeController.selectEventByIndex(index);
    final active = programmeController.activeEvent;
    if (active == null) return;

    timerEngine.loadEvent(
      title: active.title,
      durationSeconds: active.durationSeconds,
    );
    timerEngine.start();
    notifyListeners();
    _syncToDisplay();
  }

  /// Starts or resumes the countdown. Automatically updates the congregation display.
  Future<void> startTimer() async {
    final active = programmeController.activeEvent;
    if (active == null) return;

    if (timerEngine.state == TimerState.paused) {
      if (timerEngine.activeEventTitle == active.title) {
        timerEngine.resume();
      } else {
        // Paused on an older event; start new active event
        timerEngine.loadEvent(
          title: active.title,
          durationSeconds: active.durationSeconds,
        );
        timerEngine.start();
      }
    } else if (timerEngine.state == TimerState.completed) {
      // Completed; reload and restart fresh
      timerEngine.loadEvent(
        title: active.title,
        durationSeconds: active.durationSeconds,
      );
      timerEngine.start();
    } else if (timerEngine.state == TimerState.running) {
      // If active event changed while running, switch to new event
      if (timerEngine.activeEventTitle != active.title) {
        timerEngine.loadEvent(
          title: active.title,
          durationSeconds: active.durationSeconds,
        );
        timerEngine.start();
      }
    } else {
      // Idle
      timerEngine.loadEvent(
        title: active.title,
        durationSeconds: active.durationSeconds,
      );
      timerEngine.start();
    }

    notifyListeners();
    _syncToDisplay();
  }

  /// Freezes countdown at current remaining time
  void pauseTimer() {
    timerEngine.pause();
    notifyListeners();
    _syncToDisplay();
  }

  /// Continues countdown from current remaining time
  void resumeTimer() {
    timerEngine.resume();
    notifyListeners();
    _syncToDisplay();
  }

  /// Restores active event to original allocated duration
  void resetTimer() {
    timerEngine.reset();
    notifyListeners();
    _syncToDisplay();
  }

  /// Ends current event and switches to next
  void nextEvent({bool autoStartNext = false}) {
    final moved = programmeController.moveToNextEvent();
    if (moved) {
      final next = programmeController.activeEvent;
      if (next != null) {
        timerEngine.loadEvent(
          title: next.title,
          durationSeconds: next.durationSeconds,
          autoStart: autoStartNext,
        );
      }
    } else {
      // Reached the end of the programme
      timerEngine.reset();
    }
    notifyListeners();
    _syncToDisplay();
  }

  /// Returns to previous event
  void previousEvent() {
    final moved = programmeController.moveToPreviousEvent();
    if (moved) {
      final prev = programmeController.activeEvent;
      if (prev != null) {
        timerEngine.loadEvent(
          title: prev.title,
          durationSeconds: prev.durationSeconds,
        );
      }
    }
    notifyListeners();
    _syncToDisplay();
  }

  /// Skips current event and moves forward
  void skipEvent() {
    final skipped = programmeController.skipCurrentEvent();
    if (skipped) {
      final next = programmeController.activeEvent;
      if (next != null) {
        timerEngine.loadEvent(
          title: next.title,
          durationSeconds: next.durationSeconds,
        );
      }
    }
    notifyListeners();
    _syncToDisplay();
  }

  /// Stops service countdown and returns to idle
  void stopService() {
    timerEngine.reset();
    notifyListeners();
    _syncToDisplay();
  }

  /// Opens or brings up the congregation display
  Future<void> openDisplay() async {
    await windowManagerService.openCongregationDisplay(
      initialSnapshot: timerEngine.snapshot,
      displayConfig: _displayConfig,
    );
    notifyListeners();
  }

  /// Closes the congregation display
  Future<void> closeDisplay() async {
    await windowManagerService.closeCongregationDisplay();
    notifyListeners();
  }

  /// Toggles display fullscreen
  Future<void> toggleDisplayFullscreen() async {
    await windowManagerService.toggleFullscreen();
    notifyListeners();
  }

  /// Sets display fullscreen explicitly
  Future<void> setDisplayFullscreen(bool fullscreen) async {
    await windowManagerService.setFullscreen(fullscreen);
    notifyListeners();
  }

  /// Updates display settings and saves to local storage
  Future<void> updateDisplayConfig(DisplayConfig newConfig) async {
    _displayConfig = newConfig;
    _isAutoProgressionEnabled = newConfig.autoProgressNextEvent;
    audioService.setEnabled(newConfig.soundAlertEnabled);

    timerEngine.updateThresholds(
      warningSeconds: newConfig.warningThresholdSeconds,
      criticalSeconds: newConfig.criticalThresholdSeconds,
      chapelName: newConfig.chapelName,
    );

    await settingsRepository.saveDisplayConfig(newConfig);
    await windowManagerService.syncSnapshot(timerEngine.snapshot, _displayConfig);
    notifyListeners();
  }

  @override
  void dispose() {
    programmeController.removeListener(_onProgrammeChanged);
    timerEngine.dispose();
    super.dispose();
  }
}
