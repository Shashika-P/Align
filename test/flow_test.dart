import 'dart:io';

import 'package:align/core/intent_router.dart';
import 'package:align/core/ledger.dart';
import 'package:align/core/protocol.dart';
import 'package:align/core/recents.dart';
import 'package:align/core/settings.dart';
import 'package:align/core/store.dart';
import 'package:align/core/strings.dart';
import 'package:align/ui/start_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The v6 rule, made enforceable.
///
/// > **Two required interactions. One before the work, one after.**
///
/// Before v6 the app asked for thirty-four elements before a single minute of
/// study — every one defensible on its own, every one added by a release that
/// never removed anything. That is not a psychology problem, it is an
/// arithmetic one, and arithmetic can be tested.
///
/// "Required" means an element you must engage with to reach the next state. A
/// pre-filled field you can leave alone is not required. An offer you can
/// ignore is not required.
void main() {
  late ProtocolRepository repository;
  late IntentRouter router;

  setUpAll(() {
    repository = ProtocolRepository.parse(
      File('assets/data/protocols.json').readAsStringSync(),
    );
    router = IntentRouter.parse(
      File('assets/data/taxonomy.json').readAsStringSync(),
    );
  });

  Future<Protocol?> pumpStart(
    WidgetTester tester, {
    String? lastTarget,
    String? type,
  }) async {
    final store = MemoryStore();
    final recents = Recents(store);
    if (lastTarget != null) await recents.setLastTarget(lastTarget, 1000);
    Protocol? begun;

    await tester.pumpWidget(
      MaterialApp(
        home: StartScreen(
          repository: repository,
          router: router,
          recents: recents,
          settings: Settings(store),
          ledger: Ledger(store),
          nowMs: 1000,
          onBegin: (p, _) => begun = p,
        ),
      ),
    );
    // Not pumpAndSettle: the background drifts continuously, so settling would
    // wait forever even though nothing is blocking.
    await tester.pump(const Duration(milliseconds: 600));

    if (type != null) {
      await tester.enterText(find.byType(TextField), type);
      await tester.pump();
    }
    await tester.tap(find.text(S.startBegin));
    await tester.pump();
    return begun;
  }

  group('one required interaction before the work', () {
    testWidgets('Begin on an untouched screen still starts something',
        (tester) async {
      // The single most important assertion in this file. Nobody is ever
      // stalled at the door — an empty field is not an error state, it means
      // the generic seventy-five seconds is the right answer.
      final begun = await pumpStart(tester);
      expect(begun, isNotNull);
      expect(begun!.id, 'quick_ready');
    });

    testWidgets('the field remembers, so the common case is one press',
        (tester) async {
      // This replaced a resume card that started a protocol on its own after
      // 1.5 seconds. Same continuity, no ambush: nothing runs until asked.
      final begun = await pumpStart(tester, lastTarget: 'calculus past paper');
      expect(begun?.id, 'study_problem_sets');
    });

    testWidgets('typing routes without ever showing a menu', (tester) async {
      final begun = await pumpStart(tester, type: 'indoor cricket');
      expect(begun?.id, 'cricket_batting');
    });

    testWidgets('the start screen offers exactly one primary action',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StartScreen(
            repository: repository,
            router: router,
            recents: Recents(MemoryStore()),
            settings: Settings(MemoryStore()),
            ledger: Ledger(MemoryStore()),
            nowMs: 1000,
            onBegin: (_, __) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));

      // One field, one Begin, one way to the library, one settings dot. Four
      // elements, one of them required. The screen this replaced had
      // twenty-one.
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(S.startBegin), findsOneWidget);
      expect(find.text(S.startLibrary), findsOneWidget);
      expect(find.byType(IconButton), findsOneWidget);
    });
  });

  group('the screens v6 removed stay removed', () {
    // A source-level guard, because the failure mode is somebody restoring one
    // of these in six months without reading `docs/FLOW_V6.md` first. Each was
    // deleted for a specific reason, recorded here so the reason survives
    // longer than the memory of it.
    const gone = {
      'lib/ui/picker_screen.dart':
          'six rows leading to two lists of eleven, in front of everybody',
      'lib/ui/mood_view.dart':
          'three questions asked before anybody had done anything',
      'lib/ui/handoff_view.dart':
          'ten elements at the moment somebody is closest to starting',
    };

    for (final entry in gone.entries) {
      test('${entry.key} is gone — ${entry.value}', () {
        expect(
          File(entry.key).existsSync(),
          isFalse,
          reason: 'restored without reading docs/FLOW_V6.md',
        );
      });
    }

    test('nothing in the app still reaches for them', () {
      final offenders = <String>[];
      for (final f in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))) {
        final src = f.readAsStringSync();
        for (final name in ['HandoffView', 'PickerScreen', 'MoodView']) {
          if (src.contains('$name(')) offenders.add('${f.path}: $name');
        }
      }
      expect(offenders, isEmpty, reason: offenders.join('\n'));
    });
  });

  group('every state change is announced in both channels', () {
    // The warm-up requires no taps from end to end. With nothing asked of the
    // person, silence and stillness together read as a frozen app — so sound
    // and haptics are not decoration here, they are what makes a hands-off
    // phase legible. `docs/FLOW_V6.md` carries the full map.
    test('the paired cues all exist as audio files', () {
      const cues = [
        'enter', 'close', 'commit', 'settle', 'tick', 'cell',
        'breath_in', 'breath_out', 'sigh_top', 'lights_out',
      ];
      for (final cue in cues) {
        expect(
          File('assets/audio/$cue.wav').existsSync(),
          isTrue,
          reason: 'assets/audio/$cue.wav is missing',
        );
      }
    });

    test('enter and close are no longer sound-only', () {
      // Both were audio with no haptic until v6, which meant the two moments
      // that bracket the whole session — the warm-up opening and the door
      // closing — were the only ones the hand could not feel.
      final src = File('lib/core/haptics.dart').readAsStringSync();
      final enter = src.substring(src.indexOf('void enter()'));
      expect(
        enter.substring(0, enter.indexOf('}')).contains('HapticFeedback'),
        isTrue,
      );
      expect(src.contains('void latch()'), isTrue);
    });
  });
}
