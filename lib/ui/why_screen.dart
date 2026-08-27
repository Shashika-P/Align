import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import 'fx/atmosphere.dart';
import 'fx/effects.dart';

/// Why the warm-up did what it did. Offered once, after the first finished
/// block, and permanently available in settings after that.
///
/// **The order is the whole design.** Every competitor in this category opens
/// with its explanation — a carousel of neuroscience in front of a person who
/// has not yet felt anything and is looking for the skip button. Told there,
/// the mechanism is a claim to be taken on trust. Told here, it is an account
/// of an hour that has already happened, which is a different thing to read
/// and the only version anyone passes on.
///
/// It is also the app's most likely organic-growth surface, for a reason that
/// has nothing to do with growth tactics: insight gets screenshotted and
/// instruction gets skipped.
///
/// Three constraints hold it in shape:
///
/// * **It never claims a change in the person.** `whyThree` ends on *"Nothing
///   about you changed"* deliberately. Align moved a cost from inside the hour
///   to before it; that is a true and sufficient account, and it is the one
///   INV-7 permits.
/// * **It is offered, never imposed.** One tap leaves, and the tap is on the
///   screen from the first frame.
/// * **It is not the first thing after a block.** The closing retrieval comes
///   first, because that question is holding something the person has not
///   written down yet.
///
/// One deliberate omission: it is **not** offered on a cold open, even when it
/// is still owed. Someone opening Align is opening it to start, and a reading
/// screen in front of that is the app taking the hour it was supposed to hand
/// over. If it is missed, it is missed — settings keeps it.
class WhyScreen extends StatelessWidget {
  const WhyScreen({
    super.key,
    required this.reduceMotion,
    required this.onDone,
  });

  final bool reduceMotion;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const palette = Palette.neutral;
    final reduce =
        reduceMotion || (MediaQuery.maybeOf(context)?.disableAnimations ?? false);

    return Scaffold(
      backgroundColor: palette.background,
      body: Atmosphere(
        palette: palette,
        energy: 0.15,
        reduceMotion: reduce,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(30, 12, 30, 44),
            children: [
              // The exit is the first thing on the screen, not the last. A
              // reading screen you have to scroll to escape is a reading
              // screen that gets closed by force-quitting the app.
              Press(
                onTap: onDone,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(S.whyClose, style: t.bodyMedium),
                ),
              ),
              const SizedBox(height: 22),
              Arrive(
                reduceMotion: reduce,
                child: Text(S.whyTitle, style: t.displaySmall),
              ),
              const SizedBox(height: 10),
              Arrive(
                delay: const Duration(milliseconds: 120),
                reduceMotion: reduce,
                child: Text(S.whyKicker, style: t.bodyMedium),
              ),
              const SizedBox(height: 34),

              _Passage(
                label: S.whyOneLabel,
                body: S.whyOne,
                palette: palette,
                delay: const Duration(milliseconds: 260),
                reduceMotion: reduce,
              ),
              _Passage(
                label: S.whyTwoLabel,
                body: S.whyTwo,
                palette: palette,
                delay: const Duration(milliseconds: 400),
                reduceMotion: reduce,
              ),
              _Passage(
                label: S.whyThreeLabel,
                body: S.whyThree,
                palette: palette,
                delay: const Duration(milliseconds: 540),
                reduceMotion: reduce,
                last: true,
              ),

              const SizedBox(height: 30),
              const Hairline(palette: palette),
              const SizedBox(height: 20),
              Arrive(
                delay: const Duration(milliseconds: 680),
                reduceMotion: reduce,
                child: Text(
                  S.whyFooter,
                  style: t.bodyMedium?.copyWith(color: palette.textDim),
                ),
              ),
              const SizedBox(height: 34),
              Arrive(
                delay: const Duration(milliseconds: 760),
                reduceMotion: reduce,
                child: Press(
                  primary: true,
                  onTap: onDone,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Radii.card),
                      color: palette.accent.withValues(alpha: 0.12),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        S.whyClose,
                        style: t.titleLarge?.copyWith(color: palette.accent),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One idea, one label, one hairline. The label is lowercase and small because
/// it is a marker in a piece of writing, not a heading in a manual.
class _Passage extends StatelessWidget {
  const _Passage({
    required this.label,
    required this.body,
    required this.palette,
    required this.delay,
    required this.reduceMotion,
    this.last = false,
  });

  final String label;
  final String body;
  final Palette palette;
  final Duration delay;
  final bool reduceMotion;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Arrive(
      delay: delay,
      reduceMotion: reduceMotion,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.labelSmall),
          const SizedBox(height: 10),
          Text(body, style: t.bodyLarge),
          if (!last) ...[
            const SizedBox(height: 26),
            Hairline(palette: palette),
            const SizedBox(height: 26),
          ],
        ],
      ),
    );
  }
}
