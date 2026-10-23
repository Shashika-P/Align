import 'package:flutter/material.dart';

import '../../core/copy.dart';
import '../../core/theme.dart';
import '../../domain/plan.dart';
import '../../domain/session_controller.dart';
import 'session_chrome.dart';
import 'spec_control.dart';

/// Plan (FR-PLN-01, FR-PLN-03): one pre-filled field, one confirm, one skip,
/// one exit, and nothing else. R1 under CON-11 is the confirm.
class PlanScreen extends StatefulWidget {
  const PlanScreen({
    super.key,
    required this.controller,
    required this.prefill,
    required this.reduceMotion,
  });

  final SessionController controller;
  final String prefill;
  final bool reduceMotion;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late final TextEditingController _text =
      TextEditingController(text: widget.prefill);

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
              id: 'plan.back',
              child: TextLink(
                label: Copy.planBack.text,
                onTap: () => widget.controller.exit(),
              ),
            ),
            const SizedBox(height: 28),
            Text(Copy.planTitle.text, style: t.displaySmall),
            const SizedBox(height: 20),
            SpecControl(
              id: 'plan.field',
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
                  minLines: 1,
                  maxLines: 4,
                  maxLength: PlanRules.maxLength,
                  textCapitalization: TextCapitalization.sentences,
                  style: t.titleLarge,
                  cursorColor: p.accent,
                  // Selected on tap, so one keystroke replaces the pre-fill.
                  onTap: () => _text.selection = TextSelection(
                    baseOffset: 0,
                    extentOffset: _text.text.length,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                    contentPadding: EdgeInsets.symmetric(vertical: 18),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 34),
            SpecControl(
              id: 'plan.confirm',
              child: PrimaryButton(
                label: Copy.planConfirm.text,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  widget.controller.confirmPlan(_text.text);
                },
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: SpecControl(
                id: 'plan.skip',
                child: TextLink(
                  label: Copy.planSkip.text,
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    widget.controller.skipPlan();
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
