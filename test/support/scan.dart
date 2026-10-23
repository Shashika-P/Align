import 'dart:io';

/// Source scanners shared by the enforcing tests. They read files; they never
/// run app code.

/// Every `.dart` file under [dir], sorted. Empty when [dir] does not exist yet,
/// so a layer rule holds vacuously before its folder is created.
List<File> dartFilesUnder(String dir) {
  final d = Directory(dir);
  if (!d.existsSync()) return const [];
  return d
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
}

/// `lib/core/clock.dart` whatever the platform separator.
String relativePath(File f) => f.path.replaceAll(r'\', '/');

/// Source with `//` and `/* */` comments removed. String literals are kept
/// (and respected, so `'http://x'` is not cut at `//`).
String stripComments(String src) => _strip(src, keepStrings: true);

/// Source with comments removed and the inside of string literals emptied.
String stripCommentsAndStrings(String src) => _strip(src, keepStrings: false);

String _strip(String src, {required bool keepStrings}) {
  final out = StringBuffer();
  var i = 0;
  final n = src.length;
  while (i < n) {
    final c = src[i];
    if (c == '/' && i + 1 < n && src[i + 1] == '/') {
      while (i < n && src[i] != '\n') {
        i++;
      }
    } else if (c == '/' && i + 1 < n && src[i + 1] == '*') {
      i += 2;
      while (i + 1 < n && !(src[i] == '*' && src[i + 1] == '/')) {
        i++;
      }
      i += 2;
    } else if (c == "'" || c == '"') {
      final raw = i > 0 && src[i - 1] == 'r';
      final triple = src.startsWith(c * 3, i);
      final q = triple ? c * 3 : c;
      final start = i;
      i += q.length;
      while (i < n) {
        if (!raw && src[i] == r'\') {
          i += 2;
          continue;
        }
        if (src.startsWith(q, i)) {
          i += q.length;
          break;
        }
        i++;
      }
      out.write(keepStrings ? src.substring(start, i.clamp(0, n)) : '""');
    } else {
      out.write(c);
      i++;
    }
  }
  return out.toString();
}

/// The `import` and `export` URIs of a file, comments ignored.
List<String> importsOf(File f) {
  final code = stripComments(f.readAsStringSync());
  return RegExp(
    r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  ).allMatches(code).map((m) => m.group(1)!).toList();
}

/// Whether the relative import [importPath] written in [from] lands inside
/// [dir] (for example `lib/domain`).
bool resolvesInside(File from, String importPath, String dir) {
  if (importPath.contains(':')) return false;
  final parts = relativePath(from).split('/')..removeLast();
  for (final seg in importPath.split('/')) {
    if (seg == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else if (seg != '.' && seg.isNotEmpty) {
      parts.add(seg);
    }
  }
  final resolved = parts.join('/');
  return resolved == dir || resolved.startsWith('$dir/');
}

/// `DateTime.now()` or any `Timer` construction, outside comments and strings.
bool usesWallClockOrTimer(String src) {
  final code = stripCommentsAndStrings(src);
  return RegExp(r'DateTime\.now\(|\bTimer(\.periodic)?\(').hasMatch(code);
}

const _denied = {
  'streak', 'streaks', 'xp', 'coin', 'coins', 'league', 'leagues', //
  'badge', 'badges', 'leaderboard', 'leaderboards',
};

/// Identifiers (split into words at camelCase and underscores) that name a
/// streak, XP, coin, league, badge or leaderboard construct. Comments and
/// string text are ignored.
List<String> denylistedIdentifiers(String src) {
  final code = stripCommentsAndStrings(src);
  final found = <String>{};
  for (final m in RegExp(r'[A-Za-z_][A-Za-z0-9_]*').allMatches(code)) {
    final id = m.group(0)!;
    final words = id
        .replaceAllMapped(
          RegExp(r'([a-z0-9])([A-Z])'),
          (g) => '${g[1]}_${g[2]}',
        )
        .toLowerCase()
        .split('_');
    if (words.any(_denied.contains)) found.add(id);
  }
  return found.toList()..sort();
}

/// The `static const` names declared in the legacy `S` table.
Set<String> scanLegacyStringKeys(File f) => RegExp(
      r'static const (?:String )?(\w+)\s*=',
    ).allMatches(f.readAsStringSync()).map((m) => m.group(1)!).toSet();

final _rendered = <RegExp>[
  RegExp(r'''Text\(\s*(?:const\s+)?r?['"]'''),
  RegExp(
    r'''\b(hintText|labelText|helperText|tooltip|semanticsLabel|semanticLabel|label|errorText)\s*:\s*r?['"]''',
  ),
];

/// Text literals handed to widgets in [src] (FR-CPY-02). Ids and keys are not
/// text and are not matched.
List<String> scanRenderedLiteralsIn(String src, [String file = '<source>']) {
  final code = stripComments(src);
  return [
    for (final re in _rendered)
      for (final m in re.allMatches(code)) '$file: ${m.group(0)}',
  ];
}

List<String> scanRenderedLiterals(String dir) => [
      for (final f in dartFilesUnder(dir))
        ...scanRenderedLiteralsIn(f.readAsStringSync(), relativePath(f)),
    ];

/// The files reachable from [root] by following `import` and `export`.
/// `package:align/...` and relative imports are followed; other packages and
/// `dart:` libraries are not.
Set<String> reachableFrom(String root) {
  final seen = <String>{};
  final queue = [root];
  while (queue.isNotEmpty) {
    final path = queue.removeLast();
    if (!seen.add(path)) continue;
    final f = File(path);
    if (!f.existsSync()) continue;
    for (final i in importsOf(f)) {
      final target = resolveImport(path, i);
      if (target != null) queue.add(target);
    }
  }
  return seen;
}

/// The repo-relative path an import points at, or null for a library outside
/// `lib/` (SDK and other packages).
String? resolveImport(String fromPath, String import) {
  if (import.startsWith('package:align/')) {
    return 'lib/${import.substring('package:align/'.length)}';
  }
  if (import.contains(':')) return null;
  final parts = fromPath.split('/')..removeLast();
  for (final seg in import.split('/')) {
    if (seg == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else if (seg != '.' && seg.isNotEmpty) {
      parts.add(seg);
    }
  }
  return parts.join('/');
}
