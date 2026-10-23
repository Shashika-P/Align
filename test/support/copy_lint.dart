import 'package:align/core/copy.dart';

/// The copy-lint (NFR-CPY-01, ARC-04). Rules and tags are defined in
/// `docs/COPY_STATEMENTS.md`.
class LintItem {
  const LintItem({required this.key, required this.text, required this.tag});

  factory LintItem.fromEntry(CopyEntry e) =>
      LintItem(key: e.key, text: e.text, tag: e.tag.id);

  final String key;
  final String text;

  /// Null means untagged.
  final String? tag;
}

class CopyLint {
  const CopyLint._();

  /// `ps10` (research statements) is absent on purpose.
  static final allowedTags = PsTag.values.map((t) => t.id).toSet();

  /// INV-4 (judging) and INV-7 (performance claims).
  static final _banned = <RegExp>[
    RegExp(r'\bfail', caseSensitive: false),
    RegExp(r'\bwrong\b', caseSensitive: false),
    RegExp(r'\bmiss(ed|es)?\b', caseSensitive: false),
    RegExp(r'\blost\b', caseSensitive: false),
    RegExp(r'\bscor(e|es|ed|ing)\b', caseSensitive: false),
    RegExp(r'\bstreaks?\b', caseSensitive: false),
    RegExp(r'\bpoints?\b', caseSensitive: false),
    RegExp(r'\brank', caseSensitive: false),
    RegExp(r'\bmust\b', caseSensitive: false),
    RegExp(r'\blazy\b', caseSensitive: false),
    RegExp(r'\bprocrastinat', caseSensitive: false),
    RegExp(r'\btrain(s|ed|ing|er)?\b', caseSensitive: false),
    RegExp(r'\bimprove your\b', caseSensitive: false),
    RegExp(r'\bsharper\b', caseSensitive: false),
    RegExp(r'\bboost', caseSensitive: false),
    RegExp(r'\breflexes\b', caseSensitive: false),
    RegExp(r'\benhance your\b', caseSensitive: false),
  ];

  /// CON-14: no effect size, citation or research statement.
  static final _research = <RegExp>[
    RegExp(r'\b(d|g|r|p|CI)\s*[=<>]\s*-?\d'),
    RegExp(r'\bet al\b', caseSensitive: false),
    RegExp(r'\bstud(y|ies)\b', caseSensitive: false),
    RegExp(r'\bresearch\b', caseSensitive: false),
    RegExp(r'\bevidence\b', caseSensitive: false),
  ];

  /// NFR-CPY-02: topics the app never speaks about (RMV-01, 02, 05, 06, 09, 12,
  /// 14). Whole-word patterns on purpose: `\battention span\b`, never a bare
  /// substring, so ordinary words are not caught by accident. The map key names
  /// the topic in a failure message.
  static final prohibitedTopics = <String, RegExp>{
    'physiology': RegExp(
      r'\bHRV\b|heart[- ]rate variability|\bvagal\b|nervous system|'
      r'breaths? per minute|\bparasympathetic\b',
      caseSensitive: false,
    ),
    'chemistry': RegExp(
      r'\b(dopamine|BDNF|cortisol|acetylcholine|adrenaline|serotonin)\b',
      caseSensitive: false,
    ),
    'phone presence': RegExp(
      r'brain drain|\bphone (nearby|presence)\b|'
      r'presence of (a|your) (smart)?phone',
      caseSensitive: false,
    ),
    'caffeine, sleep or exercise prescription': RegExp(
      r'\bcaffeine\b|\bcut-?off hour\b|\b(get|enough|good|more) sleep\b|'
      r'\bsleep (hours|schedule|well|enough)\b|'
      r'\bexercis(e|ing) (before|daily|every|first)\b',
      caseSensitive: false,
    ),
    'attention span': RegExp(
      r'\battention spans?\b|\bage in minutes\b',
      caseSensitive: false,
    ),
    'proof or consolidation': RegExp(
      r'scientifically|\bproven\b|\bconsolidat(e|es|ion)\b',
      caseSensitive: false,
    ),
    'focus or calm for exams': RegExp(
      r'\b(focus|calm|relax(ed)?)\b.{0,20}\bexams?\b|'
      r'\bexams?\b.{0,20}\b(focus|calm)\b',
      caseSensitive: false,
    ),
    'comparison with others': RegExp(
      r'other students|other people|than others|compared (to|with)|'
      r'\bpeers\b|\bclassmates\b',
      caseSensitive: false,
    ),
    'worry or anxiety': RegExp(
      r'\bworr(y|ies|ied)\b|\banxi(ety|ous)\b',
      caseSensitive: false,
    ),
    'task-switching research': RegExp(
      r'task[- ]switch|switch cost|attention residue|\bresidue\b|'
      r'\bRogers\b|\bMonsell\b|\bLeroy\b|\bMaister\b',
      caseSensitive: false,
    ),
  };

  /// [literal] with every `${...}` interpolation removed. A null-assertion `!`
  /// in there is code, not copy.
  static String stripInterpolations(String literal) {
    final out = StringBuffer();
    var i = 0;
    while (i < literal.length) {
      if (literal.startsWith(r'${', i)) {
        var depth = 1;
        i += 2;
        while (i < literal.length && depth > 0) {
          if (literal[i] == '{') depth++;
          if (literal[i] == '}') depth--;
          i++;
        }
      } else {
        out.write(literal[i]);
        i++;
      }
    }
    return out.toString();
  }

  static bool hasExclamation(String literal) =>
      stripInterpolations(literal).contains('!');

  static List<String> check(Iterable<LintItem> items) {
    final problems = <String>[];
    for (final item in items) {
      final where = '${item.key} "${item.text}"';
      final tag = item.tag;
      if (tag == null) {
        problems.add('$where: untagged');
      } else if (!allowedTags.contains(tag)) {
        problems.add('$where: tag "$tag" is not allowed');
      }
      if (hasExclamation(item.text)) {
        problems.add('$where: exclamation mark');
      }
      for (final re in _banned) {
        if (re.hasMatch(item.text)) {
          problems.add('$where: banned word /${re.pattern}/');
        }
      }
      for (final re in _research) {
        if (re.hasMatch(item.text)) {
          problems.add('$where: research or effect-size pattern');
        }
      }
      prohibitedTopics.forEach((topic, re) {
        if (re.hasMatch(item.text)) {
          problems.add('$where: prohibited topic ($topic)');
        }
      });
      if (tag == 'label') {
        final words = item.text.trim().split(RegExp(r'\s+'));
        if (words.length > 3) problems.add('$where: label longer than 3 words');
        if (RegExp(r'[.:;?]').hasMatch(item.text)) {
          problems.add('$where: label is a sentence');
        }
      }
    }
    return problems;
  }
}
