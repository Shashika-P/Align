import 'dart:async';

import 'package:flutter/material.dart';

import '../core/first_moves.dart';
import '../core/motion.dart';
import '../core/session_shape.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/effects.dart';
import '../handoff/intention.dart';

/// Phase 3. Two fields, then one sentence, then black.
///
/// The if–then format is not stylistic. Implementation intentions bind a
/// situational cue to a concrete action, and that structure is what carries the
/// effect — "I'll study hard tonight" is a goal intention and does almost
/// nothing on its own.
///
/// It sits after Phase 2 on purpose: working memory is warm, so the plan is
/// formed sharply rather than vaguely, and committing it is what discharges the
/// residue from whatever the person was doing five minutes ago.
class HandoffView extends StatefulWidget {
  const HandoffView({
    super.key,
    required this.palette,
    required this.blockMinutes,
    required this.onCommitted,
    this.showObstacle = false,
    this.moveSet = MoveSets.recall,
    this.spacedGap = false,
    this.hint,
    this.target = '',
  });

  final Palette palette;
  final int blockMinutes;

  /// The third field, from the fourth session onward. See [Intention.obstacle]
  /// for why it exists and why it waits.
  final bool showObstacle;

  /// Which set of one-tap first moves to offer. Declared per protocol, because
  /// the right first move for a maths sheet is not the right one for a
  /// vocabulary list.
  final String moveSet;

  /// True when this protocol was last run two or more days ago, which promotes
  /// a spacing move to the front of the list.
  final bool spacedGap;

  /// Placeholder for the first-move field, from the protocol.
  final String? hint;

  /// What the person typed on the way in, carried through the warm-up in their
  /// own words.
  ///
  /// It arrives here rather than being asked for again. Masicampo & Baumeister
  /// found that what stops an unfinished goal intruding is *having a plan for
  /// it*, not finishing it — so the sooner the target is written down the
  /// sooner it stops competing for the three minutes, and re-asking three
  /// minutes later would undo that. This is also the half of the if-then that
  /// Gollwitzer's structure needs a subject for.
  final String target;
  final Future<void> Function(Intention) onCommitted;

  @override
  State<HandoffView> createState() => _HandoffViewState();
}

class _HandoffViewState extends State<HandoffView> {
  @override
  void initState() {
    super.initState();
    // Pre-filled, not locked. Somebody who typed "calculus" in the corridor
    // and has since decided it is really the past paper should be able to say
    // so without deleting anything twice.
    _goal.text = widget.target.trim();
    // The note under the field follows what is actually in the field.
    _move.addListener(() => setState(() {}));
  }

  final _goal = TextEditingController();
  final _move = TextEditingController();
  final _obstacle = TextEditingController();
  final _moveFocus = FocusNode();
  final _obstacleFocus = FocusNode();
  bool _showingSentence = false;
  Intention _intention = Intention.empty;
  Timer? _holdTimer;

  @override
  void dispose() {
    _goal.dispose();
    _move.dispose();
    _obstacle.dispose();
    _moveFocus.dispose();
    _obstacleFocus.dispose();
    _holdTimer?.cancel();
    super.dispose();
  }

