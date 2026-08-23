import 'dart:convert';

import 'first_moves.dart';

/// Which half of the app a protocol belongs to.
enum Track { study, sport, quick }

/// Every drill engine the loader will accept. Adding a sport is a content
/// edit; adding a *mechanic* is a code change, and this list is the boundary
/// between the two.
class DrillIds {
  static const breathPacer = 'breath_pacer';
  static const cyclicSigh = 'cyclic_sigh';
  static const spanPath = 'span_path';
  static const lightsOut = 'lights_out';
  static const occlusion = 'occlusion';
  static const pursuitHead = 'pursuit_head';
  static const goNoGo = 'go_no_go';
  static const multiObject = 'multi_object';
  static const tempoSync = 'tempo_sync';
  static const aimHold = 'aim_hold';
  static const intention = 'intention';

  /// The complete library. Eleven mechanics compose every protocol in the
  /// catalogue, and this set is the boundary that keeps a twelfth from being
  /// added by accident in a JSON file.
  static const all = <String>{
    breathPacer,
    cyclicSigh,
    spanPath,
    lightsOut,
    occlusion,
    pursuitHead,
    goNoGo,
    multiObject,
    tempoSync,
    aimHold,
    intention,
  };

  /// Drills that score trials, and therefore must obey INV-3 (end on a win).
  static const scored = <String>{
    spanPath,
    lightsOut,
    occlusion,
    goNoGo,
    multiObject,
    aimHold,
  };

  /// Drills that ask nothing of performance. A protocol made only of these is
  /// a Reset, and the stress branch relies on that being possible.
  static const restorative = <String>{breathPacer, cyclicSigh, intention};
}

/// One segment of a protocol.
class DrillSlot {
  const DrillSlot({
    required this.drillId,
    required this.ms,
    this.params = const {},
  });

  final String drillId;
  final int ms;
  final Map<String, dynamic> params;

  T param<T>(String key, T fallback) {
    final v = params[key];
    return v is T ? v : fallback;
  }

  factory DrillSlot.fromJson(Map<String, dynamic> json) => DrillSlot(
    drillId: json['drill'] as String,
    ms: json['ms'] as int,
    params: (json['params'] as Map<String, dynamic>?) ?? const {},
  );
}

/// A named, ordered warm-up. Protocols are **data**, not code — the whole
/// point of the v2 architecture. Ten sports and eight study modes are a JSON
/// file, not eighteen screens.
class Protocol {
  const Protocol({
    required this.id,
    required this.track,
    required this.name,
    required this.blurb,
    required this.totalMs,
    required this.slots,
  });

  final String id;
  final Track track;
  final String name;
  final String blurb;
  final int totalMs;
  final List<DrillSlot> slots;

  /// The intention slot, which every protocol has exactly one of.
  DrillSlot get intentionSlot =>
      slots.firstWhere((s) => s.drillId == DrillIds.intention);

  /// Which set of one-tap first moves this protocol offers, and which question
  /// the block earns at the end. Both are content decisions, so both live in
  /// the JSON beside the protocol they belong to.
  String get moveSet => intentionSlot.param<String>('moves', 'recall');
  String get closingKind => intentionSlot.param<String>('closing', 'recall');
  String? get moveHint {
    final h = intentionSlot.param<String>('hint', '');
    return h.isEmpty ? null : h;
  }

  /// True when nothing here measures the person. Used by the stress branch.
  bool get isRestorative =>
      slots.every((s) => DrillIds.restorative.contains(s.drillId));

  Duration get duration => Duration(milliseconds: totalMs);

  /// Where this slot begins, measured from protocol start.
  int slotStartMs(int index) {
    var t = 0;
    for (var i = 0; i < index; i++) {
      t += slots[i].ms;
    }
    return t;
  }

  /// Which slot is running at [elapsedMs], or null past the end.
  int? slotIndexAt(int elapsedMs) {
    var t = 0;
    for (var i = 0; i < slots.length; i++) {
      t += slots[i].ms;
      if (elapsedMs < t) return i;
    }
    return null;
  }

  factory Protocol.fromJson(Map<String, dynamic> json) => Protocol(
    id: json['id'] as String,
    track: Track.values.firstWhere(
      (t) => t.name == json['track'],
      orElse: () => Track.study,
    ),
    name: json['name'] as String,
    blurb: json['blurb'] as String? ?? '',
    totalMs: json['totalMs'] as int,
    slots: (json['slots'] as List<dynamic>)
        .map((s) => DrillSlot.fromJson(s as Map<String, dynamic>))
        .toList(),
  );
}

