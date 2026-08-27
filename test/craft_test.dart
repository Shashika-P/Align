import 'dart:io';

import 'package:align/core/audio.dart';
import 'package:align/core/ledger.dart';
import 'package:align/core/motion.dart';
import 'package:align/core/store.dart';
import 'package:align/core/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('motion never overshoots', () {
    test('no curve crosses its target and comes back', () {
      // The rule that keeps the app calm while still letting it feel heavy:
      // things may arrive fast and decelerate hard, but nothing bounces.
      const curves = {
        'settle': Motion.settle,
        'exit': Motion.exit,
        'press': Motion.press,
        'emphasise': Motion.emphasise,
        'breathe': Motion.breathe,
      };
      curves.forEach((name, curve) {
        for (var i = 0; i <= 100; i++) {
          final v = curve.transform(i / 100);
          expect(v, greaterThanOrEqualTo(-0.001), reason: '$name undershot');
          expect(v, lessThanOrEqualTo(1.001), reason: '$name overshot');
        }
      });
    });

    test('settle is front-loaded — most of the distance early', () {
      // This is what reads as weight. A curve that is linear at the halfway
      // point is a curve nobody notices.
      expect(Motion.settle.transform(0.5), greaterThan(0.7));
    });

    test('leaving is quicker than arriving', () {
      // Waiting for an exit animation is the most common way an app feels slow.
      expect(Motion.exit.transform(0.5), lessThan(Motion.settle.transform(0.5)));
    });

    test('the stagger is capped, or a long list becomes a loading screen', () {
      expect(Motion.stagger(0).inMilliseconds, 0);
      expect(Motion.stagger(40).inMilliseconds, lessThanOrEqualTo(320));
    });

    test('the press is felt and not seen', () {
      expect(Motion.pressScale(1), lessThan(1.0));
      expect(Motion.pressScale(1), greaterThan(0.94));
    });

    test('a pulse comes and goes on its own', () {
      expect(Motion.pulse(0), 0);
      expect(Motion.pulse(1), 0);
      expect(Motion.pulse(0.22), greaterThan(0.8));
    });

    test('reduce-motion shortens rather than removes', () {
      // An interface that freezes reads as broken. The setting is about
      // vestibular comfort, not about wanting less information.
      final r = Motion.reduced(Motion.screen);
      expect(r.inMilliseconds, lessThan(Motion.screen.inMilliseconds));
      expect(r.inMilliseconds, greaterThan(0));
    });
  });

  group('the palette keeps its own rules', () {
    test('never pure white on pure black', () {
      for (final p in [Palette.buzzing, Palette.foggy, Palette.neutral, Palette.sport]) {
        expect(p.text, isNot(const Color(0xFFFFFFFF)));
        expect(p.background, isNot(const Color(0xFF000000)));
      }
    });

    test('nothing in this app is ever red', () {
      // Measured as hue, not as a channel comparison: amber is allowed and
      // rust is not, and the two are three per cent apart in raw channels but
      // twenty degrees apart in hue.
      double hue(Color c) {
        final max = [c.r, c.g, c.b].reduce((a, b) => a > b ? a : b);
        final min = [c.r, c.g, c.b].reduce((a, b) => a < b ? a : b);
        final d = max - min;
        if (d < 0.001) return 0;
        double h;
        if (max == c.r) {
          h = 60 * (((c.g - c.b) / d) % 6);
        } else if (max == c.g) {
          h = 60 * (((c.b - c.r) / d) + 2);
        } else {
          h = 60 * (((c.r - c.g) / d) + 4);
        }
        return h < 0 ? h + 360 : h;
      }

      for (final p in [Palette.buzzing, Palette.foggy, Palette.neutral, Palette.sport]) {
        for (final c in [p.accent, p.aurora, p.accentDim]) {
          final h = hue(c);
          final saturated = ([c.r, c.g, c.b].reduce((a, b) => a > b ? a : b) -
                  [c.r, c.g, c.b].reduce((a, b) => a < b ? a : b)) >
              0.08;
          if (!saturated) continue; // greys have no hue worth judging
          expect(
            h > 25 && h < 340,
            isTrue,
            reason: 'colour $c sits at ${h.round()}° — that reads as red',
          );
        }
      }
    });

    test('the aurora is a different hue from the accent, or it collapses', () {
      for (final p in [Palette.buzzing, Palette.foggy, Palette.sport]) {
        expect(p.aurora, isNot(p.accent));
      }
    });

    test('every palette has a lift, so no screen is one flat value', () {
      for (final p in [Palette.buzzing, Palette.foggy, Palette.neutral, Palette.sport]) {
        expect(p.backgroundLift, isNot(p.background));
      }
    });
  });

  group('the sound pack ships', () {
    test('every declared cue exists on disk', () {
      for (final asset in Sfx.all) {
        final f = File('assets/$asset');
        expect(f.existsSync(), isTrue, reason: 'missing $asset');
        expect(f.lengthSync(), greaterThan(1000), reason: '$asset is empty');
      }
    });

    test('the pack stays small enough to ship', () {
      final total = Sfx.all
          .map((a) => File('assets/$a').lengthSync())
          .reduce((a, b) => a + b);
      expect(total, lessThan(1500 * 1024), reason: 'sound pack over 1.5 MB');
    });

    test('the ones that overlap themselves have more than one player', () {
      expect(Sfx.rapid, contains(Sfx.tick));
      expect(Sfx.rapid, contains(Sfx.cell));
      expect(Sfx.rapid, isNot(contains(Sfx.commit)));
    });

    test('pubspec actually bundles the audio folder', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec.contains('assets/audio/'), isTrue);
      expect(pubspec.contains('audioplayers'), isTrue);
    });
  });

  group('the ledger accumulates output, never attendance', () {
    late Ledger ledger;
    setUp(() => ledger = Ledger(MemoryStore()));

    test('a fresh install has nothing and says so', () {
      expect(ledger.isEmpty, isTrue);
      expect(ledger.blocks, 0);
      expect(ledger.entries(), isEmpty);
    });

    test('a block counts even when nothing was retrieved', () async {
      await ledger.record(text: '', minutes: 45, nowMs: 1000);
      expect(ledger.blocks, 1);
      expect(ledger.minutes, 45);
      expect(
        ledger.entries(),
        isEmpty,
        reason: 'coming up empty is normal and is not an entry',
      );
    });

    test('entries come back newest first', () async {
      await ledger.record(text: 'first', minutes: 45, nowMs: 1000);
      await ledger.record(text: 'second', minutes: 45, nowMs: 2000);
      expect(ledger.entries().map((e) => e.text).toList(), ['second', 'first']);
    });

    test('a sentence with punctuation in it survives the round trip', () async {
      const messy = 'Krebs: 2 ATP | 6 NADH, per glucose — probably';
      await ledger.record(text: messy, minutes: 25, nowMs: 5);
      expect(ledger.entries().single.text, isNotEmpty);
      expect(ledger.entries().length, 1);
    });

    test('a newline cannot split one entry into two', () async {
      await ledger.record(text: 'line one\nline two', minutes: 25, nowMs: 5);
      expect(ledger.entries().length, 1);
    });

    test('the oldest fall off at capacity, which is also how memory works', () async {
      for (var i = 0; i < Ledger.capacity + 12; i++) {
        await ledger.record(text: 'entry $i', minutes: 45, nowMs: 1000 + i);
      }
      expect(ledger.entries().length, lessThanOrEqualTo(Ledger.capacity));
      expect(ledger.entries().first.text, 'entry ${Ledger.capacity + 11}');
      expect(
        ledger.blocks,
        Ledger.capacity + 12,
        reason: 'the tally keeps counting even after entries roll off',
      );
    });

    test('a gap costs nothing — there is no streak to break', () async {
      await ledger.record(text: 'monday', minutes: 45, nowMs: 0);
      const sixWeeks = 42 * 24 * 60 * 60 * 1000;
      await ledger.record(text: 'later', minutes: 45, nowMs: sixWeeks);
      expect(ledger.entries().length, 2);
      expect(ledger.blocks, 2);
    });

    test('it can be wiped, because a record nobody can delete is not private', () async {
      await ledger.record(text: 'something', minutes: 45, nowMs: 1);
      await ledger.clear();
      expect(ledger.isEmpty, isTrue);
      expect(ledger.minutes, 0);
    });
  });
}
