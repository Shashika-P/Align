import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/reentry.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_flow.dart';

/// A walk over the real state machine, driven by the declared screen specs
/// (ARC-06, NFR-TST-08). The specs say which controls exist and which event
/// each fires; the machine says where that event goes. Neither is trusted
/// alone: a control that fires an event the machine ignores is reported.
class WalkResult {
  WalkResult(
    this.paths,
    this.problems,
    this.reached,
    this.tapsToBlock,
    this.taps,
  );

  /// Fewest taps from Start to each reachable screen.
  final Map<ScreenId, int> taps;

  /// Fewest taps from Start to pressing the control [id]: the taps to reach the
  /// screen that declares it, plus the press itself (NFR-TST-11). Null when no
  /// screen declares it or its screen is unreachable.
  int? tapsToPress(String id, Map<ScreenId, ScreenSpec> specs) {
    for (final spec in specs.values) {
      if (spec.inputs.any((i) => i.id == id)) {
        final to = taps[spec.id];
        return to == null ? null : to + 1;
      }
    }
    return null;
  }

  /// Every simple path from Start back to Start (or out of the app).
  final List<List<ScreenId>> paths;
  final List<String> problems;
  final Set<ScreenId> reached;

  /// Fewest taps from Start to the locked block.
  final int tapsToBlock;

  int requiredOn(List<ScreenId> path, Map<ScreenId, ScreenSpec> specs) {
    var n = 0;
    for (final id in path.toSet()) {
      n += specs[id]!.inputs.where((i) => i.required).length;
    }
    return n;
  }
}

/// A due sentence for the re-ask controls. The queue is chosen outside the
/// machine, so the walk supplies one in the variants where it matters.
final _sampleEntry = LedgerEntry.create(
  createdAtMs: 0,
  text: 'sample',
  planSnapshot: 'sample',
);

FlowEvent sampleEvent(FlowEventKind kind, {bool due = false}) => switch (kind) {
      FlowEventKind.attemptSubmitted => const AttemptSubmitted('sample'),
      FlowEventKind.reaskSkipped => const ReAskSkipped(),
      FlowEventKind.skipThese => const SkipThese(),
      FlowEventKind.markRemembered => const MarkRemembered(),
      FlowEventKind.markNotRemembered => const MarkNotRemembered(),
      FlowEventKind.reaskNext => const ReAskNext(),
      FlowEventKind.begin => const Begin('sample'),
      FlowEventKind.planConfirmed => const PlanConfirmed('sample'),
      FlowEventKind.planSkipped => const PlanSkipped(),
      FlowEventKind.blockFinished =>
        BlockFinished(reAsks: due ? [_sampleEntry] : const []),
      FlowEventKind.sentenceSaved => const SentenceSaved('sample'),
      FlowEventKind.nothingComesToMind => const NothingComesToMind(),
      FlowEventKind.closingSkipped => const ClosingSkipped(),
      FlowEventKind.pauseBlock => const PauseBlock(),
      FlowEventKind.resumeBlock => const ResumeBlock(),
      FlowEventKind.endBlock =>
        EndBlock(reAsks: due ? [_sampleEntry] : const []),
      FlowEventKind.reentrySkipped => const ReentrySkipped(),
      FlowEventKind.openBreathing => const OpenBreathing(),
      FlowEventKind.openSettings => const OpenSettings(),
      FlowEventKind.openLedger => const OpenLedger(),
      FlowEventKind.openWhy => const OpenWhy(),
      FlowEventKind.chooseAgeBand => const AgeBandChosen('16-18'),
      FlowEventKind.deleteAll => const DeleteAll(),
      FlowEventKind.exit => const Exit(),
    };

/// The card exists in a repeat session and not in a first one (FR-OPN-01), so
/// every control is tried in both situations.
const _sampleCard = ReentryCard(sentence: 'sample', writtenAtMs: 0);

class Edge {
  const Edge(this.from, this.to, this.control, this.leavesApp);

  final ScreenId from;
  final ScreenId to;
  final String control;
  final bool leavesApp;
}

