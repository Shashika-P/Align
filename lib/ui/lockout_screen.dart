import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../lockout/lockout_service.dart';

/// The black screen.
///
/// Align does not block other apps and never claims to. What it does is remove
/// itself: for the length of the block there is no round to play, no menu, no
/// settings. The one app you can open right now is the one that will not help.
///
/// INV-5: the exit is always here, in plain words, with no guilt copy. An app
/// that traps its user is hostile, and a trap gets uninstalled the first time
/// real life happens.
class LockoutScreen extends StatefulWidget {
  const LockoutScreen({
    super.key,
    required this.lockout,
    required this.settings,
    required this.onEnded,
  });

  final LockoutService lockout;
  final Settings settings;
  final VoidCallback onEnded;

  @override
  State<LockoutScreen> createState() => _LockoutScreenState();
}

class _LockoutScreenState extends State<LockoutScreen> {
  static const _focusChannel = MethodChannel('align/focus');
  Timer? _tick;
  bool _justArrived = true;

  @override
  void initState() {
    super.initState();
    // The headline holds for six seconds, then the screen settles into the
    // quiet countdown. Nothing else ever happens here.
    Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => _justArrived = false);
    });
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!mounted) return;
      if (!widget.lockout.isLocked) {
        _tick?.cancel();
        widget.onEnded();
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _openFocusSettings() async {
    // Optional handoff to the OS: the actual silencing is done by the system,
    // with the user's own consent, where it belongs. Align asks for no
    // permissions of its own.
    try {
      await _focusChannel.invokeMethod<void>('openDoNotDisturb');
    } on PlatformException {
      // Not available on this device. Nothing to say about it.
    } on MissingPluginException {
      // Platform side not wired up. Same.
    }
  }

  Future<void> _endEarly() async {
    await widget.lockout.endEarly();
    widget.onEnded();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final left = widget.lockout.remaining();
    final minutes = (left.inSeconds / 60).ceil();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 900),
                switchInCurve: kAlignCurve,
                switchOutCurve: kAlignCurve,
                child: _justArrived
                    ? Column(
                        key: const ValueKey('headline'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(S.lockoutHeadline, style: t.displaySmall),
                          const SizedBox(height: 10),
                          Text(
                            S.fill(S.lockoutSee, {
                              'minutes': _phrase(minutes),
                            }),
                            style: t.bodyLarge?.copyWith(
                              color: Palette.neutral.textDim,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        key: const ValueKey('quiet'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.fill(S.lockoutRemaining, {
                              'minutes': _phrase(minutes),
                            }),
                            style: t.displaySmall?.copyWith(
                              color: Palette.neutral.textDim,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            S.lockoutNothingHere,
                            style: t.bodyMedium?.copyWith(
                              color: const Color(0xFF41474F),
                            ),
                          ),
                        ],
                      ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _openFocusSettings,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF6E767F),
                  padding: EdgeInsets.zero,
                ),
                child: Text(S.lockoutFocusMode, style: t.bodyMedium),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _endEarly,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF5A6169),
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  S.lockoutExit,
                  style: t.bodyMedium?.copyWith(
                    color: const Color(0xFF5A6169),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  String _phrase(int minutes) {
    if (minutes <= 1) return 'a minute';
    if (minutes < 60) return '$minutes minutes';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h hour${h > 1 ? 's' : ''}' : '${h}h ${m}m';
  }
}
