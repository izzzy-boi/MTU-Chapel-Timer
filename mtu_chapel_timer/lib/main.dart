import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import 'application/programme_controller.dart';
import 'application/timer_controller.dart';
import 'application/window_manager_service.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_constants.dart';
import 'data/persistence/local_file_storage_service.dart';
import 'data/repositories/programme_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'domain/services/audio_service.dart';
import 'domain/services/timer_engine.dart';
import 'presentation/congregation/congregation_display_app.dart';
import 'presentation/operator/operator_dashboard_screen.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Branch 1: Secondary Native Window (Congregation Public Display)
  if (args.firstOrNull == AppConstants.multiWindowArgKey) {
    final windowId = args.length > 1 ? args[1] : '0';
    final argument = args.length > 2 && args[2].isNotEmpty
        ? jsonDecode(args[2]) as Map<String, dynamic>
        : <String, dynamic>{};

    runApp(CongregationDisplayApp(
      windowId: windowId,
      arguments: argument,
    ));
    return;
  }

  // Branch 2: Primary Native Window (Operator Dashboard)
  try {
    await windowManager.ensureInitialized();
    const windowOptions = WindowOptions(
      size: Size(
        AppConstants.defaultDashboardWidth,
        AppConstants.defaultDashboardHeight,
      ),
      minimumSize: Size(
        AppConstants.minDashboardWidth,
        AppConstants.minDashboardHeight,
      ),
      center: true,
      title: '${AppConstants.appName} — Operator Dashboard',
      titleBarStyle: TitleBarStyle.normal,
    );

    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  } catch (e) {
    debugPrint('WindowManager init note: $e');
  }

  // Initialize Data Persistence Layer
  final storageService = LocalFileStorageService();
  await storageService.init();

  final programmeRepository = ProgrammeRepository(storageService);
  final settingsRepository = SettingsRepository(storageService);

  // Initialize Application Services & Controllers
  final programmeController = ProgrammeController(programmeRepository);
  await programmeController.initialize();

  final windowManagerService = WindowManagerService();
  final audioService = AudioService();
  final timerEngine = TimerEngine();

  final timerController = TimerController(
    timerEngine: timerEngine,
    programmeController: programmeController,
    windowManagerService: windowManagerService,
    audioService: audioService,
    settingsRepository: settingsRepository,
  );
  await timerController.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: programmeController),
        ChangeNotifierProvider.value(value: timerController),
        ChangeNotifierProvider.value(value: windowManagerService),
      ],
      child: const ChapelTimerOperatorApp(),
    ),
  );
}

/// Root widget for the Operator Dashboard application
class ChapelTimerOperatorApp extends StatelessWidget {
  const ChapelTimerOperatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '${AppConstants.appName} — Operator Dashboard',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.darkBackground,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          surface: AppColors.darkSurface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkSurface,
          elevation: 0,
        ),
      ),
      home: Consumer3<TimerController, ProgrammeController, WindowManagerService>(
        builder: (context, timerCtrl, progCtrl, windowService, _) {
          return OperatorDashboardScreen(
            timerController: timerCtrl,
            programmeController: progCtrl,
            windowManagerService: windowService,
          );
        },
      ),
    );
  }
}
