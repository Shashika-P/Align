import 'package:flutter/material.dart';

import 'core/clock.dart';
import 'core/haptics.dart';
import 'core/settings.dart';
import 'core/store.dart';
import 'core/theme.dart';
import 'lockout/lockout_service.dart';
import 'ui/lockout_screen.dart';
import 'ui/protocol_screen.dart';
import 'ui/return_view.dart';

class AlignApp extends StatefulWidget {
  const AlignApp({
    super.key,
    required this.store,
    required this.clock,
    required this.settings,
    required this.lockout,
  });

  final KeyValueStore store;
  final Clock clock;
  final Settings settings;
  final LockoutService lockout;

  @override
  State<AlignApp> createState() => _AlignAppState();
}

class _AlignAppState extends State<AlignApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Align',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: AlignRoot(
        clock: widget.clock,
        settings: widget.settings,
        lockout: widget.lockout,
      ),
    );
  }
}

/// Decides what the user sees on a cold open. There is no menu — UX rule 1.
/// A menu is a decision, and the user came here because decisions are hard
/// right now.
class AlignRoot extends StatefulWidget {
  const AlignRoot({
    super.key,
    required this.clock,
    required this.settings,
    required this.lockout,
  });

  final Clock clock;
  final Settings settings;
  final LockoutService lockout;

  @override
  State<AlignRoot> createState() => _AlignRootState();
}

class _AlignRootState extends State<AlignRoot> {
  late Haptics _haptics;

  @override
  void initState() {
    super.initState();
    _haptics = Haptics(widget.settings);
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    if (widget.lockout.isLocked) {
      return LockoutScreen(
        lockout: widget.lockout,
        settings: widget.settings,
        onEnded: _refresh,
      );
    }
    if (widget.lockout.shouldAskDidItLand) {
      return ReturnView(lockout: widget.lockout, onAnswered: _refresh);
    }
    return ProtocolScreen(
      clock: widget.clock,
      settings: widget.settings,
      lockout: widget.lockout,
      haptics: _haptics,
      onBlockStarted: _refresh,
    );
  }
}
