import 'dart:convert';

/// Turns "calculus problem set" into a protocol, on the device, in microseconds.
///
/// ## Why a field instead of a menu
///
/// Twenty-two protocols is a good library and a bad list. Someone standing in
/// a corridor with four minutes does not want to read twenty-two names and
/// decide which of them describes their afternoon; they already know what they
/// are about to do. Letting them say it is fewer decisions than letting them
/// choose, not more — this **replaces** the menu rather than sitting in front
/// of it.
///
/// ## What typing the target actually does
///
/// Not affect labelling. That literature is about naming *emotions* — the
/// amygdala effect depends on an affect word being present — and "Excel Solver
/// optimisation" contains none. Claiming otherwise would be the exact species
/// of overreach INV-7 exists to stop.
///
/// Three mechanisms that do apply, all already load-bearing elsewhere in this
/// app:
///
/// * **Masicampo & Baumeister.** An unfinished task keeps intruding — the
///   Zeigarnik effect — and what discharges the intrusion is *making a plan*,
///   not finishing the task. Their participants stopped being distracted by
///   the goal once they had written down how they would meet it. Typing the
///   target is the first half of that plan; the hand-off is the second.
/// * **Locke & Latham.** A specific goal outperforms "do your best". "Revise"
///   is do-your-best. "Laplace transforms, past paper 3" is a goal.
/// * **Gollwitzer.** The hand-off already asks for an if–then. It now has a
///   subject to attach to, carried through the warm-up in the person's own
///   words instead of being asked for twice.
///
/// ## The rules the matcher obeys
///
/// * **Word boundaries, never substrings.** `art` must not match `start`.
/// * **Longest match wins**, then weight, then file order. "problem set" beats
///   "reading" in *"read the problem set"* because it is more specific, and
///   specificity is the only signal available offline.
/// * **No match means no route.** It returns null and the list is shown. A
///   confident wrong guess is worse than a menu, because a menu cannot be
///   wrong — and every mis-route spends trust that the app needs at exactly
///   the moment it is being used.
/// * **Whatever it picks is shown and is one tap to change.** A router the
///   person cannot see or overrule is a router they cannot trust.
///
/// The whole thing is a few hundred string comparisons against a bundled
/// table. No network, no model, no latency, and nothing typed here leaves the
/// phone.
class IntentRouter {
  IntentRouter._(this.routes);

  final List<IntentRoute> routes;

  static IntentRouter parse(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw TaxonomyError('root must be an object');
    }
    final list = decoded['routes'];
    if (list is! List) throw TaxonomyError('missing "routes" array');

