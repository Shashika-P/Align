import 'package:align/core/clock.dart';
import 'package:align/core/protocol_engine.dart';
import 'package:align/core/session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('INV-1: the timed protocol is exactly 150 s of warm-up + hand-off', () {
    test('phase boundaries land on the second, not near it', () {
      final clock = FakeClock();
      final e = ProtocolEngine(clock: clock);

      expect(e.phase, Phase.mood);
      e.start(Mood.buzzing);
      expect(e.phase, Phase.grounding);

      clock.advance(const Duration(milliseconds: 59999));
      expect(e.phase, Phase.grounding, reason: 'still grounding at 0:59.999');

      clock.advance(const Duration(milliseconds: 1));
      expect(e.phase, Phase.activation, reason: 'activation at exactly 1:00');

      clock.advance(const Duration(milliseconds: 89999));
      expect(e.phase, Phase.activation, reason: 'still activation at 2:29.999');

      clock.advance(const Duration(milliseconds: 1));
      expect(e.phase, Phase.handoff, reason: 'hand-off at exactly 2:30');
    });

    test('total is 180 000 ms and elapsed never exceeds it', () {
      expect(ProtocolTiming.totalMs, 180000);
      final clock = FakeClock();
      final e = ProtocolEngine(clock: clock)..start(Mood.foggy);
      clock.advance(const Duration(minutes: 10));
      expect(e.elapsedMs, ProtocolTiming.totalMs);
      expect(e.remainingMs, 0);
      expect(e.phase, Phase.done);
    });

    test('phaseElapsedMs restarts at each boundary', () {
      final clock = FakeClock();
      final e = ProtocolEngine(clock: clock)..start(Mood.buzzing);

      clock.advance(const Duration(seconds: 30));
      expect(e.phaseElapsedMs, 30000);

      clock.advance(const Duration(seconds: 40)); // 1:10 total
      expect(e.phase, Phase.activation);
      expect(e.phaseElapsedMs, 10000);

      clock.advance(const Duration(seconds: 85)); // 2:35 total
      expect(e.phase, Phase.handoff);
      expect(e.phaseElapsedMs, 5000);
    });
  });

  test('seam opacity fades in and out but never leaves the screen blank', () {
    final clock = FakeClock();
    final e = ProtocolEngine(clock: clock)..start(Mood.buzzing);

    expect(e.seamOpacity, 0);
    clock.advance(const Duration(milliseconds: 400));
    expect(e.seamOpacity, closeTo(0.5, 0.001));
    clock.advance(const Duration(milliseconds: 400));
    expect(e.seamOpacity, 1);

    clock.advance(const Duration(milliseconds: 58800)); // 0:59.6
    expect(e.seamOpacity, closeTo(0.5, 0.01));
  });

  test('the closing-trial window opens 15 s before the phase ends', () {
    expect(
      ProtocolTiming.closingTrialStartMs,
      ProtocolTiming.activationEndMs - 15000,
    );
  });
}
