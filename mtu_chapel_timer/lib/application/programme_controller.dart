import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/repositories/programme_repository.dart';
import '../domain/models/chapel_event.dart';
import '../domain/models/chapel_programme.dart';
import '../domain/models/timer_state.dart';

/// Controller for managing the active chapel programme, activities, and notes.
class ProgrammeController extends ChangeNotifier {
  final ProgrammeRepository _repository;

  List<ChapelProgramme> _allProgrammes = [];
  ChapelProgramme? _activeProgramme;
  int _activeEventIndex = 0;

  Timer? _notesAutosaveDebounce;
  bool _isSavingNotes = false;

  ProgrammeController(this._repository);

  // Getters
  List<ChapelProgramme> get allProgrammes => _allProgrammes;
  ChapelProgramme? get activeProgramme => _activeProgramme;
  int get activeEventIndex => _activeEventIndex;
  bool get isSavingNotes => _isSavingNotes;

  ChapelEvent? get activeEvent {
    if (_activeProgramme == null || _activeProgramme!.events.isEmpty) {
      return null;
    }
    if (_activeEventIndex >= 0 && _activeEventIndex < _activeProgramme!.events.length) {
      return _activeProgramme!.events[_activeEventIndex];
    }
    return null;
  }

  /// Initial load from repository
  Future<void> initialize() async {
    _allProgrammes = await _repository.loadAllProgrammes();
    final lastActiveId = await _repository.loadActiveProgrammeId();

    if (lastActiveId != null && _allProgrammes.any((p) => p.id == lastActiveId)) {
      _activeProgramme = _allProgrammes.firstWhere((p) => p.id == lastActiveId);
    } else if (_allProgrammes.isNotEmpty) {
      _activeProgramme = _allProgrammes.first;
    }

    _activeEventIndex = 0;
    _updateActiveEventStatus();
    notifyListeners();
  }

  /// Selects a specific event by index
  void selectEventByIndex(int index) {
    if (_activeProgramme == null || _activeProgramme!.events.isEmpty) return;
    if (index < 0 || index >= _activeProgramme!.events.length) return;

    _activeEventIndex = index;
    _updateActiveEventStatus();
    notifyListeners();
  }

