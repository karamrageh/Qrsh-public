import 'package:material_ui/material_ui.dart';

/// The one route transition QRSH uses.
///
/// A cross-fade, not a slide. The brand's motion language caps displacement at
/// 24 logical pixels, and Material's default page transition moves a full screen
/// width, which is roughly sixteen times that. A fade has no displacement at all.
///
/// Outgoing content fades on [Curves.easeInQuad] over 180ms while incoming
/// content fades on the brand curve over 320ms. Under reduced motion both
/// collapse to nothing and the screen is simply there.
class QrshPageRoute<T> extends PageRouteBuilder<T> {
  QrshPageRoute({
    required WidgetBuilder builder,
    bool reduceMotion = false,
    super.settings,
  }) : super(
         transitionDuration: reduceMotion
             ? Duration.zero
             : const Duration(milliseconds: 320),
         reverseTransitionDuration: reduceMotion
             ? Duration.zero
             : const Duration(milliseconds: 180),
         pageBuilder: (context, animation, secondaryAnimation) =>
             builder(context),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           if (reduceMotion) return child;
           final curve = CurvedAnimation(
             parent: animation,
             curve: const Cubic(0.2, 0, 0, 1),
             reverseCurve: Curves.easeInQuad,
           );
           return FadeTransition(opacity: curve, child: child);
         },
       );

  /// Pushes [page] with the QRSH transition, honouring the platform's
  /// reduced-motion setting.
  static Future<T?> push<T>(BuildContext context, Widget page) {
    return Navigator.of(context).push<T>(
      QrshPageRoute<T>(
        builder: (_) => page,
        reduceMotion: MediaQuery.disableAnimationsOf(context),
      ),
    );
  }
}
