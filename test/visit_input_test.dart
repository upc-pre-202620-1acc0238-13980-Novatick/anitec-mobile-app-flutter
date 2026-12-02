import 'package:anitec_mobile_app_flutter/core/date_utils.dart';
import 'package:anitec_mobile_app_flutter/features/linking/domain/linking_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('local time uses UTC wire without losing the instant', () {
    final millis = visitLocalMillis('2099-01-02', '10:30')!;
    final day = VisitDay.current(now: millis);
    final wire = day.utc(millis);
    expect(Instants.parse(wire), millis);
    expect(wire.endsWith('Z'), isTrue);
    expect(day.contains(millis), isTrue);
  });

  test('invalid calendar dates and times are rejected', () {
    expect(visitLocalMillis('2026-02-30', '10:00'), isNull);
    expect(visitLocalMillis('2026-01-01', '24:00'), isNull);
    expect(visitLocalMillis('2026-01-01', '10:60'), isNull);
    expect(visitLocalMillis('2026-13-01', '10:00'), isNull);
  });

  test('midnight is converted to the same civil day', () {
    final millis = visitLocalMillis('2099-01-02', '00:00')!;
    final day = VisitDay.current(now: millis);
    expect(day.utc(millis), Instants.wire(millis));
    expect(day.contains(millis), isTrue);
  });

  test('missing context, reason length and future are enforced', () {
    final at = visitLocalMillis('2099-01-02', '10:30')!;
    expect(visitInputValid(owner: 'o', animal: 'a', reason: 'x' * 255, date: '2099-01-02', time: '10:30', now: 0), isTrue);
    expect(visitInputValid(owner: 'o', animal: 'a', reason: 'x' * 256, date: '2099-01-02', time: '10:30', now: 0), isFalse);
    expect(visitInputValid(owner: null, animal: 'a', reason: 'x', date: '2099-01-02', time: '10:30', now: 0), isFalse);
    expect(visitInputValid(owner: 'o', animal: 'a', reason: ' ', date: '2099-01-02', time: '10:30', now: 0), isFalse);
    expect(visitInputValid(owner: 'o', animal: 'a', reason: 'x', date: '2099-01-02', time: '10:30', now: at), isFalse);
  });
}
