import 'dart:async';

import 'package:flutter/material.dart';

import '../core/first_moves.dart';
import '../core/session_plan.dart';
import '../core/session_shape.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../handoff/intention.dart';
import 'fx/effects.dart';

/// The one thing asked before the work: what the first ten seconds look like.
///
/// ## What this replaced
///
/// A hand-off with a goal field, a review card, a first-move field, four
/// suggestion chips, an obstacle field and a confirm button — ten elements at
/// the moment somebody is closest to actually starting, and the moment they
/// have least patience for a form.
///
/// Three of those are gone outright:
///
/// * **The goal field.** What they typed on the start screen *is* the goal.
///   Asking again was duplication introduced in v5.2 and never noticed.
/// * **The review card.** Moved into the warm-up, where retrieving your own
///   material is a better activation for studying than a spatial puzzle is.
/// * **The four chips.** One suggestion, with *Another* to cycle.
///
/// ## Why the field arrives filled
///
/// Gollwitzer's implementation intentions carry a large effect and they need
/// one specific sentence. The generation effect says a self-written plan beats
/// a given one — but a given plan beats **no** plan by far more, and nobody
/// writes into an empty box at eleven at night. So the field is pre-filled with
/// a real move matched to what they typed at the start, selected on focus so a
/// single keystroke replaces it.
///
/// Required interactions: one. Press *I am ready*. Everything else is optional.
class PlanScreen extends StatefulWidget {
  const PlanScreen({
    super.key,
    required this.palette,
    required this.blockMinutes,
    required this.onCommitted,
    this.open = false,
    this.moveSet = MoveSets.recall,
    this.showObstacle = false,
    this.spacedGap = false,
    this.target = '',
    this.presetMove,
  });

  final Palette palette;
  final int blockMinutes;

  /// The block has no declared end, so the subtitle asks about the work rather
  /// than the clock.
  final bool open;

  /// Which set of first moves to draw from — declared per protocol, because the
  /// right opening for a maths sheet is not the right one for a vocabulary list.
  final String moveSet;

  /// From the fourth session, and behind one word until then. Mental
  /// contrasting has the strongest evidence of anything on this screen and it
  /// is still not worth a third field on somebody's first night.
  final bool showObstacle;

  /// Promotes a spacing move to the front when this protocol was last run days
  /// ago rather than hours.
  final bool spacedGap;

  /// What they typed at the start. Carried, never re-asked.
  final String target;

  /// Overrides the suggestion when the warm-up's review step produced a better
  /// one — a sentence that has gone is the strongest opening move available,
  /// and it is the only one the app can know is right for this person today.
  final String? presetMove;

  final Future<void> Function(Intention) onCommitted;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  final _move = TextEditingController();
  final _obstacle = TextEditingController();

  late List<FirstMove> _suggestions;
  late SessionPlan _plan;
  int _index = 0;
  bool _obstacleOpen = false;
  bool _committed = false;
  Timer? _hold;

  @override
  void initState() {
    super.initState();
    // `forSet` already promotes a spacing move to the front on a gap of two or
    // more days. Reordering it here by hand would have mutated a const list at
    // runtime — the kind of bug that only appears on the third day of use.
    _suggestions = FirstMoves.forSet(widget.moveSet, spacedGap: widget.spacedGap);
    // The method for the stretch ahead. Step one is the first move, so the
    // implementation intention comes out of the plan rather than being asked
    // for separately — and nobody has to type anything at all.
    _plan = SessionPlan.forSet(
      widget.moveSet,
      SessionShape.forMinutes(widget.blockMinutes).segments.first.minutes,
    );
    _move.text = widget.presetMove ?? _plan.firstMove;
  }

  @override
  void dispose() {
    _hold?.cancel();
    _move.dispose();
    _obstacle.dispose();
    super.dispose();
  }

  /// Cycle the suggestion. Cheaper than four chips and it never runs out.
  void _another() {
    if (_suggestions.length < 2) return;
    setState(() {
      _index = (_index + 1) % _suggestions.length;
      _move.text = _suggestions[_index].text;
      _move.selection = TextSelection.collapsed(offset: _move.text.length);
    });
  }

  void _commit() {
    if (_committed) return;
    final intention = Intention(
      // The goal came from the start screen. This screen does not ask again.
      goal: Intention.sanitize(widget.target),
      firstMove: Intention.sanitize(_move.text),
      obstacle: _obstacleOpen ? Intention.sanitize(_obstacle.text) : '',
    );
    setState(() => _committed = true);
    FocusScope.of(context).unfocus();
    _hold = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) widget.onCommitted(intention);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final p = widget.palette;

