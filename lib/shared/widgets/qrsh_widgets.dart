import 'package:material_ui/material_ui.dart';

import '../../core/motion/app_motion.dart';
import '../../core/design_tokens/design_tokens.dart';

/// Reusable QRSH card with the approved calm surface treatment.
class QrshCard extends StatelessWidget {
  const QrshCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppDimensions.spaceMd),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: card,
    );
  }
}

class QrshPrimaryButton extends StatelessWidget {
  const QrshPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;

  /// Null disables the button, which is how a screen says "this is in flight,
  /// do not press it twice".
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      child: icon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: AppDimensions.iconSm),
                const SizedBox(width: AppDimensions.spaceSm),
                Text(label),
              ],
            ),
    );
  }
}

class QrshSecondaryButton extends StatelessWidget {
  const QrshSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;

  /// Null disables the button, the same contract as [QrshPrimaryButton].
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      child: icon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: AppDimensions.iconSm),
                const SizedBox(width: AppDimensions.spaceSm),
                Text(label),
              ],
            ),
    );
  }
}

class QrshTextField extends StatelessWidget {
  const QrshTextField({
    super.key,
    required this.label,
    this.controller,
    this.prefixIcon,
    this.obscureText = false,
  });

  final String label;
  final TextEditingController? controller;
  final IconData? prefixIcon;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
      ),
    );
  }
}

/// A money value with the dedicated numeric typeface and privacy masking.
class FinancialIndicator extends StatelessWidget {
  const FinancialIndicator({
    super.key,
    required this.label,
    required this.value,
    this.hidden = false,
    this.tone = FinancialTone.neutral,
    this.compact = false,
  });

  final String label;
  final String value;
  final bool hidden;
  final FinancialTone tone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = switch (tone) {
      FinancialTone.positive => AppColors.success,
      FinancialTone.negative => AppColors.error,
      FinancialTone.neutral => Theme.of(context).colorScheme.onSurface,
    };

    return QrshCard(
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              hidden ? AppStringsPlaceholder.masked : value,
              style: AppTypography.number(
                size: compact ? 20 : 26,
                color: hidden ? Theme.of(context).colorScheme.onSurface : color,
              ),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

enum FinancialTone { positive, negative, neutral }

class AppStringsPlaceholder {
  static const String masked = '••••••';
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}

class QrshEmptyState extends StatelessWidget {
  const QrshEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.dense = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Tighter spacing and a smaller mark, for an empty state that sits inside a
  /// card rather than filling a page. A card cannot absorb a page-sized empty
  /// state without pushing its own text out of view.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.all(
        dense ? AppDimensions.spaceLg : AppDimensions.spaceXl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: dense ? 32 : 44, color: theme.colorScheme.primary),
          SizedBox(
            height: dense ? AppDimensions.spaceSm : AppDimensions.spaceMd,
          ),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: dense ? AppDimensions.spaceXs : AppDimensions.spaceSm,
          ),
          Text(
            message,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppDimensions.spaceMd),
            QrshSecondaryButton(label: actionLabel!, onPressed: onAction!),
          ],
        ],
      ),
    );
  }
}

class QrshLoadingState extends StatelessWidget {
  const QrshLoadingState({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

/// Temporary text wordmark until the approved shark-Q asset is supplied.
class QrshWordmark extends StatelessWidget {
  const QrshWordmark({super.key, this.compact = false, this.label = 'QRSH'});

  final bool compact;

  /// The name set beside the mark. The lockup is all caps in the app; the login
  /// design sets it as "Qrsh" in Latin and "قرش" in Arabic, so the front door
  /// passes its own name rather than the mark being swapped for text.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/qrsh_mark.png',
          key: const ValueKey('qrsh-mark'),
          width: compact ? 28 : 40,
          height: compact ? 28 : 40,
          filterQuality: FilterQuality.high,
          semanticLabel: 'QRSH',
        ),
        SizedBox(width: compact ? 8 : 12),
        Text(
          label,
          style: AppTypography.number(
            size: compact ? 20 : 28,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

/// A failure the user has to act on, shown where the action is.
///
/// A snackbar is for something that happened and needs no answer: "account
/// deleted". A failure needs to stay on screen while the user reads it and
/// fixes the cause, so it renders in place, above the button that caused it.
class QrshInlineError extends StatelessWidget {
  const QrshInlineError({super.key, required this.message, this.icon});

  final String message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spaceSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon ?? Icons.error_outline,
            size: AppDimensions.iconSm,
            color: theme.colorScheme.error,
          ),
          const SizedBox(width: AppDimensions.spaceXs),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A money figure, rendered so it reads the same in either language.
///
/// Money is a left-to-right string: the digits, the grouping and the symbol
/// have an order of their own. Inside an Arabic paragraph the surrounding
/// direction would otherwise reorder it, so the figure is isolated and always
/// laid out LTR. The numerals stay Latin by design.
class QrshMoneyText extends StatefulWidget {
  const QrshMoneyText(
    this.text, {
    super.key,
    this.size = 14,
    this.color,
    this.semanticsLabel,
  });

  final String text;
  final double size;
  final Color? color;
  final String? semanticsLabel;

  @override
  State<QrshMoneyText> createState() => _QrshMoneyTextState();
}

class _QrshMoneyTextState extends State<QrshMoneyText> {
  @override
  Widget build(BuildContext context) {
    final text = Text(
      widget.text,
      key: ValueKey(widget.text),
      semanticsLabel: widget.semanticsLabel,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.start,
      style: AppTypography.number(
        size: widget.size,
        color: widget.color ?? Theme.of(context).colorScheme.onSurface,
      ),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      // A figure that changed says so: the new value comes in over 160ms while
      // the old one leaves. It never counts up from zero, because the number
      // that is true was never zero, and it always ends on the value itself.
      child: AppMotion.reduce(context)
          ? text
          : AnimatedSwitcher(
              duration: AppMotion.fast,
              switchInCurve: AppMotion.curve,
              switchOutCurve: AppMotion.curve,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.98, end: 1).animate(animation),
                  child: child,
                ),
              ),
              child: text,
            ),
    );
  }
}

/// A filter chip, per the design system: 34 high, full radius, a 1 px border,
/// and a selected state that is a tinted fill rather than a solid one.
///
/// A solid selected chip competes with the screen's primary button for the
/// same colour and the same weight, which is how a filter starts reading as a
/// call to action.
class QrshChip extends StatelessWidget {
  const QrshChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spaceMd,
          ),
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.16) : null,
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.55)
                  : theme.colorScheme.outline,
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
