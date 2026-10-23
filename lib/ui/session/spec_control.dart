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
  });

  final String id;
  final Widget child;

  /// False for a text field, which is an input but not a button.
  final bool button;

  @override
  Widget build(BuildContext context) => Semantics(
        button: button,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: child,
        ),
      );
}
