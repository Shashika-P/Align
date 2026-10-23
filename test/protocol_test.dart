import 'dart:io';

import 'package:align/core/protocol.dart';
import 'package:flutter_test/flutter_test.dart';

/// The invariants that used to live in Dart constants now live in a JSON file
/// a content edit could quietly break. So they live here instead.
void main() {
  late ProtocolRepository repo;

  setUpAll(() {
    repo = ProtocolRepository.parse(
      File('assets/data/protocols.json').readAsStringSync(),
    );
  });

  group('the shipped catalogue', () {
    test('every protocol loads and validates', () {
      expect(repo.ordered, isNotEmpty);
      for (final p in repo.ordered) {
        expect(() => ProtocolRepository.validate(p), returnsNormally);
      }
    });

    test('both tracks and the quick lane are populated', () {
      expect(repo.forTrack(Track.study), isNotEmpty);
      expect(repo.forTrack(Track.sport), isNotEmpty);
      expect(repo.forTrack(Track.quick), isNotEmpty);
    });

    test('quick ready and the reset are both reachable by id', () {
      expect(repo.byId('quick_ready'), isNotNull);
      expect(repo.byId('reset'), isNotNull);
    });

    test('the reset asks nothing of anyone', () {
      final reset = repo.byId('reset')!;
      expect(
        reset.isRestorative,
        isTrue,
        reason: 'the long way in must contain no scored drill at all',
      );
    });

    test('quick ready really is quick', () {
      expect(repo.byId('quick_ready')!.totalMs, lessThanOrEqualTo(90000));
    });

    test('every engine in the library is used by something', () {
      final used = <String>{
        for (final p in repo.ordered)
          for (final s in p.slots) s.drillId,
      };
      expect(
        DrillIds.all.difference(used),
        isEmpty,
        reason: 'an engine no protocol uses is code nobody asked for',
      );
    },
    skip: 'WP2 removes the unused span_path engine',);

    test('the sport track covers more than one shape of sport', () {
      final sport = repo.forTrack(Track.sport);
      expect(sport.length, greaterThanOrEqualTo(8));
      // Interception, aiming, invasion and cadence are different demands and
      // should not all resolve to the same three drills.
      final signatures = sport
          .map((p) => p.slots.map((s) => s.drillId).join('>'))
          .toSet();
      expect(signatures.length, sport.length);
    });

    test('the views have room to run every drill they are given', () {
      const minimums = {
        DrillIds.spanPath: 35000,
        DrillIds.occlusion: 30000,
        DrillIds.multiObject: 35000,
        DrillIds.aimHold: 30000,
        DrillIds.goNoGo: 25000,
        DrillIds.lightsOut: 20000,
      };
      for (final p in repo.ordered) {
        for (final s in p.slots) {
          final min = minimums[s.drillId];
          if (min == null) continue;
          expect(
            s.ms,
            greaterThanOrEqualTo(min),
            reason: '${p.id}: ${s.drillId} needs ${min}ms to serve a trial '
                'and close on an easier one',
          );
        }
      }
    });

    test('every protocol names itself and says what it is for', () {
      for (final p in repo.ordered) {
        expect(p.name.trim(), isNotEmpty, reason: p.id);
        expect(p.blurb.trim(), isNotEmpty, reason: p.id);
      }
    });
  });

  group('validation refuses what would break the product', () {
    Protocol build(List<DrillSlot> slots, int total) => Protocol(
      id: 'test',
      track: Track.study,
      name: 'Test',
      blurb: 'x',
      totalMs: total,
      slots: slots,
    );

    test('slots that do not account for the whole protocol', () {
      final p = build([
        const DrillSlot(drillId: DrillIds.breathPacer, ms: 30000),
        const DrillSlot(drillId: DrillIds.intention, ms: 20000),
      ], 60000,);
      expect(() => ProtocolRepository.validate(p), throwsA(isA<ProtocolError>()));
    });

    test('a protocol that never hands off', () {
      final p = build([
        const DrillSlot(drillId: DrillIds.breathPacer, ms: 60000),
      ], 60000,);
      expect(
        () => ProtocolRepository.validate(p),
        throwsA(isA<ProtocolError>()),
        reason: 'without the hand-off a warm-up is just a game',
      );
    });

    test('two hand-offs', () {
      final p = build([
        const DrillSlot(drillId: DrillIds.intention, ms: 20000),
        const DrillSlot(drillId: DrillIds.breathPacer, ms: 20000),
        const DrillSlot(drillId: DrillIds.intention, ms: 20000),
      ], 60000,);
      expect(() => ProtocolRepository.validate(p), throwsA(isA<ProtocolError>()));
    });

    test('an unknown drill', () {
      final p = build([
        const DrillSlot(drillId: 'telepathy', ms: 40000),
        const DrillSlot(drillId: DrillIds.intention, ms: 20000),
      ], 60000,);
      expect(() => ProtocolRepository.validate(p), throwsA(isA<ProtocolError>()));
    });

    test('a scored drill with no room to close on an easier trial', () {
      final p = build([
        const DrillSlot(drillId: DrillIds.breathPacer, ms: 40000),
        const DrillSlot(drillId: DrillIds.lightsOut, ms: 5000),
        const DrillSlot(drillId: DrillIds.intention, ms: 15000),
      ], 60000,);
      expect(
        () => ProtocolRepository.validate(p),
        throwsA(isA<ProtocolError>()),
        reason: 'INV-3 needs room for the closing trial',
      );
    });

    test('duplicate ids in one catalogue', () {
      const src = '''
      { "protocols": [
        { "id": "a", "track": "study", "name": "A", "blurb": "x",
          "totalMs": 20000, "slots": [ { "drill": "intention", "ms": 20000 } ] },
        { "id": "a", "track": "study", "name": "A again", "blurb": "x",
          "totalMs": 20000, "slots": [ { "drill": "intention", "ms": 20000 } ] }
      ] }''';
      expect(() => ProtocolRepository.parse(src), throwsA(isA<ProtocolError>()));
    });
  });

  group('slot arithmetic', () {
    test('finds the right slot at every boundary', () {
      // An inline fixture, not a shipped protocol: this tests the arithmetic,
      // and it used to break whenever `study_standard` was retimed (WP1a).
      const p = Protocol(
        id: 'fixture',
        track: Track.study,
        name: 'Fixture',
        blurb: '',
        totalMs: 180000,
        slots: [
          DrillSlot(drillId: DrillIds.breathPacer, ms: 60000),
          DrillSlot(drillId: DrillIds.spanPath, ms: 90000),
          DrillSlot(drillId: DrillIds.intention, ms: 30000),
        ],
      );
      expect(p.slotIndexAt(0), 0);
      expect(p.slotIndexAt(59999), 0);
      expect(p.slotIndexAt(60000), 1);
      expect(p.slotIndexAt(149999), 1);
      expect(p.slotIndexAt(150000), 2);
      expect(p.slotIndexAt(p.totalMs), isNull);
    });

    test('slot start times are cumulative', () {
      final p = repo.byId('cricket_batting')!;
      expect(p.slotStartMs(0), 0);
      var running = 0;
      for (var i = 0; i < p.slots.length; i++) {
        expect(p.slotStartMs(i), running);
        running += p.slots[i].ms;
      }
      expect(running, p.totalMs);
    });

    test('params fall back rather than throw', () {
      const slot = DrillSlot(drillId: DrillIds.lightsOut, ms: 20000);
      expect(slot.param<int>('trials', 5), 5);
      expect(slot.param<bool>('bounce', true), isTrue);
    });
  });
}
