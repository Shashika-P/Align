/// The policy object for band-dependent parameters (FR-AGE-01, FR-AGE-02,
/// ARC-03). One profile ships. Engines read these fields and never read a
/// person's details; the profile sets defaults only and decides nothing about
/// ability or access (FR-AGE-06).
library;

import 'dart:convert';

class AgeProfileError implements Exception {
  AgeProfileError(this.message);

  final String message;

  @override
  String toString() => 'AgeProfileError: $message';
}

class AgeProfile {
  const AgeProfile({
    required this.id,
    required this.blockMinutes,
    required this.wordingSet,
    required this.closingFormat,
    required this.reAskCap,
  });

  static const file = 'assets/data/age_profile.json';

  final String id;

  /// Session length. Not asked on the plan step (FR-PLN-04).
  final int blockMinutes;
  final String wordingSet;
  final String closingFormat;

  /// Re-asks per session (FR-LED-05, OD-05). Provisional: taken from the
  /// declared `steady` pace of the v7 build, and not evidence-based.
  final int reAskCap;

  /// Parses and validates the data file. Every error names the file and the
  /// field, so a bad content edit fails at load rather than on a phone.
  static AgeProfile parse(String source) {
    Never fail(String where, String why) =>
        throw AgeProfileError('$file: $where $why');

    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw AgeProfileError('$file: not valid JSON (${e.message})');
    }
    if (decoded is! Map<String, dynamic>) fail('root', 'must be an object');
    final list = decoded['profiles'];
    if (list is! List) fail('profiles', 'must be an array');
    if (list.length != 1) {
      fail('profiles', 'must hold exactly one profile, found ${list.length}');
    }
    final raw = list.single;
    if (raw is! Map<String, dynamic>) fail('profiles[0]', 'must be an object');

    String text(String key) {
      final v = raw[key];
      if (v is! String || v.trim().isEmpty) {
        fail('profiles[0].$key', 'must be a non-empty string');
      }
      return v;
    }

    int whole(String key, int min, int max) {
      final v = raw[key];
      if (v is! int || v < min || v > max) {
        fail('profiles[0].$key', 'must be a whole number from $min to $max');
      }
      return v;
    }

    return AgeProfile(
      id: text('id'),
      blockMinutes: whole('blockMinutes', 5, 240),
      wordingSet: text('wordingSet'),
      closingFormat: text('closingFormat'),
      reAskCap: whole('reAskCap', 0, 10),
    );
  }
}
