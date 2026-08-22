import 'dart:math';

import 'package:align/drills/cyclic_sigh.dart';
import 'package:align/drills/lights_out.dart';
import 'package:align/drills/occlusion.dart';
import 'package:align/drills/pursuit_head.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('lights out — the F1 start', () {
    test('the gap cannot be timed', () {
      final e = LightsOutEngine(random: Random(1));
      final holds = <int>{};
      for (var i = 0; i < 200; i++) {
        final out = e.startTrial();
        final hold = out - (e.armingMs + e.lightCount * e.lightIntervalMs);
        expect(hold, greaterThanOrEqualTo(200));
        expect(hold, lessThanOrEqualTo(3000));
        holds.add(hold);
      }
      expect(
        holds.length,
        greaterThan(100),
        reason: 'a predictable gap is a rhythm, and timing it is not reacting',
      );
    });

    test('lights come on one at a time and all go out together', () {
      final e = LightsOutEngine(random: Random(2));
      final out = e.startTrial();
      expect(e.litCount(0), 0);
      expect(e.litCount(e.armingMs), 1);
      expect(e.litCount(e.armingMs + e.lightIntervalMs * 4), 5);
      expect(e.litCount(out), 0);
      expect(e.isOut(out - 1), isFalse);
      expect(e.isOut(out), isTrue);
    });

    test('a tap before the lights go out is not a reaction', () {
      final e = LightsOutEngine(random: Random(3));
      final out = e.startTrial();
      final r = e.registerTap(out - 50);
      expect(r.verdict, LightsVerdict.early);
      expect(r.counts, isFalse);
    });

    test('under 100 ms is a guess — the F1 jump-start threshold', () {
      final e = LightsOutEngine(random: Random(4));
      final out = e.startTrial();
      expect(e.registerTap(out + 60).verdict, LightsVerdict.guess);
    });

    test('a real response is measured from lights-out', () {
      final e = LightsOutEngine(random: Random(5));
      final out = e.startTrial();
      final r = e.registerTap(out + 214);
      expect(r.verdict, LightsVerdict.responded);
      expect(r.reactionMs, 214);
    });

    test('only the first tap of a trial counts', () {
      final e = LightsOutEngine(random: Random(6));
      final out = e.startTrial();
      e.registerTap(out + 200);
      expect(e.registerTap(out + 260).verdict, LightsVerdict.early);
    });

    test('INV-6: with no personal history there is nothing to compare to', () {
      expect(LightsOutEngine.beatOwnMedian(210, null), isNull);
      expect(LightsOutEngine.beatOwnMedian(210, 250), isTrue);
      expect(LightsOutEngine.beatOwnMedian(280, 250), isFalse);
    });
  });

  group('occlusion — the cricket drill', () {
    test('the ball starts at release and finishes on the arrival line', () {
      final e = OcclusionEngine(random: Random(11));
      final t = e.next(3);
      expect(t.positionAt(0).y, closeTo(0, 1e-9));
      expect(t.positionAt(t.flightMs).y, closeTo(1, 1e-9));
      expect(t.positionAt(t.flightMs).x, closeTo(t.arriveX, 1e-9));
    });

    test('the ball only ever travels toward the batter', () {
      final e = OcclusionEngine(random: Random(12));
      for (var level = 1; level <= 7; level++) {
        final t = e.next(level);
        var last = -1.0;
        for (var ms = 0; ms <= t.flightMs; ms += 20) {
          final y = t.positionAt(ms).y;
          expect(y, greaterThanOrEqualTo(last - 1e-9));
          last = y;
        }
      }
    });

    test('it goes dark before the arrival line, always', () {
      final e = OcclusionEngine(random: Random(13));
      for (var level = 1; level <= 7; level++) {
        final t = e.next(level);
        expect(t.visibleMs, lessThan(t.flightMs));
        expect(t.isVisible(t.visibleMs), isTrue);
        expect(t.isVisible(t.visibleMs + 1), isFalse);
      }
    });

    test('higher levels hide the ball before it pitches', () {
      final e = OcclusionEngine(random: Random(14));
      expect(e.next(1).occludesBeforeBounce, isFalse);
      expect(
        e.next(7).occludesBeforeBounce,
        isTrue,
        reason: 'this is the point where tracking stops and predicting starts',
      );
    });

    test('flight shortens and the occluder grows with level', () {
      final e = OcclusionEngine(random: Random(15));
      expect(e.flightMsFor(7), lessThan(e.flightMsFor(1)));
      expect(e.visibleFractionFor(7), lessThan(e.visibleFractionFor(1)));
      expect(e.visibleFractionFor(7), greaterThan(0.2));
    });

    test('a perfect read is a hit, and the band is generous on purpose', () {
      final e = OcclusionEngine(random: Random(16));
      final t = e.next(3);
      expect(e.judge(t, t.flightMs, t.arriveX).correct, isTrue);
      expect(e.judge(t, t.flightMs + 110, t.arriveX).correct, isTrue);
      expect(e.judge(t, t.flightMs + 400, t.arriveX).correct, isFalse);
    });

    test('a near miss reports the half that was right', () {
      final e = OcclusionEngine(random: Random(17));
      final t = e.next(3);
      // Deliberately the far side of the pitch, whichever side that is.
      final farSide = t.arriveX < 0.5 ? 0.97 : 0.03;
      final wrongLine = e.judge(t, t.flightMs, farSide);
      expect(wrongLine.timingOk, isTrue);
      expect(wrongLine.correct, isFalse);
    });

    test('a ball that does not pitch travels straight through', () {
      final e = OcclusionEngine(random: Random(18), hasBounce: false);
      final t = e.next(4);
      expect(t.hasBounce, isFalse);
      expect(t.occludesBeforeBounce, isFalse);
    });
  });

  group('cyclic sighing', () {
    const s = CyclicSigh();

    test('two inhales then a long exhale', () {
      expect(s.phaseAt(0), SighPhase.firstInhale);
      expect(s.phaseAt(1700), SighPhase.secondInhale);
      expect(s.phaseAt(2500), SighPhase.exhale);
      expect(
        s.exhaleMs,
        greaterThan(s.firstInhaleMs + s.secondInhaleMs),
        reason: 'the extended exhale is the half that does the work',
      );
    });

    test('the second inhale is a small step onto an almost-full breath', () {
      final beforeStep = s.fullnessAt(s.firstInhaleMs - 1);
      final atTop = s.fullnessAt(s.firstInhaleMs + s.secondInhaleMs - 1);
      expect(beforeStep, greaterThan(0.7));
      expect(atTop, greaterThan(beforeStep));
      expect(atTop, closeTo(1.0, 0.02));
    });

    test('fullness stays inside its bounds all cycle', () {
      for (var t = 0; t < s.cycleMs * 3; t += 25) {
        final v = s.fullnessAt(t);
        expect(v, greaterThanOrEqualTo(-1e-9));
        expect(v, lessThanOrEqualTo(1 + 1e-9));
      }
    });

    test('seven cycles fit the reset slot', () {
      expect(s.cyclesIn(70000), greaterThanOrEqualTo(7));
    });
  });

  group('the reset signal offers a door, never a diagnosis', () {
    test('one signal is noise', () {
      const only = ResetSignal(breathJitterMs: 900);
      expect(only.shouldOfferReset, isFalse);
    });

    test('two agreeing signals earn the offer', () {
      const two = ResetSignal(breathJitterMs: 900, reactionCv: 0.4);
      expect(two.shouldOfferReset, isTrue);
    });

    test('saying so yourself is enough on its own', () {
      const said = ResetSignal(selfReported: true);
      expect(said.shouldOfferReset, isTrue);
    });

    test('a calm session is left alone', () {
      const calm = ResetSignal(
        breathJitterMs: 220,
        reactionCv: 0.09,
        prematureCount: 0,
      );
      expect(calm.shouldOfferReset, isFalse);
    });
  });

  group('head coupling', () {
    test('turning one way moves the aim the other, as a camera does', () {
      final aim = HeadAim();
      final startX = aim.x;
      aim.integrate(0.6, 0, 0.1);
      expect(aim.x, lessThan(startX));
    });

    test('drift is pulled back to centre rather than stranding the aim', () {
      final aim = HeadAim();
      for (var i = 0; i < 40; i++) {
        aim.integrate(0.9, 0.9, 1 / 60);
      }
      final drifted = aim.x;
      for (var i = 0; i < 400; i++) {
        aim.integrate(0, 0, 1 / 60);
      }
      expect((aim.x - 0.5).abs(), lessThan((drifted - 0.5).abs()));
    });

    test('the aim can never leave the world', () {
      final aim = HeadAim();
      for (var i = 0; i < 600; i++) {
        aim.integrate(-4, -4, 1 / 60);
      }
      expect(aim.x, lessThanOrEqualTo(1.2));
      expect(aim.y, lessThanOrEqualTo(1.2));
    });

    test('a stalled frame is ignored rather than teleporting the aim', () {
      final aim = HeadAim();
      final before = aim.x;
      aim.integrate(2.0, 0, 3.0);
      expect(aim.x, before);
    });

    test('holding the target is measured, and it is never a percentage on screen', () {
      final e = PursuitEngine();
      for (var t = 0; t < 3000; t += 16) {
        final target = e.targetAt(t);
        e.sample(t, target.x, target.y);
      }
      expect(e.holdFraction, closeTo(1.0, 1e-9));

      final missed = PursuitEngine();
      for (var t = 0; t < 3000; t += 16) {
        missed.sample(t, 0.02, 0.98);
      }
      expect(missed.holdFraction, lessThan(0.2));
    });
  });
}
