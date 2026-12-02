import 'package:anitec_mobile_app_flutter/features/livestock/presentation/observation_screens.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('civil date does not shift with the device zone', () {
    expect(formatObservationDate('2026-11-10', 'es'), '10 nov 2026');
    expect(formatObservationDate('2026-11-10', 'en'), 'Nov 10, 2026');
    expect(formatObservationDate('invalid', 'en'), 'invalid');
  });
}
