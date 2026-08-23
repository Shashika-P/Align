import 'package:align/core/first_moves.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the suggestions are the intervention', () {
    test('every set offers something and nothing is empty', () {
      for (final set in MoveSets.all) {
        final moves = FirstMoves.forSet(set);
        expect(moves, isNotEmpty, reason: set);
        expect(moves.length, lessThanOrEqualTo(4), reason: 'four is a choice; eight is a menu');
        for (final m in moves) {
          expect(m.text.trim(), isNotEmpty);
          expect(m.text.length, lessThan(60), reason: 'it has to fit on a chip');
        }
      }
    });

    test('an unknown set falls back rather than showing nothing', () {
      expect(FirstMoves.forSet('nonsense'), FirstMoves.forSet(MoveSets.recall));
    });

    test('the general set leads with retrieval, because that is the skipped one', () {
      expect(FirstMoves.forSet(MoveSets.recall).first.kind, MoveKind.retrieval);
    });

    test('maths does not get handed a retrieval effect measured elsewhere', () {
      // Retrieval practice for mathematics came out at g = 0.18 with a CI
      // crossing zero. Generation and spacing are what that set offers instead.
      final maths = FirstMoves.forSet(MoveSets.problems);
      expect(
        maths.any((m) => m.kind == MoveKind.retrieval),
        isFalse,
        reason: 'borrowing an effect from a domain it was not measured in',
      );
      expect(maths.first.kind, MoveKind.generation);
    });

    test('sport asks for an external focus, never a body instruction', () {
      for (final m in FirstMoves.forSet(MoveSets.sport)) {
        for (final internal in ['your wrist', 'your elbow', 'your knees', 'your grip']) {
          expect(m.text.toLowerCase().contains(internal), isFalse);
        }
      }
    });
  });

  group('a gap promotes the spacing move', () {
    test('two days counts, two hours does not', () {
      const day = 24 * 60 * 60 * 1000;
      expect(FirstMoves.isSpacedGap(1000, 1000 + 2 * 60 * 60 * 1000), isFalse);
      expect(FirstMoves.isSpacedGap(1000, 1000 + 2 * day), isTrue);
      expect(FirstMoves.isSpacedGap(null, 1000), isFalse);
    });

    test('a gap of months is a fresh start, not a spacing opportunity', () {
      const day = 24 * 60 * 60 * 1000;
      expect(FirstMoves.isSpacedGap(1000, 1000 + 90 * day), isFalse);
    });

    test('the spacing move goes to the front and nothing is duplicated', () {
      for (final set in MoveSets.all) {
        final spaced = FirstMoves.forSet(set, spacedGap: true);
        expect(spaced.first.kind, MoveKind.spacing);
        expect(
          spaced.where((m) => m.kind == MoveKind.spacing).length,
          1,
          reason: '$set offered two spacing moves at once',
        );
        expect(spaced.map((m) => m.text).toSet().length, spaced.length);
      }
    });
  });

  group('the fluency guard fires on rereading and not on reading', () {
    test('rereading in its various disguises', () {
      for (final s in [
        'Reread chapter 4',
        're-read the notes',
        'read my notes from last week',
        'go over the slides',
        'highlight the key bits',
        'skim the summary',
        'watch the video again',
      ]) {
        expect(FirstMoves.looksPassive(s), isTrue, reason: s);
      }
    });

    test('a first reading is how the material gets in, and is left alone', () {
      for (final s in [
        'Read chapter 5',
        'Read the whole paper before writing anything',
        'Start reading the case study',
      ]) {
        expect(
          FirstMoves.looksPassive(s),
          isFalse,
          reason: 'reading is not rereading: $s',
        );
      }
    });

    test('someone already retrieving is never corrected', () {
      for (final s in [
        'Close the book and write what I remember',
        'write out what I remember, then reread the bits I missed',
        'Cover the answers and go down the page',
        'Say it out loud without looking',
      ]) {
        expect(FirstMoves.looksPassive(s), isFalse, reason: s);
      }
    });

    test('an empty field is not a judgement waiting to happen', () {
      expect(FirstMoves.looksPassive(''), isFalse);
      expect(FirstMoves.looksPassive('   '), isFalse);
    });

    test('no suggestion the app makes would trip its own guard', () {
      for (final set in MoveSets.all) {
        for (final m in FirstMoves.forSet(set, spacedGap: true)) {
          expect(FirstMoves.looksPassive(m.text), isFalse, reason: m.text);
        }
      }
    });
  });
}
