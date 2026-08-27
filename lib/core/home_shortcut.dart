import 'package:home_widget/home_widget.dart';

/// The home-screen widget's data, pushed from Dart.
///
/// The widget is the shortest path that exists between "I should start" and
/// starting. Duolingo's version is a one-tap re-entry point that keeps the
/// habit visible without requiring an app open, and it is the reason a lot of
/// their sessions happen at all. Align's does the same job with less on it:
/// one line — the last thing you wrote — and a tap that opens Quick Ready.
///
/// It deliberately shows **no timer, no count and no streak**. A widget with a
/// number on it is a widget that can make somebody feel behind while they are
/// looking at their photos.
///
/// The Kotlin side lives in `platform/android/`. Everything here degrades to
/// nothing if the platform side is absent, which is the state of a fresh
/// `flutter create .`.
class HomeShortcut {
  static const _group = 'group.align';
  static const _androidName = 'AlignWidgetProvider';

  static const keyLine = 'align_widget_line';
  static const keyLabel = 'align_widget_label';

  static Future<void> init() async {
    try {
      await HomeWidget.setAppGroupId(_group);
    } catch (_) {
      // iOS-only concept, and not fatal anywhere.
    }
  }

  /// Push the one line the widget shows. Called after every commit and every
  /// closing retrieval, so what is on the home screen is never stale.
  static Future<void> push({required String line, required String label}) async {
    try {
      await HomeWidget.saveWidgetData<String>(keyLine, line);
      await HomeWidget.saveWidgetData<String>(keyLabel, label);
      await HomeWidget.updateWidget(
        name: _androidName,
        androidName: _androidName,
        iOSName: 'AlignWidget',
      );
    } catch (_) {
      // No widget installed, or no platform side. Nothing to report.
    }
  }

  /// Whether this **cold** launch came from the widget. The caller uses it to
  /// skip straight to Quick Ready instead of resuming the last protocol.
  static Future<bool> launchedFromWidget() async {
    try {
      return _isQuick(await HomeWidget.initiallyLaunchedFromHomeWidget());
    } catch (_) {
      return false;
    }
  }

  /// Taps that arrive while Align is already in memory.
  ///
  /// Without this the widget only works on a cold start, which is the *rarer*
  /// case: Android keeps a recently-used app resident for a long time, so the
  /// second tap of the day would silently drop the person on whatever screen
  /// they left behind. A one-tap entry point that works one time in three is
  /// worse than none, because it teaches people it does not work.
  static Stream<bool> get clicks {
    try {
      return HomeWidget.widgetClicked.map(_isQuick).where((hit) => hit);
    } catch (_) {
      return const Stream<bool>.empty();
    }
  }

  static bool _isQuick(Uri? uri) => uri != null && uri.host == 'quick';
}