class ProtocolError implements Exception {
  ProtocolError(this.message);
  final String message;
  @override
  String toString() => 'ProtocolError: $message';
}

/// Loads and validates the protocol catalogue.
///
/// Validation is not defensive programming — it is where the invariants that
/// used to live in Dart constants now live, because the thing they constrain
/// moved into a JSON file that a future content edit could quietly break.
class ProtocolRepository {
  ProtocolRepository._(this._byId, this.ordered);

  final Map<String, Protocol> _byId;
  final List<Protocol> ordered;

  Protocol? byId(String id) => _byId[id];
  List<Protocol> forTrack(Track t) =>
      ordered.where((p) => p.track == t).toList();

  static ProtocolRepository parse(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw ProtocolError('root must be an object');
    }
    final list = decoded['protocols'];
    if (list is! List) throw ProtocolError('missing "protocols" array');

    final protocols = <Protocol>[];
    for (final raw in list) {
      if (raw is! Map<String, dynamic>) {
        throw ProtocolError('each protocol must be an object');
      }
      final p = Protocol.fromJson(raw);
      validate(p);
      protocols.add(p);
    }

    final byId = <String, Protocol>{};
    for (final p in protocols) {
      if (byId.containsKey(p.id)) {
        throw ProtocolError('duplicate protocol id "${p.id}"');
      }
      byId[p.id] = p;
    }
    return ProtocolRepository._(byId, protocols);
  }

  /// The rules a protocol must satisfy to ship.
  static void validate(Protocol p) {
    if (p.slots.isEmpty) {
      throw ProtocolError('${p.id}: has no slots');
    }
    if (p.totalMs <= 0) {
      throw ProtocolError('${p.id}: totalMs must be positive');
    }

    for (final s in p.slots) {
      if (!DrillIds.all.contains(s.drillId)) {
        throw ProtocolError('${p.id}: unknown drill "${s.drillId}"');
      }
      if (s.ms <= 0) {
        throw ProtocolError('${p.id}: slot "${s.drillId}" has no duration');
      }
    }

    // INV-1, generalised. A protocol declares its length and the slots must
    // account for all of it — a protocol that could quietly run long is a
    // protocol the user has to keep deciding about.
    final sum = p.slots.fold<int>(0, (a, s) => a + s.ms);
    if (sum != p.totalMs) {
      throw ProtocolError(
        '${p.id}: slots sum to ${sum}ms but totalMs is ${p.totalMs}ms',
      );
    }

    // The learning layer is content too, so it is validated like content.
    // A typo in "moves" would silently fall back to the generic set and the
    // maths protocol would start suggesting recall, which is precisely the
    // borrowing this app is not allowed to do.
    final intention = p.slots.last;
    final moves = intention.param<String>('moves', 'recall');
    if (!MoveSets.all.contains(moves)) {
      throw ProtocolError('${p.id}: unknown move set "$moves"');
    }
    const closings = {'recall', 'stuck', 'none'};
    final closing = intention.param<String>('closing', 'recall');
    if (!closings.contains(closing)) {
      throw ProtocolError('${p.id}: unknown closing question "$closing"');
    }

    // Every protocol ends by handing off. Without this a warm-up is just a
    // game, which is the one thing Align must never become.
    if (p.slots.last.drillId != DrillIds.intention) {
      throw ProtocolError('${p.id}: must end with the intention slot');
    }
    if (p.slots.where((s) => s.drillId == DrillIds.intention).length != 1) {
      throw ProtocolError('${p.id}: exactly one intention slot');
    }

    // INV-3, generalised: the last thing a person *does* must be winnable, so
    // a scored drill can never be the final act before the hand-off unless it
    // has room to serve its closing trial.
    final lastScored = p.slots.lastIndexWhere(
      (s) => DrillIds.scored.contains(s.drillId),
    );
    if (lastScored >= 0 && p.slots[lastScored].ms < 12000) {
      throw ProtocolError(
        '${p.id}: scored drill "${p.slots[lastScored].drillId}" needs at least '
        '12s so it can close on an easier trial',
      );
    }
  }
}
