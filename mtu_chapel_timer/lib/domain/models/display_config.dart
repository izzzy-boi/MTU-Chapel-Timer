import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

enum DisplayThemeMode {
  dark,
  light,
  custom;

  bool get isDark => this == DisplayThemeMode.dark;
  bool get isLight => this == DisplayThemeMode.light;
  bool get isCustom => this == DisplayThemeMode.custom;
}

/// Configuration settings for the public congregation display
class DisplayConfig {
  final DisplayThemeMode themeMode;
  final Color customBgColor;
  final Color customTextColor;
  final int warningThresholdSeconds;
  final int criticalThresholdSeconds;
  final bool showProgressBar;
  final bool showPausedIndicator;
  final bool soundAlertEnabled;
  final bool autoProgressNextEvent;
  final String chapelName;

  const DisplayConfig({
    this.themeMode = DisplayThemeMode.dark,
    this.customBgColor = const Color(0xFF0F172A),
    this.customTextColor = const Color(0xFFFFFFFF),
    this.warningThresholdSeconds = AppConstants.defaultWarningThresholdSeconds,
    this.criticalThresholdSeconds = AppConstants.defaultCriticalThresholdSeconds,
    this.showProgressBar = true,
    this.showPausedIndicator = true,
    this.soundAlertEnabled = true,
    this.autoProgressNextEvent = false,
    this.chapelName = AppConstants.defaultChapelName,
  });

  DisplayConfig copyWith({
    DisplayThemeMode? themeMode,
    Color? customBgColor,
    Color? customTextColor,
    int? warningThresholdSeconds,
    int? criticalThresholdSeconds,
    bool? showProgressBar,
    bool? showPausedIndicator,
    bool? soundAlertEnabled,
    bool? autoProgressNextEvent,
    String? chapelName,
  }) {
    return DisplayConfig(
      themeMode: themeMode ?? this.themeMode,
      customBgColor: customBgColor ?? this.customBgColor,
      customTextColor: customTextColor ?? this.customTextColor,
      warningThresholdSeconds: warningThresholdSeconds ?? this.warningThresholdSeconds,
      criticalThresholdSeconds: criticalThresholdSeconds ?? this.criticalThresholdSeconds,
      showProgressBar: showProgressBar ?? this.showProgressBar,
      showPausedIndicator: showPausedIndicator ?? this.showPausedIndicator,
      soundAlertEnabled: soundAlertEnabled ?? this.soundAlertEnabled,
      autoProgressNextEvent: autoProgressNextEvent ?? this.autoProgressNextEvent,
      chapelName: chapelName ?? this.chapelName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'customBgColor': customBgColor.toARGB32(),
      'customTextColor': customTextColor.toARGB32(),
      'warningThresholdSeconds': warningThresholdSeconds,
      'criticalThresholdSeconds': criticalThresholdSeconds,
      'showProgressBar': showProgressBar,
      'showPausedIndicator': showPausedIndicator,
      'soundAlertEnabled': soundAlertEnabled,
      'autoProgressNextEvent': autoProgressNextEvent,
      'chapelName': chapelName,
    };
  }

  factory DisplayConfig.fromJson(Map<String, dynamic> json) {
    return DisplayConfig(
      themeMode: DisplayThemeMode.values.firstWhere(
        (e) => e.name == json['themeMode'],
        orElse: () => DisplayThemeMode.dark,
      ),
      customBgColor: json['customBgColor'] != null
          ? Color(json['customBgColor'] as int)
          : const Color(0xFF0F172A),
      customTextColor: json['customTextColor'] != null
          ? Color(json['customTextColor'] as int)
          : const Color(0xFFFFFFFF),
      warningThresholdSeconds: json['warningThresholdSeconds'] as int? ?? AppConstants.defaultWarningThresholdSeconds,
      criticalThresholdSeconds: json['criticalThresholdSeconds'] as int? ?? AppConstants.defaultCriticalThresholdSeconds,
      showProgressBar: json['showProgressBar'] as bool? ?? true,
      showPausedIndicator: json['showPausedIndicator'] as bool? ?? true,
      soundAlertEnabled: json['soundAlertEnabled'] as bool? ?? true,
      autoProgressNextEvent: json['autoProgressNextEvent'] as bool? ?? false,
      chapelName: json['chapelName'] as String? ?? AppConstants.defaultChapelName,
    );
  }
}
