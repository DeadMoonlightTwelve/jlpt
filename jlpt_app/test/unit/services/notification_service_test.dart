import 'package:flutter_test/flutter_test.dart';
import 'package:jlpt_app/services/notification_service.dart';

void main() {
  group('NotificationService', () {

    group('parseTimeOfDay', () {
      test('should parse "09:00" correctly', () {
        final time = NotificationService.parseTimeOfDay('09:00');

        expect(time.hour, 9);
        expect(time.minute, 0);
      });

      test('should parse "21:30" correctly', () {
        final time = NotificationService.parseTimeOfDay('21:30');

        expect(time.hour, 21);
        expect(time.minute, 30);
      });

      test('should throw for invalid format', () {
        expect(
          () => NotificationService.parseTimeOfDay('invalid'),
          throwsA(isA<FormatException>()),
        );
      });
    });

    group('formatTimeOfDay', () {
      test('should format single digit hour with padding', () {
        final formatted = NotificationService.formatTimeOfDay(hour: 9, minute: 0);

        expect(formatted, '09:00');
      });

      test('should format double digit hour and minute', () {
        final formatted = NotificationService.formatTimeOfDay(hour: 21, minute: 30);

        expect(formatted, '21:30');
      });
    });

    group('default settings', () {
      test('default notification time should be 20:00', () {
        expect(NotificationService.defaultTime, '20:00');
      });

      test('default notification enabled should be true', () {
        expect(NotificationService.defaultEnabled, isTrue);
      });
    });

    group('encodeTimesList', () {
      test('should join times with comma', () {
        final encoded =
            NotificationService.encodeTimesList(['08:00', '12:00', '20:00']);

        expect(encoded, '08:00,12:00,20:00');
      });

      test('should encode single time without comma', () {
        final encoded = NotificationService.encodeTimesList(['20:00']);

        expect(encoded, '20:00');
      });

      test('should encode empty list as empty string', () {
        final encoded = NotificationService.encodeTimesList([]);

        expect(encoded, '');
      });
    });

    group('decodeTimesList', () {
      test('should split comma-separated times', () {
        final times =
            NotificationService.decodeTimesList('08:00,12:00,20:00');

        expect(times, ['08:00', '12:00', '20:00']);
      });

      test('should decode single time', () {
        final times = NotificationService.decodeTimesList('20:00');

        expect(times, ['20:00']);
      });

      test('should return empty list for empty string', () {
        final times = NotificationService.decodeTimesList('');

        expect(times, isEmpty);
      });
    });
  });
}
