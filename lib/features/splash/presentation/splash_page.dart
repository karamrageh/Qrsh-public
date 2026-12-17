import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/motion/app_motion.dart';
import '../../../shared/widgets/qrsh_widgets.dart';

/// The front door.
///
/// It exists to cover the window in which settings and the finance service are
/// loading, so the first thing a user sees is the mark rather than a screen
/// that fills in behind them. It adds no delay of its own: the app shows it
/// only while initialisation is genuinely incomplete.
///
/// The mark settles in over 400ms and the name follows it: one arrival, the
/// same curve as the rest of the app, and nothing that can stutter on a cold
/// start. Reduced motion shows both at once.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: reduceMotion
            ? const QrshWordmark()
            : FadeTransition(
                opacity: CurvedAnimation(
                  parent: _controller,
                  curve: AppMotion.curve,
                ),
                child: ScaleTransition(
                  key: const ValueKey('splash-scale'),
                  scale: Tween<double>(begin: 0.94, end: 1).animate(
                    CurvedAnimation(
                      parent: _controller,
                      curve: AppMotion.curve,
                    ),
                  ),
                  child: const QrshWordmark(),
                ),
              ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.spaceLg),
          child: Text(
            'QRSH',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium,
          ),
        ),
      ),
    );
  }
}