  /// Moves to next event in order
  bool moveToNextEvent() {
    if (_activeProgramme == null || _activeProgramme!.events.isEmpty) return false;
    if (_activeEventIndex < _activeProgramme!.events.length - 1) {
      // Mark current as completed if it was active
      final current = activeEvent;
      if (current != null && current.status.isActive) {
        _setEventStatus(current.id, EventStatus.completed);
      }

      _activeEventIndex++;
      _updateActiveEventStatus();
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Moves to previous event
  bool moveToPreviousEvent() {
    if (_activeProgramme == null || _activeProgramme!.events.isEmpty) return false;
    if (_activeEventIndex > 0) {
      _activeEventIndex--;
      _updateActiveEventStatus();
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Skips the current event and moves to next
  bool skipCurrentEvent() {
    final current = activeEvent;
    if (current != null) {
      _setEventStatus(current.id, EventStatus.skipped);
    }
    return moveToNextEvent();
  }

  /// Marks the current active event as completed
  void markCurrentCompleted() {
    final current = activeEvent;
    if (current != null) {
      _setEventStatus(current.id, EventStatus.completed);
      notifyListeners();
    }
  }

  /// Reorders events via drag-and-drop
  Future<void> reorderEvents(int oldIndex, int newIndex) async {
    if (_activeProgramme == null) return;

    final events = List<ChapelEvent>.from(_activeProgramme!.events);
    final item = events.removeAt(oldIndex);
    events.insert(newIndex, item);

    // Re-assign sequential orders
    final reordered = <ChapelEvent>[];
    for (int i = 0; i < events.length; i++) {
      reordered.add(events[i].copyWith(order: i));
    }

    _activeProgramme = _activeProgramme!.copyWith(events: reordered);
    _activeEventIndex = newIndex; // Keep tracking the moved item
    _syncProgrammeInList();
    notifyListeners();

    await _repository.saveProgramme(_activeProgramme!);
  }

  /// Adds a new activity to the programme
  Future<void> addEvent({
    required String title,
    String description = '',
    required int durationSeconds,
    String notes = '',
  }) async {
    if (_activeProgramme == null) return;

    final events = List<ChapelEvent>.from(_activeProgramme!.events);
    final newOrder = events.length;
    final newEvent = ChapelEvent(
      id: 'evt-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      durationSeconds: durationSeconds,
      notes: notes,
      order: newOrder,
      status: EventStatus.upcoming,
    );

    events.add(newEvent);
    _activeProgramme = _activeProgramme!.copyWith(events: events);
    _syncProgrammeInList();
    notifyListeners();

    await _repository.saveProgramme(_activeProgramme!);
  }

  /// Updates an existing activity
  Future<void> updateEvent(ChapelEvent updatedEvent) async {
    if (_activeProgramme == null) return;

    final events = List<ChapelEvent>.from(_activeProgramme!.events);
    final index = events.indexWhere((e) => e.id == updatedEvent.id);
    if (index >= 0) {
      events[index] = updatedEvent;
      _activeProgramme = _activeProgramme!.copyWith(events: events);
      _syncProgrammeInList();
      notifyListeners();
      await _repository.saveProgramme(_activeProgramme!);
    }
  }

  /// Deletes an activity. Allows deleting all activities down to an empty timeline.
  Future<void> deleteEvent(String eventId) async {
    if (_activeProgramme == null) return;
    final events = List<ChapelEvent>.from(_activeProgramme!.events);

    events.removeWhere((e) => e.id == eventId);

    // Reassign sequential orders
    final reindexed = <ChapelEvent>[];
    for (int i = 0; i < events.length; i++) {
      reindexed.add(events[i].copyWith(order: i));
    }

    if (reindexed.isEmpty) {
      _activeEventIndex = 0;
    } else if (_activeEventIndex >= reindexed.length) {
      _activeEventIndex = reindexed.length - 1;
    }

    _activeProgramme = _activeProgramme!.copyWith(events: reindexed);
    _updateActiveEventStatus();
    _syncProgrammeInList();
    notifyListeners();

    await _repository.saveProgramme(_activeProgramme!);
  }

  /// Removes all activities from the active programme timeline
  Future<void> clearAllEvents() async {
    if (_activeProgramme == null) return;
    _activeProgramme = _activeProgramme!.copyWith(events: []);
    _activeEventIndex = 0;
    _syncProgrammeInList();
    notifyListeners();

    await _repository.saveProgramme(_activeProgramme!);
  }

  /// Duplicates an activity
  Future<void> duplicateEvent(String eventId) async {
    if (_activeProgramme == null) return;
    final events = List<ChapelEvent>.from(_activeProgramme!.events);
    final index = events.indexWhere((e) => e.id == eventId);
    if (index >= 0) {
      final source = events[index];
      final duplicate = source.copyWith(
        id: 'evt-${DateTime.now().millisecondsSinceEpoch}',
        title: '${source.title} (Copy)',
        status: EventStatus.upcoming,
        order: index + 1,
      );

      events.insert(index + 1, duplicate);

      // Reindex
      final reindexed = <ChapelEvent>[];
      for (int i = 0; i < events.length; i++) {
        reindexed.add(events[i].copyWith(order: i));
      }

      _activeProgramme = _activeProgramme!.copyWith(events: reindexed);
      _syncProgrammeInList();
      notifyListeners();
      await _repository.saveProgramme(_activeProgramme!);
    }
  }

  /// Updates event notes with debounced autosave
  void updateEventNotes(String eventId, String newNotes) {
    if (_activeProgramme == null) return;
    final events = List<ChapelEvent>.from(_activeProgramme!.events);
    final index = events.indexWhere((e) => e.id == eventId);
    if (index >= 0) {
      events[index] = events[index].copyWith(notes: newNotes);
      _activeProgramme = _activeProgramme!.copyWith(events: events);
      _syncProgrammeInList();
      _triggerAutosave();
    }
  }

  /// Updates general service notes with debounced autosave
  void updateGeneralNotes(String newNotes) {
    if (_activeProgramme == null) return;
    _activeProgramme = _activeProgramme!.copyWith(generalNotes: newNotes);
    _syncProgrammeInList();
    _triggerAutosave();
  }

  void _triggerAutosave() {
    _notesAutosaveDebounce?.cancel();
    _isSavingNotes = true;
    notifyListeners();

    _notesAutosaveDebounce = Timer(const Duration(milliseconds: 600), () async {
      if (_activeProgramme != null) {
        await _repository.saveProgramme(_activeProgramme!);
      }
      _isSavingNotes = false;
      notifyListeners();
    });
  }

  /// Switches active programme
  Future<void> selectProgramme(String programmeId) async {
    final found = _allProgrammes.firstWhere(
      (p) => p.id == programmeId,
      orElse: () => _allProgrammes.first,
    );

    _activeProgramme = found;
    _activeEventIndex = 0;
    _updateActiveEventStatus();
    notifyListeners();

    await _repository.saveActiveProgrammeId(found.id);
  }

  /// Creates a new programme
  Future<void> createNewProgramme(String name, {bool isTemplate = false}) async {
    final now = DateTime.now();
    final newProg = ChapelProgramme(
      id: 'prog-${now.millisecondsSinceEpoch}',
      name: name,
      createdAt: now,
      updatedAt: now,
      isTemplate: isTemplate,
      events: [
        const ChapelEvent(
          id: 'evt-init',
          title: 'Opening Prayer',
          durationSeconds: 300,
          order: 0,
        ),
      ],
    );

    await _repository.saveProgramme(newProg);
    _allProgrammes = await _repository.loadAllProgrammes();
    await selectProgramme(newProg.id);
  }

  /// Duplicates current programme
  Future<void> duplicateCurrentProgramme({String? newName}) async {
    if (_activeProgramme == null) return;
    final duplicated = await _repository.duplicateProgramme(_activeProgramme!.id, newName: newName);
    _allProgrammes = await _repository.loadAllProgrammes();
    await selectProgramme(duplicated.id);
  }

  /// Deletes a specific programme by ID
  Future<void> deleteProgramme(String programmeId) async {
    await _repository.deleteProgramme(programmeId);
    _allProgrammes = await _repository.loadAllProgrammes();
    if (_activeProgramme?.id == programmeId) {
      _activeProgramme = _allProgrammes.isNotEmpty ? _allProgrammes.first : null;
      _activeEventIndex = 0;
      _updateActiveEventStatus();
    }
    notifyListeners();
  }

  /// Deletes current programme
  Future<void> deleteCurrentProgramme() async {
    if (_activeProgramme == null) return;
    await deleteProgramme(_activeProgramme!.id);
  }

  void _updateActiveEventStatus() {
    if (_activeProgramme == null || _activeProgramme!.events.isEmpty) return;

    final updated = _activeProgramme!.events.map((e) {
      if (e.order == _activeEventIndex) {
        return e.copyWith(status: EventStatus.active);
      } else if (e.order < _activeEventIndex) {
        return e.status == EventStatus.skipped
            ? e
            : e.copyWith(status: EventStatus.completed);
      } else {
        return e.copyWith(status: EventStatus.upcoming);
      }
    }).toList();

    _activeProgramme = _activeProgramme!.copyWith(events: updated);
    _syncProgrammeInList();
  }

  void _setEventStatus(String eventId, EventStatus newStatus) {
    if (_activeProgramme == null) return;
    final events = _activeProgramme!.events.map((e) {
      return e.id == eventId ? e.copyWith(status: newStatus) : e;
    }).toList();
    _activeProgramme = _activeProgramme!.copyWith(events: events);
    _syncProgrammeInList();
  }

  void _syncProgrammeInList() {
    if (_activeProgramme == null) return;
    final idx = _allProgrammes.indexWhere((p) => p.id == _activeProgramme!.id);
    if (idx >= 0) {
      _allProgrammes[idx] = _activeProgramme!;
    }
  }

  @override
  void dispose() {
    _notesAutosaveDebounce?.cancel();
    super.dispose();
  }
}
