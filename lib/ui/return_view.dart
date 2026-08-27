import 'dart:async';

import 'package:flutter/material.dart';

import '../core/motion.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';
import '../handoff/intention.dart';
import '../lockout/lockout_service.dart';

/// The block finished. One question, and it is about the material.
///
/// This replaced "Did it land?" outright. That question put a verdict on the
/// person at the moment they were most likely to be tired of themselves, and
/// it produced nothing that could be given back to them later.
///
/// What sits here now is a retrieval attempt — and it sits *here*, at the end,
/// rather than in the warm-up, because a direct comparison found post-testing
/// clearly ahead of pre-testing (d = 0.74 against 0.35), with pre-testing
/// showing no transfer to material it had not covered.
///
/// It also produces the one line the app can show tomorrow. Telling someone
/// that retrieval works does not change what they do; showing them what it
/// produced for them is one of only two things that has.
class ReturnView extends StatefulWidget {
  const ReturnView({
    super.key,
    required this.lockout,
    required this.onAnswered,
    required this.onRecalled,
  });

  final LockoutService lockout;
  final VoidCallback onAnswered;

  /// Called with whatever the person retrieved, or an empty string if they
  /// skipped. Never blocks, never nags.
  final Future<void> Function(String recall) onRecalled;

  @override
  State<ReturnView> createState() => _ReturnViewState();
}

class _ReturnViewState extends State<ReturnView>
    with SingleTickerProviderStateMixin {
  final _recall = TextEditingController();
  bool _done = false;
  late final AnimationController _motes = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void initState() {
    super.initState();
    // Some blocks earn no closing question at all — a Reset, or a sport
    // warm-up, where quizzing someone on the hour they just had would be
    // both pointless and tone-deaf.
    if (widget.lockout.closingKind == 'none') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _finish('');
      });
    }
  }

  @override
  void dispose() {
    _motes.dispose();
    _recall.dispose();
    super.dispose();
  }

  bool get _isStuckKind => widget.lockout.closingKind == 'stuck';

  String get _title =>
      _isStuckKind ? S.closingStuckTitle : S.closingRecallTitle;
  String get _body => _isStuckKind ? S.closingStuckBody : S.closingRecallBody;
  String get _hint => _isStuckKind ? S.closingStuckHint : S.closingRecallHint;

  Future<void> _finish(String text) async {
    setState(() => _done = true);
    // One of exactly two places in the app where anything celebrates, and it
    // celebrates the sentence rather than the person who wrote it.
    if (text.trim().isNotEmpty) _motes.forward();
    FocusScope.of(context).unfocus();
    await widget.onRecalled(Intention.sanitize(text));
    await widget.lockout.finishReturn();
    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) widget.onAnswered();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final held = widget.lockout.heldIntention();
    final palette = Palette.neutral;

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        energy: _done ? 0.3 : 0.12,
        child: Stack(
          children: [
            if (_done)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _motes,
                  builder: (context, _) => Motes(
                    progress: _motes.value,
                    colour: palette.accent,
                    spread: 160,
                  ),
                ),
              ),
            SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            32,
            32,
            32,
            32 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: AnimatedSwitcher(
              duration: Motion.screen,
              switchInCurve: Motion.settle,
              child: _done
                  ? Padding(
                      key: const ValueKey('done'),
                      padding: const EdgeInsets.only(top: 80),
                      child: Text(
                        S.closingDone,
                        style: t.titleLarge?.copyWith(color: palette.textDim),
                      ),
                    )
                  : Column(
                      key: const ValueKey('ask'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 40),
                        Text(_title, style: t.displaySmall),
                        const SizedBox(height: 8),
                        Text(_body, style: t.bodyLarge),
                        if (held.goal.trim().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            held.goal.trim(),
                            style: t.bodyMedium?.copyWith(
                              color: palette.textDim.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                        const SizedBox(height: 28),
                        TextField(
                          controller: _recall,
                          autofocus: true,
                          maxLines: 3,
                          minLines: 1,
                          maxLength: 160,
                          textCapitalization: TextCapitalization.sentences,
                          onSubmitted: _finish,
                          cursorColor: palette.accent,
                          style: t.titleLarge,
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: _hint,
                            hintStyle: t.titleLarge?.copyWith(
                              color: palette.textDim.withValues(alpha: 0.4),
                            ),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: palette.accentDim),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: palette.accent),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Row(
                          children: [
                            _Answer(
                              label: S.handoffConfirm,
                              onTap: () => _finish(_recall.text),
                            ),
                            const Spacer(),
                            // Coming up empty is a normal outcome of an hour's
                            // work and is treated as one. No valence, no
                            // follow-up, no note in a file somewhere.
                            TextButton(
                              onPressed: () => _finish(''),
                              style: TextButton.styleFrom(
                                foregroundColor: palette.textDim,
                              ),
                              child: Text(S.closingSkip, style: t.bodyMedium),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Palette.neutral.accentDim),
        ),
        child: Text(label, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}
