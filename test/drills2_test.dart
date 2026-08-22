import 'dart:math';

import 'package:align/drills/aim_hold.dart';
import 'package:align/drills/go_no_go.dart';
import 'package:align/drills/multi_object.dart';
import 'package:align/drills/tempo_sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('go / no-go', () {
    test('the cue delay is never the same twice running', () {
      final e = GoNoGoEngine(random: Random(1));
      final delays = {for (var i = 0; i < 150; i++) e.next(3).cueDelayMs};
      expect(delays.length, greaterThan(80));
    });

    test('holding gets harder by being asked for more often', () {
      final e = GoNoGoEngine(random: Random(2));
      expect(e.noGoShareFor(6), greaterThan(e.noGoShareFor(1)));
      expect(e.stimulusMsFor(6), lessThan(e.stimulusMsFor(1)));
      expect(e.stimulusMsFor(6), greaterThan(300));
    });

    test('going on a go is right, and so is holding on a hold', () {
      final e = GoNoGoEngine(random: Random(3));
      const go = GoNoGoTrial(
        isGo: true,
        cueDelayMs: 1000,
        stimulusMs: 700,
        hasFeint: false,
        feintAtMs: 0,
        level: 3,
        isClosing: false,
      );
      expect(e.judge(go, 1200), GoNoGoOutcome.went);
      expect(GoNoGoEngine.isCorrect(GoNoGoOutcome.went), isTrue);

      const hold = GoNoGoTrial(
        isGo: false,
        cueDelayMs: 1000,
        stimulusMs: 700,
        hasFeint: false,
        feintAtMs: 0,
        level: 3,
        isClosing: false,
      );
      expect(e.judge(hold, null), GoNoGoOutcome.held);
      expect(GoNoGoEngine.isCorrect(GoNoGoOutcome.held), isTrue);
      expect(e.judge(hold, 1150), GoNoGoOutcome.wentOnHold);
    });

    test('jumping before the signal counts as going on a hold', () {
      final e = GoNoGoEngine(random: Random(4));
      const go = GoNoGoTrial(
        isGo: true,
        cueDelayMs: 1000,
        stimulusMs: 700,
        hasFeint: false,
        feintAtMs: 0,
        level: 3,
        isClosing: false,
      );
      expect(e.judge(go, 400), GoNoGoOutcome.wentOnHold);
    });

    test('withholding produces no reaction time, because there is none', () {
      final e = GoNoGoEngine(random: Random(5));
      const hold = GoNoGoTrial(
        isGo: false,
        cueDelayMs: 900,
        stimulusMs: 600,
        hasFeint: false,
        feintAtMs: 0,
        level: 2,
        isClosing: false,
      );
      final o = e.judge(hold, null);
      expect(GoNoGoEngine.reactionMs(hold, null, o), isNull);
    });

    test('reaction time is measured from the signal, not the trial', () {
      const go = GoNoGoTrial(
        isGo: true,
        cueDelayMs: 1000,
        stimulusMs: 700,
        hasFeint: false,
        feintAtMs: 0,
        level: 3,
        isClosing: false,
      );
      expect(
        GoNoGoEngine.reactionMs(go, 1235, GoNoGoOutcome.went),
        235,
      );
    });

    test('INV-3: the closing trial is always a plain go, never a trap', () {
      final e = GoNoGoEngine(random: Random(6), feints: true);
      for (var i = 0; i < 40; i++) {
        final t = e.next(5, isClosing: true);
        expect(t.isGo, isTrue);
        expect(t.hasFeint, isFalse);
      }
    });

    test('feints only appear where a feint means something', () {
      final plain = GoNoGoEngine(random: Random(7), feints: false);
      expect(
        List.generate(60, (_) => plain.next(4).hasFeint).any((f) => f),
        isFalse,
      );
      final fighty = GoNoGoEngine(random: Random(8), feints: true);
      expect(
        List.generate(60, (_) => fighty.next(4).hasFeint).any((f) => f),
        isTrue,
      );
    });
  });

  group('multiple object tracking', () {
    test('targets rise with level but stop at a realistic ceiling', () {
      final e = MotEngine(random: Random(11));
      expect(e.targetsFor(1), 2);
      expect(e.targetsFor(5), 5);
      expect(e.targetsFor(99), 5);
    });

    test('dots stay on screen no matter how long they run', () {
      final e = MotEngine(random: Random(12));
      final trial = e.next(5);
      for (final dot in trial.dots) {
        for (var ms = 0; ms < 30000; ms += 250) {
          final p = dot.at(ms);
          expect(p.x, inInclusiveRange(0.0, 1.0));
          expect(p.y, inInclusiveRange(0.0, 1.0));
        }
      }
    });

    test('the marked ones are not always the first ones drawn', () {
      final e = MotEngine(random: Random(13));
      final firstIndices = <int>{};
      for (var i = 0; i < 30; i++) {
        firstIndices.addAll(e.next(3).targetIndices);
      }
      expect(firstIndices.length, greaterThan(4));
    });

    test('all of them, or none — a partial answer is not a partial track', () {
      final e = MotEngine(random: Random(14));
      final trial = e.next(3);
      expect(e.judge(trial, trial.targetIndices), isTrue);
      final short = trial.targetIndices.toList()..removeLast();
      expect(e.judge(trial, short.toSet()), isFalse);
    });

    test('the feedback line counts what was held, not what was dropped', () {
      final e = MotEngine(random: Random(15));
      final trial = e.next(3);
      final some = trial.targetIndices.take(2).toSet();
      expect(e.matched(trial, some), 2);
    });

    test('nothing about this drill is timed', () {
      final e = MotEngine(random: Random(16));
      expect(e.moveMsFor(5), greaterThan(e.moveMsFor(1)));
      // Longer at higher levels, because holding for longer is the demand —
      // not answering faster.
    });
  });

  group('tempo', () {
    test('the pulse matches the cadence asked for', () {
      expect(TempoSync(bpm: 60).periodMs, 1000);
      expect(TempoSync(bpm: 120).periodMs, 500);
      expect(TempoSync(bpm: 170).periodMs, closeTo(353, 1));
    });

    test('error is measured to the nearest beat, either side', () {
      final t = TempoSync(bpm: 60);
      expect(t.errorFromNearestBeat(1050), 50);
      expect(t.errorFromNearestBeat(1950), -50);
      expect(t.errorFromNearestBeat(2000), 0);
    });

    test('a consistent offset is not treated as poor timing', () {
      final t = TempoSync(bpm: 120);
      for (var i = 1; i <= 8; i++) {
        t.registerTap(i * 500 + 40); // always 40 ms behind
      }
      expect(t.meanAbsError, closeTo(40, 1));
      expect(t.jitter, lessThan(5));
      expect(t.closingBand(), 2, reason: 'behind the beat, but steady');
    });

    test('scattered tapping still gets a warm line, never a cold one', () {
      final t = TempoSync(bpm: 120);
      final offsets = [-220, 180, -260, 240, -190, 210];
      for (var i = 0; i < offsets.length; i++) {
        t.registerTap((i + 1) * 500 + offsets[i]);
      }
      expect(t.closingBand(), 0);
    });
  });

  group('aim and hold — the quiet eye', () {
    test('the hold walks a range the literature actually uses', () {
      final e = AimHoldEngine(random: Random(21));
      expect(e.holdMsFor(1), 700);
      expect(e.holdMsFor(6), 1600);
      expect(e.toleranceFor(6), lessThan(e.toleranceFor(1)));
    });

    test('a steady finger completes the hold and the shot counts', () {
      final e = AimHoldEngine(random: Random(22));
      final trial = e.next(1);
      final hold = AimHold(trial);
      for (var i = 0; i < 50; i++) {
        hold.update(trial.targetX, trial.targetY, 20);
      }
      expect(hold.state, AimState.ready);
      expect(hold.release(), isTrue);
    });

    test('drifting restarts the hold and is not a miss', () {
      final e = AimHoldEngine(random: Random(23));
      final trial = e.next(3);
      final hold = AimHold(trial);
      hold.update(trial.targetX, trial.targetY, 300);
      expect(hold.heldMs, 300);

      hold.update(trial.targetX + 0.5, trial.targetY, 20);
      expect(hold.state, AimState.drifted);
      expect(hold.heldMs, 0, reason: 'the hold restarts');
      expect(hold.restarts, 1);

      // And it can still be completed afterwards. Nothing was spent.
      for (var i = 0; i < 200; i++) {
        hold.update(trial.targetX, trial.targetY, 20);
      }
      expect(hold.state, AimState.ready);
    });

    test('letting go early sends nothing and costs nothing', () {
      final e = AimHoldEngine(random: Random(24));
      final trial = e.next(4);
      final hold = AimHold(trial);
      hold.update(trial.targetX, trial.targetY, 200);
      expect(hold.release(), isFalse);
      expect(hold.state, AimState.waiting);
      expect(hold.heldMs, 0);
    });

    test('lifting the finger mid-hold restarts rather than failing', () {
      final e = AimHoldEngine(random: Random(25));
      final trial = e.next(2);
      final hold = AimHold(trial);
      hold.update(trial.targetX, trial.targetY, 400);
      hold.update(null, null, 20);
      expect(hold.heldMs, 0);
      expect(hold.state, AimState.waiting);
    });

    test('a completed shot cannot be sent twice', () {
      final e = AimHoldEngine(random: Random(26));
      final trial = e.next(1);
      final hold = AimHold(trial);
      for (var i = 0; i < 60; i++) {
        hold.update(trial.targetX, trial.targetY, 20);
      }
      expect(hold.release(), isTrue);
      expect(hold.release(), isFalse);
    });

    test('progress never runs past the end of the ring', () {
      final e = AimHoldEngine(random: Random(27));
      final trial = e.next(1);
      final hold = AimHold(trial);
      for (var i = 0; i < 300; i++) {
        hold.update(trial.targetX, trial.targetY, 20);
        expect(hold.progress, inInclusiveRange(0.0, 1.0));
      }
    });
  });
}