    if (_committed) {
      // The sentence held alone for a moment before the door closes. It is the
      // last thing on screen and it should be the plan, not a button.
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Intention.sanitize(_move.text),
              style: t.displaySmall?.copyWith(color: p.accent),
            ),
          ],
        ),
      );
    }

    // Ask about the first segment, not the whole block: a 45-minute target is a
    // distal goal, and proximal beat distal 75% to 45% on performance.
    final first = SessionShape.forMinutes(widget.blockMinutes).segments.first;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        32,
        40,
        32,
        32 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // An open block has no length to name, so it asks what *done* looks
          // like instead — "until it is done" is a vague goal, and vague goals
          // lose to specific ones. Restored from v5.4.
          Text(
            widget.open ? S.handoffDoneTitle : S.planMethodTitle,
            style: t.displaySmall,
          ),
          const SizedBox(height: 6),
          Text(
            widget.open
                ? S.handoffOpenSubtitle
                : S.fill(S.planSubtitle, {'minutes': '${first.minutes}'}),
            style: t.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            widget.open ? S.handoffDoneWhy : S.planWhy,
            style: t.bodyMedium?.copyWith(
              color: p.textDim.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 22),

          // The method, read-only, three steps with minutes on each. This is
          // the guidance the app never gave: Biwer's Study Smart result came
          // from telling students *which* strategies to use, and it landed
          // hardest on the students doing worst.
          for (final step in _plan.steps) ...[
            _Step(
              index: _plan.indexOf(step),
              step: step,
              palette: p,
              current: _plan.indexOf(step) == 1,
            ),
            const SizedBox(height: 14),
          ],

          const SizedBox(height: 8),
          _Field(
            controller: _move,
            palette: p,
            hint: widget.open ? S.handoffDoneHint : null,
            onSubmitted: (_) => _commit(),
          ),

          if (_suggestions.length > 1) ...[
            const SizedBox(height: 10),
            Press(
              onTap: _another,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  S.planAnother,
                  style: t.bodyMedium?.copyWith(color: p.textDim),
                ),
              ),
            ),
          ],

          if (widget.showObstacle) ...[
            const SizedBox(height: 20),
            if (!_obstacleOpen)
              Press(
                onTap: () => setState(() => _obstacleOpen = true),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    S.planObstacleOffer,
                    style: t.bodyMedium?.copyWith(color: p.textDim),
                  ),
                ),
              )
            else ...[
              Text(S.handoffObstacleWhy, style: t.bodyMedium),
              const SizedBox(height: 10),
              _Field(
                controller: _obstacle,
                palette: p,
                hint: S.handoffObstacleHint,
                onSubmitted: (_) => _commit(),
              ),
            ],
          ],

          const SizedBox(height: 34),
          Press(
            primary: true,
            onTap: _commit,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.card),
                color: p.accent.withValues(alpha: 0.14),
                border: Border.all(color: p.accent.withValues(alpha: 0.45)),
              ),
              child: Center(
                child: Text(
                  S.planMethodStart,
                  style: t.titleLarge?.copyWith(color: p.accent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.palette,
    required this.onSubmitted,
    this.hint,
  });

  final TextEditingController controller;
  final Palette palette;
  final ValueChanged<String> onSubmitted;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.card),
        color: palette.surface,
        border: Border.all(color: palette.stroke),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: TextField(
        controller: controller,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        maxLength: Intention.maxLength,
        style: t.titleLarge,
        cursorColor: palette.accent,
        // Selected on focus, so one keystroke replaces the suggestion rather
        // than appending to it.
        onTap: () => controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: controller.text.length,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          counterText: '',
          hintText: hint,
          hintStyle: t.titleLarge?.copyWith(color: palette.textDim),
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}

/// One step of the method: its minutes, its instruction, and — for the step
/// about to start — the reason it is first.
///
/// Read-only on purpose. The person can edit the first move in the field
/// below, but the *shape* of the hour is the app doing its job. Somebody who
/// wanted to design their own study session did not need an app for it.
class _Step extends StatelessWidget {
  const _Step({
    required this.index,
    required this.step,
    required this.palette,
    required this.current,
  });

  final int index;
  final PlanStep step;
  final Palette palette;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Text(
            S.fill(S.planStepMinutes, {'n': '${step.minutes}'}),
            style: t.labelSmall?.copyWith(
              color: current ? palette.accent : palette.textDim,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.text,
                style: t.bodyLarge?.copyWith(
                  color: current ? palette.text : palette.textDim,
                ),
              ),
              if (current) ...[
                const SizedBox(height: 3),
                Text(
                  step.why,
                  style: t.bodyMedium?.copyWith(
                    color: palette.textDim.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
