import 'package:flutter/material.dart';

/// Marks one interactive control on a screen with its id from the declared
/// [ScreenSpec] (ARC-06). The screen tests fail when a real widget tree holds a
/// control that is not wrapped in one of these, or when a wrapped id is not in
/// the spec, so a control cannot be added without the spec (and the
/// interaction ceiling) knowing.
///
/// Also the one place that guarantees a 48 x 48 minimum around a control.
class SpecControl extends StatelessWidget {
  const SpecControl({
    super.key,
    required this.id,
    required this.child,
    this.button = true,
    this.label,
  });

  final String id;
  final Widget child;

  /// False for a text field, which is an input but not a button.
  final bool button;

  /// What a screen reader says for a control that shows no words of its own
  /// (a text field). A button's label is its visible text.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final box = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: child,
    );
    // A field is one thing to a screen reader: the label, then what is typed.
    if (label != null) {
      return MergeSemantics(child: Semantics(label: label, child: box));
    }
    return Semantics(button: button, child: box);
  }
}
