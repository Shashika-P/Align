import 'package:flutter/material.dart';

import '../../domain/screen_spec.dart';
import '../../domain/session_controller.dart';
import '../../domain/session_flow.dart';
import 'block_screen.dart';
import 'breathing_screen.dart';
import 'closing_screen.dart';
import 'ledger_screen.dart';
import 'paused_screen.dart';
import 'plan_screen.dart';
import 'reask_screen.dart';
import 'reentry_screen.dart';
import 'settings_placeholder.dart';
import 'start_screen.dart';

/// Renders the state machine's current screen. It holds no flow logic: it maps
/// a [ScreenId] to a widget and turns the OS back gesture into the machine's
/// exit event. Nothing here pushes a route.
///
/// It also forwards the app being backgrounded to the controller as an
/// interruption (FR-OPN-03); what that means is the machine's to say.
class SessionHost extends StatefulWidget {
  const SessionHost({
    super.key,
    required this.controller,
    required this.reduceMotion,
  });

  final SessionController controller;
  final bool reduceMotion;

  @override
  State<SessionHost> createState() => _SessionHostState();
}

class _SessionHostState extends State<SessionHost> with WidgetsBindingObserver {
  SessionController get controller => widget.controller;
  bool get reduceMotion => widget.reduceMotion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A block restored after a kill opens on the paused screen: announce it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.announceReturn();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) controller.interrupt();
    // Back again: announce the paused screen the person now sees.
    if (state == AppLifecycleState.resumed) controller.announceReturn();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<FlowState>(
      stream: controller.states,
      initialData: controller.state,
      builder: (context, snapshot) {
        final state = snapshot.data ?? controller.state;
        // The person's setting, or the platform's own reduce-motion flag.
        final reduceMotion = this.reduceMotion ||
            (MediaQuery.maybeOf(context)?.disableAnimations ?? false);
        return PopScope(
          // On Start the OS back gesture leaves the app, as an exit should.
          // Everywhere else it is the machine's exit event.
          canPop: state.screen == ScreenId.start,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) controller.exit();
          },
          child: switch (state.screen) {
            ScreenId.start => StartScreen(
                controller: controller,
                savedText: state.savedText,
                reduceMotion: reduceMotion,
              ),
            ScreenId.plan => PlanScreen(
                controller: controller,
                prefill: state.planText,
                reduceMotion: reduceMotion,
              ),
            ScreenId.reentry => ReentryScreen(
                controller: controller,
                card: state.card!,
                planText: state.planText,
                reduceMotion: reduceMotion,
              ),
            ScreenId.breathing => BreathingScreen(
                controller: controller,
                reduceMotion: reduceMotion,
              ),
            ScreenId.block => BlockScreen(
                controller: controller,
                reduceMotion: reduceMotion,
              ),
            ScreenId.paused => PausedScreen(
                controller: controller,
                reason: state.pauseReason ?? PauseReason.interrupted,
                reduceMotion: reduceMotion,
              ),
            ScreenId.reask => ReaskScreen(
                key: ValueKey('reask.${state.currentReAsk!.id}'),
                controller: controller,
                entry: state.currentReAsk!,
                reduceMotion: reduceMotion,
              ),
            ScreenId.reveal => RevealScreen(
                controller: controller,
                entry: state.currentReAsk!,
                reduceMotion: reduceMotion,
              ),
            ScreenId.closing => ClosingScreen(
                controller: controller,
                reduceMotion: reduceMotion,
              ),
            ScreenId.settings => SettingsPlaceholder(
                controller: controller,
                reduceMotion: reduceMotion,
              ),
            ScreenId.ledger => LedgerScreen(
                controller: controller,
                reduceMotion: reduceMotion,
              ),
          },
        );
      },
    );
  }
}
