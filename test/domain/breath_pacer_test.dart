import 'package:align/domain/breath_pacer.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pace behind the optional breathing offer (FR-OPN-05). It only draws a
/// curve to follow; nothing is measured from the person (no scoring, no taps).
void main() {
  const p = BreathPacer();

  test('a slow pace: 4 s in, 6 s out, about 6 breaths a minute', () {
    expect(BreathPacer.inhaleMs, 4000);
    expect(BreathPacer.exhaleMs, 6000);
    expect(p.cycleMs, 10000);
    expect(60000 ~/ p.cycleMs, 6);
  });

  test('starts and ends a cycle at zero, peaks at the turn', () {
    expect(p.valueAt(0), closeTo(0, 1e-9));
    expect(p.valueAt(4000), closeTo(1, 1e-9));
    expect(p.valueAt(10000), closeTo(0, 1e-9));
  });

  test('rises monotonically through the inhale, never past 1', () {
    var last = -1.0;
    for (var t = 0; t <= 4000; t += 50) {
      final v = p.valueAt(t);
      expect(v, greaterThanOrEqualTo(last - 1e-9));
      expect(v, lessThanOrEqualTo(1.0 + 1e-9));
      last = v;
    }
  });

  test('falls monotonically through the exhale, never below 0', () {
    var last = 2.0;
    for (var t = 4000; t <= 10000; t += 50) {
      final v = p.valueAt(t);
      expect(v, lessThanOrEqualTo(last + 1e-9));
      expect(v, greaterThanOrEqualTo(-1e-9));
      last = v;
    }
  });

  test('repeats every cycle and tells in from out', () {
    expect(p.valueAt(12500), closeTo(p.valueAt(2500), 1e-9));
    expect(p.isInhaling(1000), isTrue);
    expect(p.isInhaling(5000), isFalse);
    expect(p.isInhaling(10500), isTrue);
  });

  test('phases count the turns: in, out, in, out', () {
    expect(p.phaseIndexAt(0), 0);
    expect(p.phaseIndexAt(3999), 0);
    expect(p.phaseIndexAt(4000), 1);
    expect(p.phaseIndexAt(9999), 1);
    expect(p.phaseIndexAt(10000), 2);
    expect(p.phaseIndexAt(14000), 3);
    expect(p.phaseIndexAt(-5), 0);
    expect(BreathPacer.isInhalePhase(0), isTrue);
    expect(BreathPacer.isInhalePhase(1), isFalse);
    expect(BreathPacer.isInhalePhase(2), isTrue);
  });

  test('a negative time is the start', () {
    expect(p.valueAt(-5), 0);
  });
}
