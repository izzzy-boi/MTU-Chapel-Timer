/// High-precision time formatting and duration parsing utilities.
class TimeFormatter {
  /// Formats seconds into HH:mm:ss standard display format (e.g. 00:35:00, 00:00:10)
  static String formatSecondsToHms(int totalSeconds) {
    if (totalSeconds < 0) totalSeconds = 0;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    final hStr = hours.toString().padLeft(2, '0');
    final mStr = minutes.toString().padLeft(2, '0');
    final sStr = seconds.toString().padLeft(2, '0');

    return '$hStr:$mStr:$sStr';
  }

  /// Formats duration into a clean human readable string (e.g., "5 mins", "1 hr 15 mins")
  static String formatHumanReadable(int totalSeconds) {
    if (totalSeconds <= 0) return '0 min';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    final parts = <String>[];
    if (hours > 0) parts.add('$hours hr${hours > 1 ? 's' : ''}');
    if (minutes > 0) parts.add('$minutes min${minutes > 1 ? 's' : ''}');
    if (seconds > 0 && hours == 0) parts.add('$seconds sec${seconds > 1 ? 's' : ''}');

    if (parts.isEmpty) return '0 min';
    return parts.join(' ');
  }

  /// Parses seconds from hours, minutes, seconds components
  static int componentsToSeconds({int hours = 0, int minutes = 0, int seconds = 0}) {
    return (hours * 3600) + (minutes * 60) + seconds;
  }

  /// Parses a string into seconds, supporting:
  /// - "HH:mm:ss" (e.g. "01:30:00" -> 5400)
  /// - "mm:ss" (e.g. "05:00" -> 300)
  /// - Natural tokens (e.g. "1h 15m 30s", "30m", "45s")
  /// - Plain integer minutes or seconds
  static int? parseToSeconds(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    // Check HH:mm:ss or mm:ss
    if (trimmed.contains(':')) {
      final parts = trimmed.split(':');
      if (parts.length == 3) {
        final h = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final s = int.tryParse(parts[2]);
        if (h != null && m != null && s != null && h >= 0 && m >= 0 && s >= 0 && m < 60 && s < 60) {
          return componentsToSeconds(hours: h, minutes: m, seconds: s);
        }
      } else if (parts.length == 2) {
        final m = int.tryParse(parts[0]);
        final s = int.tryParse(parts[1]);
        if (m != null && s != null && m >= 0 && s >= 0 && s < 60) {
          return componentsToSeconds(minutes: m, seconds: s);
        }
      }
      return null;
    }

    // Check natural tokens (e.g., "1h 30m", "5m", "10s")
    final hasLetter = RegExp(r'[hms]', caseSensitive: false).hasMatch(trimmed);
    if (hasLetter) {
      int total = 0;
      final hourMatch = RegExp(r'(\d+)\s*h', caseSensitive: false).firstMatch(trimmed);
      final minMatch = RegExp(r'(\d+)\s*m', caseSensitive: false).firstMatch(trimmed);
      final secMatch = RegExp(r'(\d+)\s*s', caseSensitive: false).firstMatch(trimmed);

      if (hourMatch != null) total += int.parse(hourMatch.group(1)!) * 3600;
      if (minMatch != null) total += int.parse(minMatch.group(1)!) * 60;
      if (secMatch != null) total += int.parse(secMatch.group(1)!);

      if (hourMatch == null && minMatch == null && secMatch == null) {
        return null;
      }
      return total;
    }

    // Default: plain integer treated as minutes if <= 180, otherwise as seconds
    final plainInt = int.tryParse(trimmed);
    if (plainInt != null && plainInt >= 0) {
      // If integer is reasonably small (e.g. 5, 10, 30), treat as minutes
      return plainInt * 60;
    }

    return null;
  }
}
