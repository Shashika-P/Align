import 'package:align/domain/reentry.dart';
import 'package:flutter_test/flutter_test.dart';

/// FR-OPN-01: the card is on screen for 10 seconds at most, and "how long ago"
/// is a per-entry figure (a date, never an aggregate).
void main() {
  group('CardTimer', () {
    test('lasts the owner-set ten seconds at most', () {
      expect(ReentryCard.maxSeconds, 10);
      final t = CardTimer.start(startMs: 1000);
      expect(t.endMs - t.startMs, 10000);
    });

    test('is over at the end and not before', () {
      final t = CardTimer.start(startMs: 1000);
      expect(t.isOver(10999), isFalse);
      expect(t.isOver(11000), isTrue);
      expect(t.isOver(99999999), isTrue);
    });

    test('fraction runs from 0 to 1 and a clock set back shows 0', () {
      final t = CardTimer.start(startMs: 1000);
      expect(t.fraction(1000), 0);
      expect(t.fraction(6000), closeTo(0.5, 1e-9));
      expect(t.fraction(11000), 1);
      expect(t.fraction(50000), 1);
      expect(t.fraction(0), 0);
    });
  });

  group('days since the sentence was written (PS-01)', () {
    const day = 24 * 60 * 60 * 1000;
    ReentryCard card(int at) => ReentryCard(sentence: 's', writtenAtMs: at);

    test('whole days, from the entry\'s own date', () {
      expect(card(1000).daysSince(1000 + 3 * day + 5), 3);
      expect(card(1000).daysSince(1000 + day - 1), 0);
      expect(card(1000).daysSince(1000 + 19 * day), 19);
    });

    test('a clock set back before the entry reads as today', () {
      expect(card(5000).daysSince(1000), 0);
    });
  });
}
