/// Reads `docs/RELEASE_CHECKLIST.md` (RC-07, NFR-REL-01). A checklist row is a
/// table row whose first cell is an item ID; the table's header row (first cell
/// `ID`) says which column is `Status`.
library;

const checklistStatuses = {'done', 'waived', 'open'};

/// Items every release record must carry, each with a status.
final requiredChecklistIds = <String>[
  for (var i = 1; i <= 8; i++) 'RC-0$i',
  'NFR-REL-01',
  'NFR-PRV-01',
  'NFR-PRV-02',
  'NFR-PRV-03',
  'NFR-I18N-03',
  'OD-06',
  'OD-08',
  for (var i = 4; i <= 10; i++) 'OQ-${i.toString().padLeft(3, '0')}',
  'OQ-018',
  'DEV-01',
  'DEV-02',
  for (var i = 1; i <= 5; i++) 'WP9-0$i',
];

/// The mandatory items (RC-07): a release with one of these open is blocked.
/// RC-08 is Should in the SRS; the signed bundle is still listed, not gating.
const mandatoryChecklistIds = <String>[
  'RC-01', 'RC-02', 'RC-03', 'RC-04', 'RC-05', 'RC-06', 'RC-07', //
  'NFR-REL-01',
];

class ChecklistRow {
  const ChecklistRow(this.id, this.cells, this.status);
  final String id;
  final Map<String, String> cells;

  /// Empty when the cell is missing or blank.
  final String status;
}

final _idCell = RegExp(r'^(RC|NFR|OQ|OD|DEV|WP9)-[A-Z0-9-]*\d$');

List<String> _cells(String line) {
  final parts = line.split('|').map((c) => c.trim()).toList();
  return parts.sublist(1, parts.length - 1);
}

/// Every checklist row in [markdown], in order.
List<ChecklistRow> checklistRows(String markdown) {
  final rows = <ChecklistRow>[];
  List<String>? header;
  for (final line in markdown.split('\n')) {
    final t = line.trim();
    if (!t.startsWith('|')) {
      header = null;
      continue;
    }
    final cells = _cells(t);
    if (cells.isNotEmpty && cells.first == 'ID') {
      header = cells;
    } else if (header != null &&
        cells.isNotEmpty &&
        _idCell.hasMatch(cells.first)) {
      final named = <String, String>{
        for (var i = 0; i < header.length; i++)
          header[i]: i < cells.length ? cells[i] : '',
      };
      rows.add(ChecklistRow(cells.first, named, named['Status'] ?? ''));
    }
  }
  return rows;
}

/// What is wrong with the checklist text: a required item missing or repeated,
/// or a status outside done / waived / open.
List<String> checklistProblems(String markdown) {
  final rows = checklistRows(markdown);
  final problems = <String>[];
  for (final id in requiredChecklistIds) {
    final mine = rows.where((r) => r.id == id).toList();
    if (mine.isEmpty) {
      problems.add('$id: no row');
    } else if (mine.length > 1) {
      problems.add('$id: ${mine.length} rows');
    }
  }
  for (final r in rows) {
    if (!checklistStatuses.contains(r.status)) {
      problems.add('${r.id}: status "${r.status}" is not done, waived or open');
    }
  }
  return problems;
}

/// Mandatory items that are still open (RC-07). Waived counts as settled: the
/// waiver itself is recorded in CHANGELOG.
List<String> openMandatoryItems(String markdown) => [
      for (final r in checklistRows(markdown))
        if (mandatoryChecklistIds.contains(r.id) && r.status == 'open') r.id,
    ];
