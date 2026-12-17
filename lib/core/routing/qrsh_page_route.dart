import 'package:material_ui/material_ui.dart';

import '../motion/app_motion.dart';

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
         transitionDuration: reduceMotion ? Duration.zero : AppMotion.base,
         reverseTransitionDuration: reduceMotion
             ? Duration.zero
             : AppMotion.fast,
         pageBuilder: (context, animation, secondaryAnimation) =>
             builder(context),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           if (reduceMotion) return child;
           // It comes from the edge and goes back to it: a screen that fades in
           // place has no origin, and the way back is the same way it arrived.
           final forward = Directionality.of(context) == TextDirection.rtl
               ? -1.0
               : 1.0;
           final curve = CurvedAnimation(
             parent: animation,
             curve: AppMotion.curve,
             reverseCurve: AppMotion.curve,
           );
           final outgoing = CurvedAnimation(
             parent: secondaryAnimation,
             curve: AppMotion.curve,
             reverseCurve: AppMotion.curve,
           );
           return SlideTransition(
             position: Tween<Offset>(
               begin: Offset(0.06 * forward, 0),
               end: Offset.zero,
             ).animate(curve),
             child: FadeTransition(
               opacity: curve,
               child: SlideTransition(
                 position: Tween<Offset>(
                   begin: Offset.zero,
                   end: Offset(-0.03 * forward, 0),
                 ).animate(outgoing),
                 child: child,
               ),
             ),
           );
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
