import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtu_chapel_timer/application/programme_controller.dart';
import 'package:mtu_chapel_timer/application/timer_controller.dart';
import 'package:mtu_chapel_timer/application/window_manager_service.dart';
import 'package:mtu_chapel_timer/data/persistence/local_file_storage_service.dart';
import 'package:mtu_chapel_timer/data/repositories/programme_repository.dart';
import 'package:mtu_chapel_timer/data/repositories/settings_repository.dart';
import 'package:mtu_chapel_timer/domain/services/audio_service.dart';
import 'package:mtu_chapel_timer/domain/services/timer_engine.dart';
import 'package:mtu_chapel_timer/presentation/operator/operator_dashboard_screen.dart';
import 'package:provider/provider.dart';

void main() {
  group('Full Application Operator Dashboard Smoke Tests', () {
    late Directory tempDir;
    late ProgrammeController programmeController;
    late TimerController timerController;
    late WindowManagerService windowService;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('full_app_test_');
      final storage = LocalFileStorageService(
        explicitFile: File('${tempDir.path}/app_data.json'),
      );
      await storage.init();

      final progRepo = ProgrammeRepository(storage);
      final settingsRepo = SettingsRepository(storage);

      programmeController = ProgrammeController(progRepo);
      await programmeController.initialize();

      windowService = WindowManagerService();

      timerController = TimerController(
        timerEngine: TimerEngine(),
        programmeController: programmeController,
        windowManagerService: windowService,
        audioService: AudioService(),
        settingsRepository: settingsRepo,
      );
      await timerController.initialize();
    });

    tearDown(() async {
      timerController.dispose();
      programmeController.dispose();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    testWidgets('Renders full operator dashboard and navigation', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: programmeController),
            ChangeNotifierProvider.value(value: timerController),
            ChangeNotifierProvider.value(value: windowService),
          ],
          child: MaterialApp(
            home: OperatorDashboardScreen(
              timerController: timerController,
              programmeController: programmeController,
              windowManagerService: windowService,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Sidebar
      expect(find.text('Chapel Timer'), findsWidgets);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Programmes'), findsOneWidget);
      expect(find.text('Display & Settings'), findsOneWidget);

      // Verify Header
      expect(find.text('Sunday Chapel Service'), findsOneWidget);

      // Verify Hero Timer
      expect(find.text('00:05:00'), findsOneWidget);
      expect(find.text('START TIMER'), findsOneWidget);

      // Verify Timeline
      expect(find.text('Service Timeline'), findsOneWidget);
      expect(find.text('Opening Prayer'), findsWidgets);

      // Verify Notes Panel
      expect(find.text('Activity Notes'), findsOneWidget);
      expect(find.text('General Service Notes'), findsOneWidget);
    });

    testWidgets('Autosaves notes when typed into the notes panel', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: programmeController),
            ChangeNotifierProvider.value(value: timerController),
            ChangeNotifierProvider.value(value: windowService),
          ],
          child: MaterialApp(
            home: OperatorDashboardScreen(
              timerController: timerController,
              programmeController: programmeController,
              windowManagerService: windowService,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final notesField = find.byType(TextField).first;
      await tester.enterText(notesField, 'Pastor John will handle opening remarks.');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(programmeController.activeEvent?.notes, 'Pastor John will handle opening remarks.');
    });
  });
}
