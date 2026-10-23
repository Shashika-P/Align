import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/legacy_lists.dart';
import 'support/scan.dart';

/// ARC-01, ARC-02, NFR-PRF-02, CL-09. Layers point inward; time goes through
/// the clock; the exclusion list for legacy files can only shrink.
void main() {
  group('layer rules', () {
    test('domain imports only dart core libraries and other domain files', () {
      final offences = <String>[];
      for (final f in dartFilesUnder('lib/domain')) {
        for (final i in importsOf(f)) {
          final ok = i.startsWith('dart:async') ||
              i.startsWith('dart:convert') ||
              i.startsWith('dart:math') ||
              i.startsWith('dart:collection') ||
              i.startsWith('dart:core') ||
              i.startsWith('dart:typed_data') ||
              (!i.contains(':') && resolvesInside(f, i, 'lib/domain'));
          if (!ok) offences.add('${f.path}: $i');
        }
      }
      expect(offences, isEmpty, reason: offences.join('\n'));
    });

    test('data imports only dart core, domain and data', () {
      final offences = <String>[];
      for (final f in dartFilesUnder('lib/data')) {
        for (final i in importsOf(f)) {
          final ok = i.startsWith('dart:async') ||
              i.startsWith('dart:convert') ||
              i.startsWith('dart:math') ||
              i.startsWith('dart:collection') ||
              i.startsWith('dart:core') ||
              (!i.contains(':') &&
                  (resolvesInside(f, i, 'lib/domain') ||
                      resolvesInside(f, i, 'lib/data')));
          if (!ok) offences.add('${f.path}: $i');
        }
      }
      expect(offences, isEmpty, reason: offences.join('\n'));
    });

    test('presentation (lib/ui/session) never reaches data or an adapter', () {
      const forbidden = [
        'package:shared_preferences',
        'package:audioplayers',
        'package:flutter_local_notifications',
        'package:home_widget',
        '/data/',
        '/platform/',
      ];
      final offences = <String>[];
      for (final f in dartFilesUnder('lib/ui/session')) {
        for (final i in importsOf(f)) {
          if (forbidden.any(i.contains)) offences.add('${f.path}: $i');
        }
      }
      expect(offences, isEmpty, reason: offences.join('\n'));
    });

    test('the copy registry is pure Dart', () {
      final offences = [
        for (final i in importsOf(File('lib/core/copy.dart')))
          if (i.startsWith('package:flutter') || i.startsWith('dart:ui')) i,
      ];
      expect(offences, isEmpty);
    });

    test('no navigation outside the state machine in new UI', () {
      final offences = <String>[];
      for (final f in dartFilesUnder('lib/ui/session')) {
        final code = stripComments(f.readAsStringSync());
        for (final bad in [
          'Navigator.',
          'MaterialPageRoute',
          'showDialog(',
          'showModalBottomSheet(',
          'GestureDetector(',
          'InkWell(',
        ]) {
          // `spec_control.dart` is the one place a raw gesture is allowed.
          if (f.path.endsWith('spec_control.dart') &&
              (bad == 'GestureDetector(' || bad == 'InkWell(')) {
            continue;
          }
          if (code.contains(bad)) offences.add('${f.path}: $bad');
        }
      }
      expect(offences, isEmpty, reason: offences.join('\n'));
    });
  });

  group('NFR-PRF-02: time goes through the clock', () {
    test('no DateTime.now() or Timer outside the clock and the exclusion list',
        () {
      final offences = <String>[];
      for (final f in dartFilesUnder('lib')) {
        final rel = relativePath(f);
        if (rel == 'lib/core/clock.dart') continue;
        if (legacyTimeViolators.contains(rel)) continue;
        if (usesWallClockOrTimer(f.readAsStringSync())) offences.add(rel);
      }
      expect(offences, isEmpty, reason: offences.join('\n'));
    });

    test('every excluded file still violates, so the list shrinks as they are '
        'fixed', () {
      final stale = <String>[];
      for (final rel in legacyTimeViolators) {
        final f = File(rel);
        if (!f.existsSync() || !usesWallClockOrTimer(f.readAsStringSync())) {
          stale.add(rel);
        }
      }
      expect(stale, isEmpty, reason: 'remove from legacy_lists.dart: $stale');
      expect(
        legacyTimeViolators.length,
        lessThanOrEqualTo(legacyTimeCeiling),
      );
    });

    test('the detector finds seeded violations and ignores comments', () {
      expect(usesWallClockOrTimer('final t = DateTime.now();'), isTrue);
      expect(usesWallClockOrTimer('Timer(d, f);'), isTrue);
      expect(usesWallClockOrTimer('Timer.periodic(d, f);'), isTrue);
      expect(usesWallClockOrTimer('// DateTime.now() is banned'), isFalse);
      expect(usesWallClockOrTimer('final c = clock.nowMillis();'), isFalse);
    });
  });
}
