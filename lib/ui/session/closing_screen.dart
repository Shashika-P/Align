import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/plan.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// The closing step (FR-CLS-01..04): one field, a save, "nothing comes to mind"
/// as large as the save, a skip and an exit. R2 under CON-11 is the save.
///
/// The field has no counter and no minimum: a few words is an answer. Saving
/// with nothing typed does nothing; the other two controls are the way to
/// write nothing.
class ClosingScreen extends StatefulWidget {
  const ClosingScreen({
    super.key,
    required this.controller,
    required this.reduceMotion,
  });

  final SessionController controller;
  final bool reduceMotion;

  @override
  State<ClosingScreen> createState() => _ClosingScreenState();
}

class _ClosingScreenState extends State<ClosingScreen> {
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
              id: 'closing.exit',
              child: TextLink(
                label: Copy.closingExit.text,
                onTap: () => widget.controller.exit(),
              ),
            ),
            const SizedBox(height: 28),
            Text(Copy.closingPrompt.text, style: t.displaySmall),
            const SizedBox(height: 20),
            SpecControl(
              id: 'closing.field',
              button: false,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Radii.card),
                  color: p.surface,
                  border: Border.all(color: p.stroke),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 18),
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
            const SizedBox(height: 28),
            SpecControl(
              id: 'closing.save',
              child: PrimaryButton(
                label: Copy.closingSave.text,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  widget.controller.saveSentence(_text.text);
                },
              ),
            ),
            const SizedBox(height: 10),
            SpecControl(
              id: 'closing.nothing',
              child: PrimaryButton(
                label: Copy.closingNothing.text,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  widget.controller.nothingComesToMind();
                },
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: SpecControl(
                id: 'closing.skip',
                child: TextLink(
                  label: Copy.closingSkip.text,
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    widget.controller.skipClosing();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
