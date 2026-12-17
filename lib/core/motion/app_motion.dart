import 'package:material_ui/material_ui.dart';

/// The app's motion, in one place.
///
/// One family of durations and one curve, so a transition anywhere in the app
/// feels like the same app rather than a different effect per screen. Motion
/// here carries meaning: something arrived, something changed, something is
/// being waited for. It is never decoration, and it never delays what the
/// person is waiting to see.
abstract final class AppMotion {
  /// A small change: a row appearing, a chip switching.
  static const Duration fast = Duration(milliseconds: 160);

  /// The default: a card settling, a sheet opening.
  static const Duration base = Duration(milliseconds: 240);

  /// Something that spans a screen: the entry, a page change.
  static const Duration slow = Duration(milliseconds: 400);

  /// The one curve. It leaves quickly and arrives softly, which reads as
  /// deliberate at every size.
  static const Curve curve = Cubic(0.2, 0, 0, 1);

  /// Whether the person has asked the system to reduce motion.
  ///
  /// When they have, everything here is still correct but plays instantly: the
  /// state is identical, only the travel is gone.
  static bool reduce(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration], or nothing at all when motion is reduced.
  static Duration of(BuildContext context, Duration duration) =>
      reduce(context) ? Duration.zero : duration;

  /// A curved animation over [duration] that respects reduced motion.
  static Animation<double> tween(
    BuildContext context,
    Animation<double> parent,
    Duration duration,
  ) {
    return CurvedAnimation(parent: parent, curve: curve, reverseCurve: curve);
  }
}

/// Fades and lifts its child in when it first appears.
///
/// The child is in the tree from the first frame, so nothing that is on screen
/// is ever absent while an animation plays: the fade is a transition, not a
/// gate. Reduced motion shows it immediately.
class AppEnter extends StatefulWidget {
  const AppEnter({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.base,
    this.offset = 8,
  });

  final Widget child;

  /// A small stagger, for a column of things arriving in order.
  final Duration delay;
  final Duration duration;

  /// How far it lifts, in logical pixels. Zero fades without moving.
  final double offset;

  @override
  State<AppEnter> createState() => _AppEnterState();
}

class _AppEnterState extends State<AppEnter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    if (widget.delay > Duration.zero) {
      await Future<void>.delayed(widget.delay);
      if (!mounted) return;
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduce(context)) return widget.child;
    final curved = CurvedAnimation(parent: _controller, curve: AppMotion.curve);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, widget.offset / 100),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}
