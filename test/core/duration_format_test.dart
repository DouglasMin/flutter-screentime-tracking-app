import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/core/format/duration_format.dart';

void main() {
  group('formatHm', () {
    test('zero', () => expect(formatHm(Duration.zero), '0m'));
    test('30 min', () => expect(formatHm(const Duration(minutes: 30)), '30m'));
    test(
      '1 hour',
      () => expect(formatHm(const Duration(hours: 1)), '1h 0m'),
    );
    test(
      '5h 23m',
      () =>
          expect(formatHm(const Duration(hours: 5, minutes: 23)), '5h 23m'),
    );
    test(
      'over a day keeps hours total',
      () => expect(
        formatHm(const Duration(hours: 25, minutes: 5)),
        '25h 5m',
      ),
    );
  });
}
