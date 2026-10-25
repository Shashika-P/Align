import 'package:flutter/rendering.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:align/app.dart';
import 'package:align/core/copy.dart';
import 'package:align/domain/age_profile.dart';
import 'package:align/domain/ledger_entry.dart';
import 'package:align/domain/plan.dart';
import 'package:align/domain/screen_spec.dart';
import 'package:align/domain/session_controller.dart';
import 'package:align/ui/fx/effects.dart';
import 'package:align/ui/session/spec_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'deps.dart';
import 'fakes.dart';
import 'pixels.dart';

/// Loads Roboto from the Flutter SDK so measured text boxes and rendered images
/// are the real ones, not the test font's squares. Call from `setUpAll`.
Future<void> loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? 'C:/src/flutter';
  final dir = '$root/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final f in ['regular', 'medium', 'light', 'bold']) {
    final bytes = File('$dir/roboto-$f.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// One place the person can be, reached through the real app.
class TourStop {
  const TourStop(this.name, this.screen, {this.core = true, this.then});

  /// For failure messages.
  final String name;
  final ScreenId screen;

  /// On the core flow the owner listed for the text-scale and pseudo-locale
  /// checks (Start, Plan, re-entry card, block, paused, closing, re-ask,
  /// Ledger, Settings, About).
  final bool core;

  /// A tap that puts the screen in its other visible state (the second step of
  /// a delete).
  final String? then;
}

const tourStops = <TourStop>[
  TourStop('Start', ScreenId.start),
  TourStop('Plan', ScreenId.plan),
  TourStop('Re-entry card', ScreenId.reentry),
  TourStop('Breathing offer', ScreenId.breathing, core: false),
  TourStop('Block', ScreenId.block),
  TourStop('Paused', ScreenId.paused),
  TourStop('Re-ask', ScreenId.reask),
  TourStop('Reveal', ScreenId.reveal, core: false),
  TourStop('Closing', ScreenId.closing),
  TourStop('Ledger', ScreenId.ledger),
  TourStop(
    'Ledger, delete asked',
    ScreenId.ledger,
    core: false,
    then: 'ledger.delete',
  ),
  TourStop('Settings', ScreenId.settings),
  TourStop(
    'Settings, delete asked',
    ScreenId.settings,
    core: false,
    then: 'settings.deleteAll',
  ),
  TourStop('About', ScreenId.why),
  TourStop('Age picker', ScreenId.agePicker, core: false),
];

/// The real [AlignApp] over fakes, on a phone-sized view, with the OS settings
/// a check needs (text scale, reduce motion). Reaches every screen through the
/// controller, so what is drawn is what a person would see.
class Tour {
  Tour._(this.tester, this.controller, this.boundary, this.audio, this.haptics);

  final WidgetTester tester;
  final SessionController controller;
  final GlobalKey boundary;
  final FakeAudio audio;
  final FakeHaptics haptics;

  static const logicalSize = Size(360, 640);
  static final noon = DateTime.utc(2023, 11, 14, 12).millisecondsSinceEpoch;
  static const _day = 24 * 60 * 60 * 1000;

  static LedgerEntry _entry(String id, String text, int ageDays) => LedgerEntry(
        id: id,
        text: text,
        createdAtMs: noon - ageDays * _day,
        planSnapshot: 'read chapter two',
        rung: 1,
        lastAskedMs: null,
        nextEligibleMs: null,
      );

  /// Boots the app on a fresh set of fakes. The newest sentence is the one the
  /// re-entry card shows; the older one is due, so the re-ask screens exist.
  static Future<Tour> boot(
    WidgetTester tester, {
    double textScale = 1.0,
    bool osReduceMotion = false,
    bool settingsReduceMotion = false,
    bool agePicker = false,
    Size size = logicalSize,
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: osReduceMotion);
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });

    final audio = FakeAudio();
    final haptics = FakeHaptics();
    final ledger = InMemoryLedgerStore()
      ..entries.addAll([
        _entry('a', 'the product rule', 3),
        _entry('b', 'why the sum converges', 9),
      ]);
    final controller = SessionController(
      plans: InMemoryPlanStore(const LastPlan('read chapter two', 1)),
      ledger: ledger,
      blocks: InMemoryBlockStore(),
      eraser: InMemoryDataEraser(),
      lock: FakeScreenLock(),
      clock: StepClock(noon),
      audio: audio,
      haptics: haptics,
      profile: const AgeProfile(
        id: 'default',
        blockMinutes: 45,
        wordingSet: 'default',
        closingFormat: 'one_sentence',
        reAskCap: 2,
      ),
      neutralDefaultPlan: Copy.planNeutralDefault.text,
      onLeaveApp: () {},
      startOnAgePicker: agePicker,
    );
    await controller.load();

    final deps = TestDeps();
    if (settingsReduceMotion) await deps.settings.setReduceMotion(true);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: AlignApp(
          controller: controller,
          reduceMotion: settingsReduceMotion,
          deps: deps.deps,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    return Tour._(tester, controller, key, audio, haptics);
  }

  Future<void> _settle() => tester.pump(const Duration(milliseconds: 300));

  /// Walks from Start to [stop] and checks it arrived.
  ///
  /// [beforeArrival] runs just before the last pump, the one that builds the
  /// screen itself: a check that collects errors clears its list there so that
  /// the screens passed on the way are not blamed on this one.
  Future<void> goTo(TourStop stop, {VoidCallback? beforeArrival}) async {
    final c = controller;
    switch (stop.screen) {
      case ScreenId.start:
      case ScreenId.agePicker:
        break;
      case ScreenId.settings:
        await c.openSettings();
      case ScreenId.ledger:
        await c.openSettings();
        await c.openLedger();
      case ScreenId.why:
        await c.openSettings();
        await c.openWhy();
      case ScreenId.plan:
        await c.begin();
      default:
        await c.begin();
        await _settle();
        await c.confirmPlan(c.state.planText);
        await _settle();
        if (stop.screen == ScreenId.breathing) {
          await c.openBreathing();
        } else if (stop.screen != ScreenId.reentry) {
          await c.skipReentry();
          await _settle();
          switch (stop.screen) {
            case ScreenId.paused:
              await c.pauseBlock();
            case ScreenId.reask:
              await c.finishBlock();
            case ScreenId.reveal:
              await c.finishBlock();
              await _settle();
              await c.submitAttempt('something about it');
            case ScreenId.closing:
              await c.finishBlock();
              await _settle();
              await c.skipTheseReAsks();
            default:
              break;
          }
        }
    }
    beforeArrival?.call();
    await _settle();
    expect(c.state.screen, stop.screen, reason: stop.name);
    if (stop.then != null) {
      // The Ledger lists its entries from a future.
      await _settle();
      await _settle();
      await tapSpec(stop.then!);
    }
  }

  Future<void> tapSpec(String id) async {
    final target =
        find.byWidgetPredicate((w) => w is SpecControl && w.id == id);
    expect(target, findsWidgets, reason: id);
    await tester.ensureVisible(
      find.descendant(of: target.first, matching: find.byType(Press)),
    );
    await tester.tap(
      find.descendant(of: target.first, matching: find.byType(Press)),
    );
    await _settle();
  }

  /// The pixels of the current frame.
  Future<Pixels> pixels() async {
    final image = await capture();
    return (await tester.runAsync(() => Pixels.of(image)))!;
  }

  /// A rendered frame of the whole app at logical resolution.
  Future<ui.Image> capture({double pixelRatio = 1}) async {
    final boundary = this.boundary.currentContext!.findRenderObject()!
        as RenderRepaintBoundary;
    final image = (await tester.runAsync(
      () => boundary.toImage(pixelRatio: pixelRatio),
    ))!;
    return image;
  }
}

/// Every string in the registry lengthened by [factor] (the long pseudo-locale,
/// NFR-I18N-02). Words from the string itself are repeated, `{placeholders}` are
/// left alone, so the lengthened text still reads like the original's shape.
String Function(String) pseudoLong(double factor) => (text) {
      if (factor <= 1.0 || text.trim().isEmpty) return text;
      final target = (text.length * factor).ceil();
      final words = text
          .split(' ')
          .where((w) => w.isNotEmpty && !w.contains('{'))
          .toList();
      if (words.isEmpty) return text;
      final b = StringBuffer(text);
      var i = 0;
      while (b.length < target) {
        b.write(' ');
        b.write(words[i % words.length].toLowerCase());
        i++;
      }
      return b.toString();
    };
