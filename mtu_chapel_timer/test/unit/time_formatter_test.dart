import 'package:flutter_test/flutter_test.dart';
import 'package:mtu_chapel_timer/core/utils/time_formatter.dart';

void main() {
  group('TimeFormatter Tests', () {
    test('formatSecondsToHms formats properly', () {
      expect(TimeFormatter.formatSecondsToHms(0), '00:00:00');
      expect(TimeFormatter.formatSecondsToHms(10), '00:00:10');
      expect(TimeFormatter.formatSecondsToHms(330), '00:05:30');
      expect(TimeFormatter.formatSecondsToHms(2100), '00:35:00');
      expect(TimeFormatter.formatSecondsToHms(3665), '01:01:05');
      expect(TimeFormatter.formatSecondsToHms(-5), '00:00:00'); // Negative safe guard
    });

    test('formatHumanReadable formats appropriately', () {
      expect(TimeFormatter.formatHumanReadable(0), '0 min');
      expect(TimeFormatter.formatHumanReadable(300), '5 mins');
      expect(TimeFormatter.formatHumanReadable(3600), '1 hr');
      expect(TimeFormatter.formatHumanReadable(5400), '1 hr 30 mins');
      expect(TimeFormatter.formatHumanReadable(45), '45 secs');
    });

    test('componentsToSeconds converts H:M:S to seconds correctly', () {
      expect(TimeFormatter.componentsToSeconds(hours: 1, minutes: 30, seconds: 15), 5415);
      expect(TimeFormatter.componentsToSeconds(minutes: 5), 300);
      expect(TimeFormatter.componentsToSeconds(seconds: 45), 45);
    });

    test('parseToSeconds parses varied user inputs', () {
      expect(TimeFormatter.parseToSeconds('00:05:00'), 300);
      expect(TimeFormatter.parseToSeconds('05:30'), 330);
      expect(TimeFormatter.parseToSeconds('1h 15m 30s'), 4530);
      expect(TimeFormatter.parseToSeconds('35m'), 2100);
      expect(TimeFormatter.parseToSeconds('45s'), 45);
      expect(TimeFormatter.parseToSeconds('10'), 600); // 10 minutes default
      expect(TimeFormatter.parseToSeconds('invalid_text'), null);
      expect(TimeFormatter.parseToSeconds(''), null);
    });
  });
}
