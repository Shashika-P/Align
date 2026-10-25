import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/ledger_entry.dart';
import '../../domain/plan.dart';
import '../../domain/session_controller.dart';
import 'reask_prompt.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// One due sentence asked again (FR-CLS-05, SC-03 step 5): the date and the
/// plan saved with it, then a field for an attempt. The original sentence is
/// not on this screen; it appears only after an attempt ([RevealScreen]).
///
/// Nothing here is required. Skip leaves this item alone and reveals nothing;
/// "Skip these" does the same for every item still to come and goes straight
/// to the new-sentence step. No screen says how many items there are.
class ReaskScreen extends StatefulWidget {
  const ReaskScreen({
    super.key,
    required this.controller,
    required this.entry,
    required this.reduceMotion,
  });

  final SessionController controller;
  final LedgerEntry entry;
  final bool reduceMotion;

  @override
  State<ReaskScreen> createState() => _ReaskScreenState();
}

class _ReaskScreenState extends State<ReaskScreen> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const p = Palette.neutral;
    final cue = ReAskPrompt.cue(widget.entry);
    return SessionFrame(
      reduceMotion: widget.reduceMotion,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          32,
          12,
          32,
          32 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpecControl(
              id: 'reask.exit',
              child: TextLink(
                label: Copy.reaskBack.text,
                onTap: () => widget.controller.exit(),
              ),
            ),
            const SizedBox(height: 28),
            Text(ReAskPrompt.prompt(widget.entry), style: t.titleLarge),
            const SizedBox(height: 16),
            if (cue != null) ...[
              Text(cue, style: t.bodyMedium?.copyWith(color: p.textDim)),
              const SizedBox(height: 16),
            ],
            Text(
              ReAskPrompt.ask(widget.entry),
              style: t.bodyMedium?.copyWith(color: p.textDim),
            ),
            const SizedBox(height: 12),
            SpecControl(
              id: 'reask.field',
              button: false,
              label: ReAskPrompt.ask(widget.entry),
              child: FieldFrame(
                child: TextField(
                  controller: _text,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: PlanRules.maxLength,
                  textCapitalization: TextCapitalization.sentences,
                  style: t.titleLarge,
                  cursorColor: p.accent,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                    contentPadding: EdgeInsets.symmetric(vertical: 18),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SpecControl(
              id: 'reask.attempt',
              child: PrimaryButton(
                label: Copy.reaskAttempt.text,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  widget.controller.submitAttempt(_text.text);
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SpecControl(
                    id: 'reask.skip',
                    child: TextLink(
                      label: Copy.reaskSkip.text,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        widget.controller.skipReAsk();
                      },
                    ),
                  ),
                  SpecControl(
                    id: 'reask.skipThese',
                    child: TextLink(
                      label: Copy.reaskSkipThese.text,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        widget.controller.skipTheseReAsks();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The original sentence, shown after an attempt (FR-CLS-05, PS-08). Marking is
/// optional; the app never compares the attempt with the original.
class RevealScreen extends StatelessWidget {
  const RevealScreen({
    super.key,
    required this.controller,
    required this.entry,
    required this.reduceMotion,
  });

  final SessionController controller;
  final LedgerEntry entry;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const p = Palette.neutral;
    return SessionFrame(
      reduceMotion: reduceMotion,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 12, 32, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpecControl(
              id: 'reveal.exit',
              child: TextLink(
                label: Copy.reaskBack.text,
                onTap: () => controller.exit(),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              Copy.revealLead.text,
              style: t.bodyMedium?.copyWith(color: p.textDim),
            ),
            const SizedBox(height: 10),
            Text(entry.text, style: t.titleLarge),
            const SizedBox(height: 32),
            SpecControl(
              id: 'reveal.remembered',
              child: PrimaryButton(
                label: Copy.revealRemembered.text,
                onTap: () => controller.markRemembered(),
              ),
            ),
            const SizedBox(height: 10),
            SpecControl(
              id: 'reveal.notRemembered',
              child: PrimaryButton(
                label: Copy.revealNotRemembered.text,
                onTap: () => controller.markNotRemembered(),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SpecControl(
                    id: 'reveal.next',
                    child: TextLink(
                      label: Copy.revealNext.text,
                      onTap: () => controller.nextReAsk(),
                    ),
                  ),
                  SpecControl(
                    id: 'reveal.skipThese',
                    child: TextLink(
                      label: Copy.reaskSkipThese.text,
                      onTap: () => controller.skipTheseReAsks(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