/// Every transition the specs let a person take, as seen by the machine.
List<Edge> edgesOf(Map<ScreenId, ScreenSpec> specs, List<String> problems) {
  final edges = <Edge>[];
  for (final spec in specs.values) {
    final controls = <(String, FlowEventKind)>[
      for (final i in spec.inputs)
        if (i.fires != null) (i.id, i.fires!),
      for (final e in spec.exits) (e.id, FlowEventKind.exit),
    ];
    for (final (id, kind) in controls) {
      var moved = false;
      for (final card in <ReentryCard?>[null, _sampleCard]) {
        for (final due in [false, true]) {
          final step = SessionFlow.transition(
            FlowState(
              screen: spec.id,
              planText: 'sample',
              card: card,
              reAsks: due ? [_sampleEntry] : const [],
            ),
            sampleEvent(kind, due: due),
          );
          final leaves = step.effects.any((e) => e is LeaveApp);
          if (step.state.screen == spec.id && !leaves) continue;
          moved = true;
          final edge = Edge(spec.id, step.state.screen, id, leaves);
          final seen = edges.any(
            (e) => e.from == edge.from && e.to == edge.to && e.control == id,
          );
          if (!seen) edges.add(edge);
        }
      }
      if (!moved) {
        problems.add('${spec.id.name}: control "$id" fires $kind, which the '
            'machine ignores here');
      }
    }
  }
  return edges;
}

/// The age picker (FR-AGE-03) exists only behind a flag. With the flag off it
/// is not a screen a person can reach; with it on it is the app's first screen
/// and leads to Start.
WalkResult walk(Map<ScreenId, ScreenSpec> specs, {bool agePicker = false}) {
  final problems = <String>[];
  final ids = [
    for (final id in ScreenId.values)
      if (id != ScreenId.agePicker || agePicker) id,
  ];
  for (final id in ids) {
    final spec = specs[id];
    if (spec == null) {
      problems.add('${id.name}: no screen spec declared');
    } else {
      problems.addAll(spec.problems());
    }
  }
  final edges = [
    for (final e in edgesOf(specs, problems))
      if (agePicker || e.from != ScreenId.agePicker) e,
  ];

  final paths = <List<ScreenId>>[];
  void dfs(ScreenId at, List<ScreenId> path) {
    for (final e in edges.where((e) => e.from == at)) {
      if (e.leavesApp || e.to == ScreenId.start) {
        paths.add([...path, if (!e.leavesApp) e.to]);
      } else if (!path.contains(e.to)) {
        dfs(e.to, [...path, e.to]);
      }
    }
  }

  dfs(ScreenId.start, [ScreenId.start]);
  if (agePicker) dfs(ScreenId.agePicker, [ScreenId.agePicker]);

  // Breadth-first for the shortest way to the block. The picker, when it is
  // on, is where the app opens, so it is a root as well.
  final dist = <ScreenId, int>{ScreenId.start: 0};
  final queue = [ScreenId.start];
  if (agePicker) {
    dist[ScreenId.agePicker] = 0;
    queue.add(ScreenId.agePicker);
  }
  while (queue.isNotEmpty) {
    final at = queue.removeAt(0);
    for (final e in edges.where((e) => e.from == at && !e.leavesApp)) {
      if (!dist.containsKey(e.to)) {
        dist[e.to] = dist[at]! + 1;
        queue.add(e.to);
      }
    }
  }
  for (final id in ids) {
    if (!dist.containsKey(id)) problems.add('${id.name}: not reachable');
  }
  return WalkResult(
    paths,
    problems,
    dist.keys.toSet(),
    dist[ScreenId.block] ?? -1,
    dist,
  );
}

/// Fails when any path needs more than two required inputs (CON-11).
void assertCeiling(WalkResult r, Map<ScreenId, ScreenSpec> specs) {
  for (final p in r.paths) {
    final n = r.requiredOn(p, specs);
    if (n > 2) {
      throw StateError(
        'path ${p.map((s) => s.name).join(' > ')} needs $n required inputs',
      );
    }
  }
}
