import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// A figure that says it changed.
///
/// When the text it is given differs from the last one, the new value arrives
/// over [AppMotion.base] while the old one leaves: nothing is counted up, so the
/// number on screen is always a true one, and the change is visible without
/// being a performance.
///
/// The change has to be perceptible at arm's length, which a 3% scale over
/// 160ms is not: the incoming figure fades in while growing from 92% of its
/// size, and the outgoing one fades out over the same time.
///
/// With motion reduced it is a plain Text that changes instantly: the same
/// state, no travel.
class AnimatedFigure extends StatelessWidget {
  const AnimatedFigure(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.semanticsLabel,
    this.maxLines = 1,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final String? semanticsLabel;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final child = Text(
      text,
      key: ValueKey(text),
      style: style,
      textAlign: textAlign,
      semanticsLabel: semanticsLabel,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );

    if (AppMotion.reduce(context)) return child;
    return AnimatedSwitcher(
      duration: AppMotion.base,
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.curve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
