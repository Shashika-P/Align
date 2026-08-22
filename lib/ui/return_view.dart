import 'dart:async';

import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../lockout/lockout_service.dart';

/// The block finished. One question, two taps, and then it is gone.
///
/// Nothing is stored beyond this answer — no history screen, no chart, no
/// streak. UX rule 3: streaks convert a tool into an obligation, and a broken
/// streak is a reason to stop using the app entirely. This app has to be
/// equally usable after one day and after a six-week gap.
class ReturnView extends StatefulWidget {
  const ReturnView({
    super.key,
    required this.lockout,
    required this.onAnswered,
  });

  final LockoutService lockout;
  final VoidCallback onAnswered;

  @override
  State<ReturnView> createState() => _ReturnViewState();
}

class _ReturnViewState extends State<ReturnView> {
  String? _reply;

  Future<void> _answer(bool? landed) async {
    setState(() => _reply = switch (landed) {
      true => S.returnAfterYes,
      false => S.returnAfterNo,
      null => S.returnAfterSkip,
    });
    await widget.lockout.answerDidItLand(landed);
    Timer(const Duration(milliseconds: 1600), () {
      if (mounted) widget.onAnswered();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final held = widget.lockout.heldIntention();

    return Scaffold(
      backgroundColor: Palette.neutral.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              switchInCurve: kAlignCurve,
              child: _reply != null
                  ? Text(
                      _reply!,
                      key: const ValueKey('reply'),
                      style: t.titleLarge?.copyWith(
                        color: Palette.neutral.textDim,
                      ),
                    )
                  : Column(
                      key: const ValueKey('ask'),
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(S.returnQuestion, style: t.displaySmall),
                        if (held.goal.trim().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            held.goal.trim(),
                            style: t.bodyLarge?.copyWith(
                              color: Palette.neutral.textDim,
                            ),
                          ),
                        ],
                        const SizedBox(height: 36),
                        Row(
                          children: [
                            _Answer(
                              label: S.returnYes,
                              onTap: () => _answer(true),
                            ),
                            const SizedBox(width: 14),
                            _Answer(
                              label: S.returnNo,
                              onTap: () => _answer(false),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextButton(
                          onPressed: () => _answer(null),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            foregroundColor: Palette.neutral.textDim,
                          ),
                          child: Text(S.returnSkip, style: t.bodyMedium),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Both answers look identical on purpose. One of them is not the good one.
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
