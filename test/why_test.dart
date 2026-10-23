import 'dart:io';

import 'package:align/core/copy.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/copy_lint.dart';
import 'support/scan.dart';
import 'support/why_audit.dart';

/// FR-WHY-01, FR-WHY-02, CON-14. The Why screen is the only place the app talks
/// about itself, and everything persuasive that could be said there is either a
/// research statement (prohibited in v1) or a claim about the person (INV-7).
/// Every sentence must map to a permitted kind (PS-01..PS-09); the table in
/// `docs/WHY_AUDIT.md` lists each one, and this test holds the table and the
/// registry together.
void main() {
  final why = [
    for (final e in Copy.all)
      if (e.key.startsWith('why.')) e,
  ];
  final sentences = [
    for (final e in why)
      if (e.tag != PsTag.label) e,
  ];

  group('every sentence has a permitted kind (FR-WHY-01)', () {
    test('the screen has sentences, and each one is tagged PS-01..PS-09', () {
      expect(sentences, isNotEmpty);
      for (final s in sentences) {
        expect(s.tag, isNot(PsTag.label), reason: s.key);
      }
      expect(
        PsTag.values.map((t) => t.id),
        isNot(contains('ps10')),
        reason: 'PS-10 (research statements) is prohibited in v1',
      );
    });

    test('the copy-lint passes every Why entry', () {
      expect(
        CopyLint.check([for (final e in why) LintItem.fromEntry(e)]),
        isEmpty,
      );
    });

    test('no number, study name or citation appears on the screen', () {
      for (final e in why) {
        expect(RegExp(r'\d').hasMatch(e.text), isFalse, reason: e.key);
        expect(e.text.contains('!'), isFalse, reason: e.key);
      }
    });

    test('no sentence says anything about the person or what the app does '
        'for them', () {
      final claims = RegExp(
        r'\byour brain\b|\bmakes you\b|\bhelps you\b|\bwill help\b|'
        r'\bnothing about you\b|\bbecome\b|\bbetter at\b|\bproductive\b',
        caseSensitive: false,
      );
      for (final s in sentences) {
        expect(claims.hasMatch(s.text), isFalse, reason: s.key);
      }
    });

    test('there is no claim that the notification is hidden', () {
      final all = why.map((e) => e.text).join(' ').toLowerCase();
      expect(all, isNot(contains('hidden')));
    });
  });

  group('the audit table matches the registry (docs/WHY_AUDIT.md)', () {
    test('the file exists and lists rows', () {
      expect(File(whyAuditPath).existsSync(), isTrue);
      expect(readWhyAudit(), isNotEmpty);
    });

    test('every kept row is a registry entry with the same text and kind', () {
      final byKey = {for (final e in why) e.key: e};
      for (final row in readWhyAudit().where((r) => r.kept)) {
        final e = byKey[row.key];
        expect(e, isNotNull, reason: '${row.key} is not in the registry');
        expect(e!.text, row.sentence, reason: row.key);
        expect(e.tag.id, row.kind, reason: row.key);
      }
    });

    test('every sentence in the registry has a kept row', () {
      final kept = {for (final r in readWhyAudit().where((r) => r.kept)) r.key};
      for (final s in sentences) {
        expect(kept, contains(s.key), reason: '${s.key} has no audit row');
      }
    });

    test('every kept row names a permitted kind; every removed row says none',
        () {
      const permitted = {
        'ps01', 'ps02', 'ps03', 'ps04', 'ps05', 'ps06', 'ps07', 'ps08', 'ps09',
      };
      for (final row in readWhyAudit()) {
        if (row.kept) {
          expect(permitted, contains(row.kind), reason: row.key);
        } else {
          expect(row.verdict, 'removed', reason: row.key);
          expect(row.kind, 'none', reason: row.key);
        }
      }
    });

    test('a removed sentence is nowhere in the registry or the source', () {
      final removed = readWhyAudit().where((r) => !r.kept).toList();
      expect(removed, isNotEmpty, reason: 'the audit records what was removed');
      final registry = Copy.all.map((e) => e.text).toSet();
      final source = [
        for (final f in dartFilesUnder('lib')) f.readAsStringSync(),
      ].join('\n');
      for (final row in removed) {
        expect(registry, isNot(contains(row.sentence)), reason: row.key);
        expect(source.contains(row.sentence), isFalse, reason: row.key);
      }
    });
  });

  group('the Why screen is reachable and never forced (FR-WHY-02)', () {
    test('no screen except Settings links to it', () {
      final linkers = <String>[];
      for (final f in dartFilesUnder('lib/ui/session')) {
        if (f.readAsStringSync().contains('openWhy')) {
          linkers.add(relativePath(f));
        }
      }
      expect(linkers, ['lib/ui/session/settings_screen.dart']);
    });
  });
}
