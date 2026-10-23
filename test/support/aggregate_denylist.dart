/// CON-13: nothing persisted may be an aggregate, a figure that combines values
/// across entries or sessions. The check is on key names, split into words at
/// camelCase and underscores, so `sessionCount` and `total_minutes` are caught
/// and `firstSessionDone` is not.
library;

const _deniedWords = {
  'count', 'counts', 'total', 'totals', 'sum', 'avg', 'average', 'mean', //
  'median', 'min', 'max', 'longest', 'shortest', 'streak', 'rank', //
  'percentile', 'rate', 'tally', 'blocks',
};

List<String> aggregateKeys(Iterable<String> keys) {
  final out = <String>[];
  for (final key in keys) {
    final words = key
        .replaceAllMapped(
          RegExp(r'([a-z0-9])([A-Z])'),
          (m) => '${m[1]}_${m[2]}',
        )
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'));
    if (words.any(_deniedWords.contains)) out.add(key);
  }
  return out;
}
