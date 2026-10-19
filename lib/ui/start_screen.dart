import 'package:flutter/material.dart';

import '../core/intent_router.dart';
import '../core/ledger.dart';
import '../core/protocol.dart';
import '../core/recents.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';
import 'library_screen.dart';
import 'settings_screen.dart';

/// The whole entrance to the app: one field and one button.
///
/// ## What this replaced
///
/// A resume card that started a protocol on its own after 1.5 seconds, a picker
/// with six top-level rows leading to two lists of eleven, and a mood question
/// with three answers — twenty-one elements, all before the person had done
/// anything.
///
/// The resume card was the worst of them. **The app taking an action nobody
/// asked for is the single most confusing thing it did**, and "tap Change
/// within 1.5 seconds or something starts" is a trap dressed as a convenience.
/// The field below remembers instead: same continuity, no ambush.
///
/// ## The one required interaction
///
/// Press Begin. That is the entire contract.
///
/// * The field arrives **pre-filled with last time's answer**, so the common
///   case is pressing Begin and nothing else.
/// * An **empty** field is fine — it starts Quick Ready. Nobody is ever stalled
///   at the door, which has been the rule since v1 and was quietly broken by
///   every screen that sat in front of this one.
/// * The router reads the field and chooses the warm-up **silently**. Which of
///   twenty-two names describes somebody's afternoon is our problem, not
///   theirs, so the choice is stated under the field as a confirmation rather
///   than offered as a decision.
/// * For the person who does want to choose, the library is one line under the
///   button. One line, not a menu.
class StartScreen extends StatefulWidget {
  const StartScreen({
    super.key,
    required this.repository,
    required this.router,
    required this.recents,
    required this.settings,
    required this.ledger,
    required this.nowMs,
    required this.onBegin,
  });

  final ProtocolRepository repository;
  final IntentRouter router;
  final Recents recents;
  final Settings settings;
  final Ledger ledger;
  final int nowMs;

  /// The protocol to run, and the words the person typed. The text is carried
  /// through the warm-up and pre-fills nothing else — it *is* the goal, and
  /// asking for it a second time in the hand-off was duplication.
  final void Function(Protocol, String target) onBegin;

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  late final TextEditingController _target = TextEditingController(
    text: widget.recents.lastTargetIfFresh(widget.nowMs) ?? '',
  );
  RouteMatch? _match;

  @override
  void initState() {
    super.initState();
    _match = widget.router.route(_target.text);
  }

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  void _reroute(String text) =>
      setState(() => _match = widget.router.route(text));

  /// The routed protocol, or Quick Ready when nothing matched.
  ///
  /// Never null in practice and never blocking: an unmatched sentence is not an
  /// error, it just means the generic seventy-five seconds is the right answer.
  Protocol? get _chosen {
    final id = _match?.protocolId;
    return (id == null ? null : widget.repository.byId(id)) ??
        widget.repository.byId('quick_ready');
  }

  void _begin() {
    final p = _chosen;
    if (p == null) return;
    widget.onBegin(p, _target.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const palette = Palette.neutral;
    final reduce = widget.settings.reduceMotion ||
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    final chosen = _chosen;
    final recall = widget.recents.lastRecallIfFresh(widget.nowMs);

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        energy: 0.15,
        reduceMotion: reduce,
        child: SafeArea(
          child: Stack(
            children: [
              ListView(
                padding: EdgeInsets.fromLTRB(
                  32,
                  40,
                  32,
                  32 + MediaQuery.of(context).viewInsets.bottom,
                ),
                children: [
                  const SizedBox(height: 40),

                  // The one piece of evidence the app ever shows: something
                  // they produced, not something they attended.
                  if (recall != null) ...[
                    Arrive(
                      reduceMotion: reduce,
                      child: Text(
                        S.fill(S.continuityRecall, {'recall': '“$recall”'}),
                        style: t.bodyMedium?.copyWith(color: palette.textDim),
                      ),
                    ),
                    const SizedBox(height: 26),
                  ],

                  Arrive(
                    reduceMotion: reduce,
                    child: Text(S.startTitle, style: t.displaySmall),
                  ),
                  const SizedBox(height: 20),

                  Arrive(
                    delay: const Duration(milliseconds: 120),
                    reduceMotion: reduce,
                    child: _Field(
                      controller: _target,
                      palette: palette,
                      active: chosen != null,
                      onChanged: _reroute,
                      onSubmitted: (_) => _begin(),
                    ),
                  ),

                  const SizedBox(height: 14),
                  // A confirmation, not a choice. Small, dim, and it never asks
                  // anything — if it is wrong, changing the words above changes
                  // it, which is a more natural correction than a list.
                  if (chosen != null)
                    Text(
                      S.fill(S.startRoutedTo, {
                        'name': chosen.name,
                        'minutes': _duration(chosen.totalMs),
                      }),
                      style: t.bodyMedium?.copyWith(
                        color: palette.textDim.withValues(alpha: 0.7),
                      ),
                    ),

                  const SizedBox(height: 34),
                  Arrive(
                    delay: const Duration(milliseconds: 240),
                    reduceMotion: reduce,
                    child: Press(
                      primary: true,
                      onTap: _begin,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Radii.card),
                          color: palette.accent.withValues(alpha: 0.14),
                          border: Border.all(
                            color: palette.accent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            S.startBegin,
                            style: t.titleLarge?.copyWith(
                              color: palette.accent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),
                  Center(
                    child: Press(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LibraryScreen(
                            repository: widget.repository,
                            settings: widget.settings,
                            onChosen: (p) {
                              Navigator.of(context).pop();
                              widget.onBegin(p, _target.text.trim());
                            },
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          S.startLibrary,
                          style: t.bodyMedium?.copyWith(
                            color: palette.textDim,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),

              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  icon: Icon(
                    Icons.circle_outlined,
                    size: 15,
                    color: palette.stroke,
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsScreen(
                        settings: widget.settings,
                        ledger: widget.ledger,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _duration(int ms) {
  final s = (ms / 1000).round();
  return s < 60 ? '${s}s' : '${(s / 60).round()} min';
}

/// Deliberately not autofocused.
///
/// A keyboard that leaps up the instant the app opens is the app raising its
/// voice before saying anything, and it hides the button the person is most
/// likely to want. The field is pre-filled; pressing Begin without touching it
/// is the intended path.
class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.palette,
    required this.active,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final Palette palette;
  final bool active;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.card),
        color: palette.surface,
        border: Border.all(
          color: active
              ? palette.accent.withValues(alpha: 0.35)
              : palette.stroke,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.go,
        textCapitalization: TextCapitalization.sentences,
        maxLength: 80,
        style: t.titleLarge,
        cursorColor: palette.accent,
        decoration: InputDecoration(
          border: InputBorder.none,
          counterText: '',
          hintText: S.startHint,
          hintStyle: t.titleLarge?.copyWith(color: palette.textDim),
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}
