import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/app_motion.dart';
import '../../../core/sound/app_sound.dart';
import '../../../core/sound/sound_service.dart';

/// The one place in the app where a flourish is earned.
///
/// A stage that completes while he is looking at it gets a short lift and the
/// stage tone. It is deliberately the only one: if every number celebrated, a
/// stage would stop meaning anything. Nothing happens when he opens the screen
/// on a stage that was already complete - the flourish marks the moment, not
/// the fact.
class StageFlourish extends ConsumerStatefulWidget {
  const StageFlourish({
    super.key,
    required this.completed,
    required this.child,
  });

  /// Whether the stage is complete. The flourish fires on the change from false
  /// to true, never on a build that is already true.
  final bool completed;
  final Widget child;

  @override
  ConsumerState<StageFlourish> createState() => _StageFlourishState();
}

class _StageFlourishState extends ConsumerState<StageFlourish>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );

  @override
  void didUpdateWidget(StageFlourish oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.completed && widget.completed) _celebrate();
  }

  void _celebrate() {
    if (!AppMotion.reduce(context)) _controller.forward(from: 0);
    ref.read(soundServiceProvider).play(AppSound.stage);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduce(context)) return widget.child;
    final scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.03), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.03, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _controller, curve: AppMotion.curve));
    return ScaleTransition(
      key: const ValueKey('stage-flourish'),
      scale: scale,
      child: widget.child,
    );
  }
}
