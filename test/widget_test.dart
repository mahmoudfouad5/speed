import 'package:flutter_test/flutter_test.dart';
import 'package:speed/core/extensions/duration_extension.dart';
import 'package:speed/core/utils/formatters.dart';

void main() {
  test('formatters expose dashboard friendly values', () {
    expect(Formatters.speed(88.6), '89');
    expect(Formatters.averageSpeed(53.27), '53.3');
    expect(Formatters.distance(0.42), '420 m');
    expect(Formatters.distance(3.14159), '3.14 km');
    expect(
      const Duration(hours: 1, minutes: 2, seconds: 3).toClock(),
      '01:02:03',
    );
  });
}