  void _commit() {
    final intention = Intention(
      goal: Intention.sanitize(_goal.text),
      firstMove: Intention.sanitize(_move.text),
      obstacle: widget.showObstacle ? Intention.sanitize(_obstacle.text) : '',
    );
    // We never block the hand-off on an empty field. Stalling someone at the
    // door is the opposite of this app's job.
    setState(() {
      _intention = intention;
      _showingSentence = true;
    });
    FocusScope.of(context).unfocus();
    // A second sentence needs a moment longer to land than one does.
    _holdTimer = Timer(Duration(seconds: intention.hasObstacle ? 6 : 4), () {
      if (mounted) widget.onCommitted(intention);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showingSentence) return _sentence(context);

    final t = Theme.of(context).textTheme;
    // Ask for the first segment, not for the whole block. A 45-minute goal is
    // a distal goal; fifteen minutes is a proximal one, and proximal beat
    // distal 75% to 45% on performance in the experiment this comes from.
    final shape = SessionShape.forMinutes(widget.blockMinutes);
    final first = shape.segments.first;
    return SingleChildScrollView(
      // The keyboard covers the confirm button on a short phone unless the
      // scroll view is told about it. This is the single most common way a
      // form feels broken, and it costs one line.
      padding: EdgeInsets.fromLTRB(
        32,
        40,
        32,
        32 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.handoffTitle, style: t.displaySmall),
          const SizedBox(height: 6),
          Text(
            S.fill(S.handoffSubtitle, {'minutes': '${first.minutes}'}),
            style: t.bodyMedium,
          ),
          if (shape.workSegmentCount > 1) ...[
            const SizedBox(height: 3),
            Text(
              S.fill(S.handoffShape, {
                'total': '${widget.blockMinutes}',
                'n': '${shape.workSegmentCount}',
              }),
              style: t.bodyMedium?.copyWith(
                color: widget.palette.textDim.withValues(alpha: 0.55),
              ),
            ),
          ],
          const SizedBox(height: 22),
          _Field(
            controller: _goal,
            hint: S.handoffGoalHint,
            palette: widget.palette,
            autofocus: true,
            onSubmitted: (_) => _moveFocus.requestFocus(),
          ),
          const SizedBox(height: 40),
          Text(S.handoffMoveTitle, style: t.titleLarge),
          const SizedBox(height: 6),
          Text(S.handoffMoveWhy, style: t.bodyMedium),
          const SizedBox(height: 14),
          _Field(
            controller: _move,
            hint: widget.hint ?? S.handoffMoveHint,
            palette: widget.palette,
            focusNode: _moveFocus,
            onSubmitted: (_) => widget.showObstacle
                ? _obstacleFocus.requestFocus()
                : _commit(),
          ),
          // The note appears at the moment the choice is being made, never in
          // an onboarding screen, and it never blocks anything.
          AnimatedSize(
            duration: kFade,
            curve: kAlignCurve,
            alignment: Alignment.topLeft,
            child: FirstMoves.looksPassive(_move.text)
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      S.movesIllusion,
                      style: t.bodyMedium?.copyWith(
                        color: widget.palette.textDim.withValues(alpha: 0.75),
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
          const SizedBox(height: 18),
          // Reducing the effort of the good move to a single tap is one of only
          // two interventions shown to change what students actually do.
          Text(
            widget.spacedGap ? S.movesSpacedGap : S.movesLabel,
            style: t.bodyMedium?.copyWith(
              color: widget.palette.textDim.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in FirstMoves.forSet(
                widget.moveSet,
                spacedGap: widget.spacedGap,
              ))
                _MoveChip(
                  move: m,
                  palette: widget.palette,
                  onTap: () {
                    _move.text = m.text;
                    _move.selection = TextSelection.collapsed(
                      offset: m.text.length,
                    );
                    FocusScope.of(context).unfocus();
                  },
                ),
            ],
          ),
          if (widget.showObstacle) ...[
            const SizedBox(height: 40),
            Text(S.handoffObstacleTitle, style: t.titleLarge),
            const SizedBox(height: 6),
            Text(S.handoffObstacleWhy, style: t.bodyMedium),
            const SizedBox(height: 14),
            _Field(
              controller: _obstacle,
              hint: S.handoffObstacleHint,
              palette: widget.palette,
              focusNode: _obstacleFocus,
              onSubmitted: (_) => _commit(),
            ),
          ],
          const SizedBox(height: 44),
          Press(
            primary: true,
            onTap: _commit,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 19),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.card),
                color: widget.palette.accent.withValues(alpha: 0.13),
                border: Border.all(
                  color: widget.palette.accent.withValues(alpha: 0.45),
                ),
              ),
              child: Center(
                child: Text(
                  S.handoffConfirm,
                  style: t.titleLarge?.copyWith(color: widget.palette.accent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sentence(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Arrive(
              child: Text(_intention.sentence, style: t.displaySmall),
            ),
            if (_intention.thenLine.isNotEmpty) ...[
              const SizedBox(height: 18),
              Arrive(
                delay: const Duration(milliseconds: 400),
                child: Text(
                  _intention.thenLine,
                  style: t.bodyLarge?.copyWith(color: widget.palette.textDim),
                ),
              ),
            ],
            // The second if-then. One sentence starts the session; this one
            // saves it.
            if (_intention.hasObstacle) ...[
              const SizedBox(height: 30),
              Arrive(
                delay: const Duration(milliseconds: 900),
                child: Text(_intention.obstacleSentence, style: t.titleLarge),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A one-tap first move. Tapping fills the field; the person can still type
/// anything they like over it, which keeps the choice theirs — and having a
/// choice is itself an active ingredient, not decoration.
class _MoveChip extends StatelessWidget {
  const _MoveChip({
    required this.move,
    required this.palette,
    required this.onTap,
  });

  final FirstMove move;
  final Palette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Press(
      scale: 0.035,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.chip),
          color: palette.surface.withValues(alpha: 0.5),
          border: Border.all(color: palette.accentDim),
        ),
        child: Text(
          move.text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: palette.text.withValues(alpha: 0.9),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.palette,
    this.focusNode,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final Palette palette;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      maxLength: Intention.maxLength,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      onSubmitted: onSubmitted,
      cursorColor: palette.accent,
      style: Theme.of(context).textTheme.titleLarge,
      decoration: InputDecoration(
        counterText: '',
        hintText: hint,
        hintStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: palette.textDim.withValues(alpha: 0.45),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: palette.accentDim),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: palette.accent),
        ),
      ),
    );
  }
}
