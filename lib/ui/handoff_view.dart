import 'dart:async';

import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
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
  });

  final Palette palette;
  final int blockMinutes;

  /// The third field, from the fourth session onward. See [Intention.obstacle]
  /// for why it exists and why it waits.
  final bool showObstacle;
  final Future<void> Function(Intention) onCommitted;

  @override
  State<HandoffView> createState() => _HandoffViewState();
}

class _HandoffViewState extends State<HandoffView> {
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
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.handoffTitle, style: t.displaySmall),
          const SizedBox(height: 6),
          Text(
            S.fill(S.handoffSubtitle, {'minutes': '${widget.blockMinutes}'}),
            style: t.bodyMedium,
          ),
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
            hint: S.handoffMoveHint,
            palette: widget.palette,
            focusNode: _moveFocus,
            onSubmitted: (_) => widget.showObstacle
                ? _obstacleFocus.requestFocus()
                : _commit(),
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
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _commit,
              style: TextButton.styleFrom(
                foregroundColor: widget.palette.accent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 16,
                ),
              ),
              child: Text(S.handoffConfirm, style: t.titleLarge?.copyWith(
                color: widget.palette.accent,
              )),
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
            AnimatedOpacity(
              duration: const Duration(milliseconds: 700),
              curve: kAlignCurve,
              opacity: 1,
              child: Text(_intention.sentence, style: t.displaySmall),
            ),
            if (_intention.thenLine.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(_intention.thenLine, style: t.bodyLarge?.copyWith(
                color: widget.palette.textDim,
              )),
            ],
            // The second if-then. One sentence starts the session; this one
            // saves it.
            if (_intention.hasObstacle) ...[
              const SizedBox(height: 30),
              Text(_intention.obstacleSentence, style: t.titleLarge),
            ],
          ],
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
