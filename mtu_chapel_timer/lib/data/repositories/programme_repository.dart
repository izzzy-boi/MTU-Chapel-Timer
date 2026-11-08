import '../persistence/storage_service.dart';
import '../../domain/models/chapel_programme.dart';

/// Repository for managing Chapel Service programmes and templates.
class ProgrammeRepository {
  final StorageService _storageService;

  ProgrammeRepository(this._storageService);

  /// Loads all saved programmes. If storage is empty, seeds with the default Sunday service programme.
  Future<List<ChapelProgramme>> loadAllProgrammes() async {
    final data = await _storageService.readData();
    if (data == null || !data.containsKey('programmes')) {
      final defaultProgramme = ChapelProgramme.createDefault();
      await saveProgrammes([defaultProgramme], activeId: defaultProgramme.id);
      return [defaultProgramme];
    }

    final rawList = data['programmes'] as List<dynamic>? ?? [];
    if (rawList.isEmpty) {
      final defaultProgramme = ChapelProgramme.createDefault();
      await saveProgrammes([defaultProgramme], activeId: defaultProgramme.id);
      return [defaultProgramme];
    }

    return rawList
        .map((e) => ChapelProgramme.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Loads the ID of the last active programme
  Future<String?> loadActiveProgrammeId() async {
    final data = await _storageService.readData();
    return data?['activeProgrammeId'] as String?;
  }

  /// Saves the active programme ID
  Future<void> saveActiveProgrammeId(String programmeId) async {
    final existingData = await _storageService.readData() ?? {};
    final updatedData = {
      ...existingData,
      'activeProgrammeId': programmeId,
    };
    await _storageService.writeData(updatedData);
  }

  /// Saves the full list of programmes
  Future<void> saveProgrammes(List<ChapelProgramme> programmes, {String? activeId}) async {
    final existingData = await _storageService.readData() ?? {};
    final updatedData = <String, dynamic>{
      ...existingData,
      'programmes': programmes.map((p) => p.toJson()).toList(),
    };
    if (activeId != null) {
      updatedData['activeProgrammeId'] = activeId;
    }
    await _storageService.writeData(updatedData);
  }

  /// Saves or updates an individual programme
  Future<void> saveProgramme(ChapelProgramme programme) async {
    final list = await loadAllProgrammes();
    final index = list.indexWhere((p) => p.id == programme.id);

    final updated = List<ChapelProgramme>.from(list);
    if (index >= 0) {
      updated[index] = programme;
    } else {
      updated.add(programme);
    }

    await saveProgrammes(updated, activeId: programme.id);
  }

  /// Deletes a programme by ID
  Future<void> deleteProgramme(String programmeId) async {
    final list = await loadAllProgrammes();
    final updated = list.where((p) => p.id != programmeId).toList();

    // Prevent completely empty repository: reseed if user deleted last one
    if (updated.isEmpty) {
      final defaultProg = ChapelProgramme.createDefault();
      await saveProgrammes([defaultProg], activeId: defaultProg.id);
      return;
    }

    await saveProgrammes(updated);
  }

  /// Duplicates a programme with a unique ID and new name
  Future<ChapelProgramme> duplicateProgramme(String programmeId, {String? newName}) async {
    final list = await loadAllProgrammes();
    final source = list.firstWhere(
      (p) => p.id == programmeId,
      orElse: () => list.first,
    );

    final now = DateTime.now();
    final duplicated = source.copyWith(
      id: 'prog-${now.millisecondsSinceEpoch}',
      name: newName ?? '${source.name} (Copy)',
      createdAt: now,
      updatedAt: now,
      isTemplate: false,
      events: source.events
          .map((e) => e.copyWith(
                id: 'evt-${DateTime.now().microsecondsSinceEpoch}-${e.order}',
              ))
          .toList(),
    );

    await saveProgramme(duplicated);
    return duplicated;
  }
}
