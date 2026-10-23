import 'dart:io';

/// One row of `docs/WHY_AUDIT.md` (FR-WHY-01): a sentence that was, or is, on
/// the Why screen, the permitted kind it maps to (or `none`), and the verdict.
class AuditRow {
  const AuditRow({
    required this.key,
    required this.sentence,
    required this.kind,
    required this.verdict,
  });

  /// `why.<name>` for a sentence still in the registry; `removed.<n>` for one
  /// that was deleted.
  final String key;
  final String sentence;
  final String kind;
  final String verdict;

  bool get kept => verdict == 'kept';
}

const whyAuditPath = 'docs/WHY_AUDIT.md';

/// The rows of the audit table in [source]. A row starts with a back-ticked key.
List<AuditRow> parseWhyAudit(String source) {
  final rows = <AuditRow>[];
  for (final line in source.split('\n')) {
    final t = line.trim();
    if (!t.startsWith('| `')) continue;
    final cells = t
        .substring(1, t.endsWith('|') ? t.length - 1 : t.length)
        .split(' | ')
        .map((c) => c.trim())
        .toList();
    if (cells.length != 4) continue;
    rows.add(
      AuditRow(
        key: cells[0].replaceAll('`', ''),
        sentence: cells[1],
        kind: cells[2],
        verdict: cells[3],
      ),
    );
  }
  return rows;
}

List<AuditRow> readWhyAudit() =>
    parseWhyAudit(File(whyAuditPath).readAsStringSync());
