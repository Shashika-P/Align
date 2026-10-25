import 'dart:io';

import 'package:align/domain/flags.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/copy_lint.dart';

/// WP9 (CL-04, CL-06, CL-10, RC-01): the documents that make public or binding
/// claims are held to the code. Reads files only.
///
/// `STORE_LISTING.md` carries its published lines as `[L1 ps05] text`; each is
/// linted like app copy and has one row in `docs/STORE_CLAIMS.md` naming the
/// behaviour and a file that shows it.
void main() {
  final lineRe = RegExp(r'^\[(L\d+) (ps\d\d|label)\] (.+)$', multiLine: true);

  List<LintItem> listingLines(String text) => [
        for (final m in lineRe.allMatches(text))
          LintItem(key: m.group(1)!, tag: m.group(2), text: m.group(3)!),
      ];

  /// `| L1 | behaviour | path | ...` rows of the claim table.
  Map<String, List<String>> claimRows(String text) {
    final rows = <String, List<String>>{};
    for (final line in text.split('\n')) {
      final cells = line.split('|').map((c) => c.trim()).toList();
      if (cells.length > 3 && RegExp(r'^L\d+$').hasMatch(cells[1])) {
        rows[cells[1]] = cells.sublist(2, cells.length - 1);
      }
    }
    return rows;
  }

  group('the store listing (CL-04, RC-01)', () {
    final listing = File('STORE_LISTING.md').readAsStringSync();
    final claims = File('docs/STORE_CLAIMS.md').readAsStringSync();

    test('every published line is tagged and passes the copy-lint', () {
      final items = listingLines(listing);
      expect(items, isNotEmpty);
      expect(CopyLint.check(items), isEmpty);
    });

    test('every published line has a claim row with a behaviour and a file',
        () {
      final ids = listingLines(listing).map((i) => i.key).toSet();
      final rows = claimRows(claims);
      expect(rows.keys.toSet(), ids, reason: 'listing lines and rows differ');
      rows.forEach((id, cells) {
        expect(cells[0], isNotEmpty, reason: '$id has no behaviour');
        final path = cells[1].replaceAll('`', '');
        expect(path, isNotEmpty, reason: '$id names no file');
        expect(File(path).existsSync(), isTrue, reason: '$id: $path is gone');
      });
    });

    test('a seeded banned or research phrase in a listing line fails', () {
      for (final bad in [
        '[L99 ps02] Sharpen your mind and boost your focus.',
        '[L99 ps02] Studies show a clear effect.',
        '[L99 ps02] Keep your streak going!',
      ]) {
        expect(CopyLint.check(listingLines(bad)), isNotEmpty, reason: bad);
      }
      expect(listingLines('[L99 ps02] Fine.'), hasLength(1));
      expect(CopyLint.check(listingLines('Free text with no tag.')), isEmpty);
      expect(listingLines('Free text with no tag.'), isEmpty);
    });

    test('the listing makes no claim the app cannot keep', () {
      final text = listing.toLowerCase();
      for (final stale in [
        'rewarded ad',
        'support align',
        'mood',
        'grid',
        'warm-up',
        'warm up',
        'games',
      ]) {
        expect(text.contains(stale), isFalse, reason: stale);
      }
    });
  });

  group('the flag list (CL-10)', () {
    final doc = File('docs/FLAGS.md').readAsStringSync();

    /// `| `name` | default | owner | purpose | removal criterion |` rows.
    final rows = <String, List<String>>{
      for (final line in doc.split('\n'))
        if (RegExp(r'^\|\s*`[A-Za-z]+`\s*\|').hasMatch(line))
          line.split('|')[1].trim().replaceAll('`', ''):
              line.split('|').skip(2).map((c) => c.trim()).toList(),
    };

    test('lists exactly the flags in the code', () {
      expect(rows.keys.toSet(), Flags.all.keys.toSet());
      expect(Flags.removalCriterion.keys.toSet(), Flags.all.keys.toSet());
    });

    test('each flag has a default, owner, purpose and removal criterion', () {
      rows.forEach((name, cells) {
        expect(cells.length, greaterThanOrEqualTo(5), reason: name);
        for (final c in cells.take(4)) {
          expect(c, isNotEmpty, reason: name);
        }
      });
    });

    test('the documented default matches the shipped default', () {
      expect(rows['agePicker']![0].toLowerCase(), 'off');
      expect(const Flags().agePicker, isFalse);
    });
  });

  group('the document audit (CL-05, CL-06, NFR-MNT-03)', () {
    final audit = File('docs/DOC_AUDIT.md').readAsStringSync();

    test('records an outcome for every removal, scope and cleanup ID', () {
      final ids = [
        for (var i = 1; i <= 18; i++) 'RMV-${i.toString().padLeft(2, '0')}',
        'OOS-01',
        'OOS-02',
        for (var i = 1; i <= 11; i++) 'CL-${i.toString().padLeft(2, '0')}',
      ];
      final missing = [
        for (final id in ids)
          if (!RegExp('^\\|\\s*$id\\s*\\|', multiLine: true).hasMatch(audit)) id,
      ];
      expect(missing, isEmpty);
    });

    test('has a row for every document in docs/ and the root documents', () {
      final files = [
        for (final f in Directory('docs').listSync().whereType<File>())
          if (f.path.endsWith('.md')) f.uri.pathSegments.last,
        'README.md',
        'DESIGN_DOC.md',
        'STORE_LISTING.md',
        'HANDOFF.md',
        'PROJECT_INSTRUCTIONS.md',
        'CHANGELOG.md',
      ];
      final missing = [for (final f in files) if (!audit.contains(f)) f];
      expect(missing, isEmpty);
    });

    test('records every BC the repo did not have, as not applied', () {
      for (final bc in ['BC-03', 'BC-12', 'BC-15', 'BC-16', 'BC-17', 'BC-18']) {
        expect(audit.contains(bc), isTrue, reason: bc);
      }
      expect(audit.contains('not found in repo'), isTrue);
    });
  });
}