    final routes = <IntentRoute>[];
    final seen = <String, String>{};
    for (final raw in list) {
      if (raw is! Map<String, dynamic>) {
        throw TaxonomyError('each route must be an object');
      }
      final protocol = raw['protocol'];
      final any = raw['any'];
      if (protocol is! String || protocol.isEmpty) {
        throw TaxonomyError('a route has no protocol id');
      }
      if (any is! List || any.isEmpty) {
        throw TaxonomyError('$protocol: has no keywords');
      }
      final keywords = <String>[];
      for (final k in any) {
        if (k is! String) throw TaxonomyError('$protocol: non-string keyword');
        final norm = normalise(k).trim();
        if (norm.length < 2) {
          throw TaxonomyError('$protocol: keyword "$k" is too short to be safe');
        }
        // A keyword owned by two protocols is not a routing decision, it is a
        // coin flip that looks like one.
        final owner = seen[norm];
        if (owner != null && owner != protocol) {
          throw TaxonomyError('"$norm" is claimed by both $owner and $protocol');
        }
        seen[norm] = protocol;
        keywords.add(norm);
      }
      routes.add(IntentRoute(
        protocolId: protocol,
        weight: (raw['weight'] as int?) ?? 1,
        keywords: keywords,
      ),);
    }
    if (routes.isEmpty) throw TaxonomyError('no routes');
    return IntentRouter._(routes);
  }

  /// Every route must point at a protocol that exists. Checked at load, so a
  /// typo in the taxonomy is a startup failure rather than a dead field on a
  /// phone in a corridor.
  void validateAgainst(Set<String> protocolIds) {
    for (final r in routes) {
      if (!protocolIds.contains(r.protocolId)) {
        throw TaxonomyError('route points at unknown protocol "${r.protocolId}"');
      }
    }
  }

  int get keywordCount =>
      routes.fold(0, (sum, r) => sum + r.keywords.length);

  /// Lowercase, everything that is not a letter or digit becomes a space, runs
  /// of spaces collapse, and the result is padded with a space at each end.
  ///
  /// The padding is what makes a plain `contains` a word-boundary match: a
  /// keyword is searched for as `" calculus "`, so it cannot fire inside
  /// another word. That one detail is the difference between this being useful
  /// and it routing "start studying" to the racing grid.
  static String normalise(String input) {
    final buffer = StringBuffer(' ');
    var lastWasSpace = true;
    for (final rune in input.toLowerCase().runes) {
      final isWord = (rune >= 0x61 && rune <= 0x7a) || // a-z
          (rune >= 0x30 && rune <= 0x39); // 0-9
      if (isWord) {
        buffer.writeCharCode(rune);
        lastWasSpace = false;
      } else if (!lastWasSpace) {
        buffer.write(' ');
        lastWasSpace = true;
      }
    }
    if (!lastWasSpace) buffer.write(' ');
    return buffer.toString();
  }

  /// A second pass with a naive plural stripped off every token, so "reports"
  /// finds "report" without the table having to carry both.
  ///
  /// Deliberately crude, and safe because it is only ever an *extra* chance to
  /// match: the raw form is tried first, so "physics" still matches "physics"
  /// even though this turns it into "physic".
  static String singularise(String normalised) {
    final out = StringBuffer(' ');
    for (final token in normalised.trim().split(' ')) {
      if (token.isEmpty) continue;
      final trimmed = token.length > 3 && token.endsWith('s') && !token.endsWith('ss')
          ? token.substring(0, token.length - 1)
          : token;
      out
        ..write(trimmed)
        ..write(' ');
    }
    return out.toString();
  }

  /// The protocol this text asks for, or null if the text does not say.
  RouteMatch? route(String input) {
    if (input.trim().isEmpty) return null;
    final haystack = normalise(input);
    final singular = singularise(haystack);

    RouteMatch? best;
    var bestWords = 0;
    var bestLength = 0;
    var bestWeight = 0;

    for (final r in routes) {
      for (final keyword in r.keywords) {
        final needle = ' $keyword ';
        if (!haystack.contains(needle) && !singular.contains(needle)) continue;

        final words = keyword.split(' ').length;
        final length = keyword.length;
        // Specificity first. A two-word phrase beat a one-word hit because the
        // person said more, and saying more is the only evidence there is.
        final better = words > bestWords ||
            (words == bestWords && length > bestLength) ||
            (words == bestWords && length == bestLength && r.weight > bestWeight);
        if (best == null || better) {
          best = RouteMatch(protocolId: r.protocolId, keyword: keyword);
          bestWords = words;
          bestLength = length;
          bestWeight = r.weight;
        }
      }
    }
    return best;
  }
}

class IntentRoute {
  const IntentRoute({
    required this.protocolId,
    required this.weight,
    required this.keywords,
  });

  final String protocolId;
  final int weight;
  final List<String> keywords;
}

class RouteMatch {
  const RouteMatch({required this.protocolId, required this.keyword});

  final String protocolId;

  /// The words that decided it. Shown to the person, because a routing
  /// decision they can see is a routing decision they can correct.
  final String keyword;
}

class TaxonomyError implements Exception {
  TaxonomyError(this.message);
  final String message;
  @override
  String toString() => 'TaxonomyError: $message';
}
