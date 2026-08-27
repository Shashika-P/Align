import 'package:align/core/cue.dart';
import 'package:align/core/store.dart';
import 'package:align/core/strings.dart';
import 'package:flutter_test/flutter_test.dart';

/// The explanation screen, and the sequencing rule it created.
///
/// This is the screen most likely to drift, for a reason worth writing down:
/// it is the only place in Align that talks *about* the app, and everything
/// persuasive that could be said here is a sentence INV-7 forbids. A test is
/// cheaper than remembering that in eight months.
void main() {
  group('the explanation makes no claim about the person', () {
    final passages = [S.whyOne, S.whyTwo, S.whyThree, S.whyFooter];
    final all = passages.join(' ').toLowerCase();

    test('nothing here says anybody got better at anything', () {
      // The FTC's line on Lumosity was that the company "simply did not have
      // the science to back up its ads". Align's account of itself is that it
      // moved a cost from inside the hour to before it. That is true, it is
      // sufficient, and it is the only thing this screen is allowed to say.
      for (final claim in [
        'your brain',
        'rewire',
        'stronger',
        'you will focus',
        'makes you',
        'more productive',
        'attention span',
        'concentration improves',
        'proven to',
        'scientifically',
      ]) {
        expect(
          all.contains(claim),
          isFalse,
          reason: 'the why screen claims "$claim"',
        );
      }
    });

    test('it says outright that nothing about the person changed', () {
      // The load-bearing sentence. If a rewrite ever drops it, the screen has
      // quietly become an advertisement.
      expect(S.whyThree.toLowerCase(), contains('nothing about you changed'));
    });

    test('both mechanisms are attributed, because that is the point', () {
      // An explanation that names its sources is the thing people pass on. An
      // unattributed one is a wellness slogan.
      expect(S.whyOne, contains('Rogers and Monsell'));
      expect(S.whyTwo, contains('Leroy'));
    });

    test('it is short enough to actually be read', () {
      // Two minutes at a slow 200 words a minute. Anything longer is a page
      // people leave, and a page people leave teaches them the app has
      // homework in it.
      final words = passages.join(' ').split(RegExp(r'\s+')).length;
      expect(words, lessThan(400), reason: '$words words');
      for (final p in passages) {
        expect(p.contains('!'), isFalse);
      }
    });

    test('the way out is offered in the person’s own words, not the app’s', () {
      // INV-5. Not "Got it", not "I understand" — the exit is not a place to
      // make somebody agree with you.
      final close = S.whyClose.toLowerCase();
      for (final word in ['got it', 'understood', 'ok, thanks', 'continue']) {
        expect(close.contains(word), isFalse);
      }
    });
  });

  group('the two post-block screens do not stack', () {
    late DailyCue cue;

    setUp(() => cue = DailyCue(MemoryStore()));

    test('the cue waits for the second block, so the first one earns the '
        'explanation alone', () {
      expect(cue.shouldAsk(blocksCompleted: 0), isFalse);
      expect(
        cue.shouldAsk(blocksCompleted: 1),
        isFalse,
        reason: 'the first finished block belongs to the explanation screen',
      );
      expect(cue.shouldAsk(blocksCompleted: 2), isTrue);
    });

    test('and once it has been put, it is never put again', () async {
      // The decline path matters more than the accept path here: someone who
      // taps "No reminders" and is asked again after their next block has been
      // nagged, which is the behaviour this whole feature is defined against.
      // `markAsked` is what closes that door, and `cue_ask.dart` calls it on
      // both answers.
      await cue.markAsked();
      for (final n in [2, 3, 50]) {
        expect(cue.shouldAsk(blocksCompleted: n), isFalse, reason: '$n blocks');
      }
    });
  });
}
