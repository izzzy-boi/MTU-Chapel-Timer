import 'dart:convert';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/models/display_config.dart';
import '../../domain/models/timer_snapshot.dart';
import 'congregation_display_screen.dart';

/// Standalone root application widget for the congregation sub-window.
class CongregationDisplayApp extends StatefulWidget {
  final String windowId;
  final Map<String, dynamic> arguments;

  const CongregationDisplayApp({
    super.key,
    required this.windowId,
    required this.arguments,
  });

  @override
  State<CongregationDisplayApp> createState() => _CongregationDisplayAppState();
}

class _CongregationDisplayAppState extends State<CongregationDisplayApp> {
  late TimerSnapshot _snapshot;
  late DisplayConfig _config;

  final WindowMethodChannel _channel = const WindowMethodChannel(
    AppConstants.methodChannelName,
    mode: ChannelMode.unidirectional,
  );

  @override
  void initState() {
    super.initState();
    _parseInitialArguments();
    _setupIpcHandler();
  }

  void _parseInitialArguments() {
    if (widget.arguments.containsKey('initialSnapshot')) {
      _snapshot = TimerSnapshot.fromJson(
        widget.arguments['initialSnapshot'] as Map<String, dynamic>,
      );
    } else {
      _snapshot = TimerSnapshot.initial();
    }

    if (widget.arguments.containsKey('displayConfig')) {
      _config = DisplayConfig.fromJson(
        widget.arguments['displayConfig'] as Map<String, dynamic>,
      );
    } else {
      _config = const DisplayConfig();
    }
  }

  Future<void> _setupIpcHandler() async {
    // 1. Listen on custom channel
    _channel.setMethodCallHandler(_handleIpcMethod);

    // 2. Also listen on window controller direct channel
    try {
      final currentWindow = await WindowController.fromCurrentEngine();
      currentWindow.setWindowMethodHandler(_handleIpcMethod);
    } catch (e) {
      debugPrint('WindowController direct handler note: $e');
    }
  }

  Future<dynamic> _handleIpcMethod(MethodCall call) async {
    if (call.method == AppConstants.methodSyncState) {
      final dynamic raw = call.arguments;
      final Map<String, dynamic> payload;
      if (raw is String) {
        payload = jsonDecode(raw) as Map<String, dynamic>;
      } else if (raw is Map) {
        payload = raw.cast<String, dynamic>();
      } else {
        return false;
      }

      if (mounted) {
        setState(() {
          _snapshot = TimerSnapshot.fromJson(payload['snapshot'] as Map<String, dynamic>);
          if (payload.containsKey('config')) {
            _config = DisplayConfig.fromJson(payload['config'] as Map<String, dynamic>);
          }
        });
      }
      return true;
    } else if (call.method == AppConstants.methodSetFullscreen) {
      final isFullscreen = call.arguments as bool? ?? false;
      try {
        await windowManager.setFullScreen(isFullscreen);
      } catch (_) {}
      return true;
    } else if (call.method == AppConstants.methodCloseDisplay) {
      try {
        await windowManager.close();
      } catch (_) {}
      return true;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '${_config.chapelName} — Congregation Display',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: CongregationDisplayScreen(
        snapshot: _snapshot,
        config: _config,
      ),
    );
  }
}
