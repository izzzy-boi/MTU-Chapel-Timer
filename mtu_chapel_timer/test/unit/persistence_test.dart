import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtu_chapel_timer/application/programme_controller.dart';
import 'package:mtu_chapel_timer/data/persistence/local_file_storage_service.dart';
import 'package:mtu_chapel_timer/data/repositories/programme_repository.dart';
import 'package:mtu_chapel_timer/data/repositories/settings_repository.dart';
import 'package:mtu_chapel_timer/domain/models/chapel_event.dart';
import 'package:mtu_chapel_timer/domain/models/chapel_programme.dart';
import 'package:mtu_chapel_timer/domain/models/display_config.dart';

void main() {
  group('Data Persistence and Repository Tests', () {
    late Directory tempDir;
    late File testFile;
    late LocalFileStorageService storage;
    late ProgrammeRepository programmeRepo;
    late SettingsRepository settingsRepo;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('chapel_timer_test_');
      testFile = File('${tempDir.path}/test_chapel_data.json');
      storage = LocalFileStorageService(explicitFile: testFile);
      await storage.init();
      programmeRepo = ProgrammeRepository(storage);
      settingsRepo = SettingsRepository(storage);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('Loads default seeded programme when file is empty', () async {
      final programmes = await programmeRepo.loadAllProgrammes();
      expect(programmes.length, 1);
      expect(programmes.first.name, 'Sunday Chapel Service');
      expect(programmes.first.events.length, 8);
    });

    test('Saves and retrieves new programme with custom activities', () async {
      final newProg = ChapelProgramme(
        id: 'prog-custom',
        name: 'Youth Vigils',
        events: const [
          ChapelEvent(
            id: 'evt-1',
            title: 'Worship Session',
            durationSeconds: 1800,
            order: 0,
          ),
        ],
      );

      await programmeRepo.saveProgramme(newProg);

      final reloaded = await programmeRepo.loadAllProgrammes();
      expect(reloaded.any((p) => p.id == 'prog-custom'), isTrue);

      final found = reloaded.firstWhere((p) => p.id == 'prog-custom');
      expect(found.name, 'Youth Vigils');
      expect(found.events.first.title, 'Worship Session');
    });

    test('Duplicates programme correctly', () async {
      final duplicated = await programmeRepo.duplicateProgramme(
        'default-sunday-service',
        newName: 'Sunday Second Service',
      );

      expect(duplicated.name, 'Sunday Second Service');
      expect(duplicated.id, isNot('default-sunday-service'));
      expect(duplicated.events.length, 8);
    });

    test('Saves and loads DisplayConfig', () async {
      const config = DisplayConfig(
        chapelName: 'Redeemer Chapel',
        warningThresholdSeconds: 180,
      );

      await settingsRepo.saveDisplayConfig(config);
      final loaded = await settingsRepo.loadDisplayConfig();

      expect(loaded.chapelName, 'Redeemer Chapel');
      expect(loaded.warningThresholdSeconds, 180);
    });

    test('Handles corrupted data gracefully by quarantining and returning default', () async {
      // Overwrite file with invalid corrupted JSON string
      await testFile.writeAsString('{{{ INVALID JSON CORRUPTED DATA !!!');

      final programmes = await programmeRepo.loadAllProgrammes();
      // Should not crash, should quarantine corrupted file and seed fresh default!
      expect(programmes.isNotEmpty, isTrue);
      expect(programmes.first.name, 'Sunday Chapel Service');
    });

    test('Allows deleting every single activity down to 0', () async {
      final controller = ProgrammeController(programmeRepo);
      await controller.initialize();

      expect(controller.activeProgramme?.events.length, 8);

      // Delete all events one by one
      final ids = controller.activeProgramme!.events.map((e) => e.id).toList();
      for (final id in ids) {
        await controller.deleteEvent(id);
      }

      // Must be allowed to have 0 events remaining
      expect(controller.activeProgramme?.events.isEmpty, isTrue);
      expect(controller.activeEvent, isNull);
    });

    test('clearAllEvents empties timeline in one operation', () async {
      final controller = ProgrammeController(programmeRepo);
      await controller.initialize();
      expect(controller.activeProgramme?.events.isNotEmpty, isTrue);

      await controller.clearAllEvents();
      expect(controller.activeProgramme?.events.isEmpty, isTrue);
      expect(controller.activeEvent, isNull);
    });
  });
}
