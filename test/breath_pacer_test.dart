import 'package:align/core/session.dart';
import 'package:align/grounding/breath_pacer.dart';
import 'package:align/grounding/tap_scorer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('breath curve', () {
    test('buzzing is exhale-dominant at 6 breaths per minute', () {
      final p = BreathPacer(Mood.buzzing);
      expect(Mood.buzzing.inhaleMs, 4000);
      expect(Mood.buzzing.exhaleMs, 6000);
      expect(p.cycleMs, 10000);
      expect(p.cycleCount, 6, reason: '6 cycles in 60 s = 6 breaths/min');
      expect(
        Mood.buzzing.exhaleMs > Mood.buzzing.inhaleMs,
        isTrue,
        reason: 'lengthened exhale is the down-regulating half',
      );
    });

    test('foggy is even, not calming', () {
      expect(Mood.foggy.inhaleMs, Mood.foggy.exhaleMs);
    });

    test('starts and ends a cycle at zero, peaks at the turn', () {
      final p = BreathPacer(Mood.buzzing);
      expect(p.valueAt(0), closeTo(0, 1e-9));
      expect(p.valueAt(4000), closeTo(1, 1e-9));
      expect(p.valueAt(10000), closeTo(0, 1e-9));
    });

    test('rises monotonically through the inhale (no overshoot)', () {
      final p = BreathPacer(Mood.buzzing);
      var last = -1.0;
      for (var t = 0; t <= 4000; t += 50) {
        final v = p.valueAt(t);
        expect(v, greaterThanOrEqualTo(last - 1e-9));
        expect(v, lessThanOrEqualTo(1.0 + 1e-9), reason: 'never overshoots 1');
        last = v;
      }
    });

    test('falls monotonically through the exhale', () {
      final p = BreathPacer(Mood.buzzing);
      var last = 2.0;
      for (var t = 4000; t <= 10000; t += 50) {
        final v = p.valueAt(t);
        expect(v, lessThanOrEqualTo(last + 1e-9));
        expect(v, greaterThanOrEqualTo(-1e-9), reason: 'never undershoots 0');
        last = v;
      }
    });

    test('twelve tap targets, none past the end of the phase', () {
      final p = BreathPacer(Mood.buzzing);
      final targets = p.tapTargets();
      expect(targets.length, 12);
      expect(targets.every((t) => t <= ProtocolTiming.groundingMs), isTrue);
      expect(targets.first, 4000);
    });
  });

  group('tap scorer sets the Phase 2 entry point and nothing else', () {
    test('steady tracking earns span 4', () {
      final p = BreathPacer(Mood.buzzing);
      final s = TapScorer(p);
      for (final t in p.tapTargets()) {
        s.registerTap(t + 90); // consistently a touch late
      }
      expect(s.jitter, lessThan(100));
      expect(s.startingSpan(), 4);
    });

    test('a consistent offset is not treated as scattered', () {
      final p = BreathPacer(Mood.buzzing);
      final s = TapScorer(p);
      for (final t in p.tapTargets()) {
        s.registerTap(t - 300); // always early by the same amount
      }
      expect(s.startingSpan(), 4, reason: 'offset is fine; jitter is not');
    });

    test('scattered tapping starts gentler', () {
      final p = BreathPacer(Mood.buzzing);
      final s = TapScorer(p);
      final offsets = [-1400, 900, -1100, 1500, -800, 1300, -1600, 700];
      for (var i = 0; i < offsets.length; i++) {
        s.registerTap(p.tapTargets()[i] + offsets[i]);
      }
      expect(s.startingSpan(), 3);
    });

    test('barely participating starts gentlest, never harder', () {
      final p = BreathPacer(Mood.buzzing);
      final s = TapScorer(p)..registerTap(4000);
      expect(s.startingSpan(), 3);
    });
  });
}
