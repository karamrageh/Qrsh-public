import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../../shared/widgets/qrsh_widgets.dart';

/// First-launch shell. It contains no product data and no sign-up flow.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.settings});

  final AppSettingsController settings;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 720;
            final content = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const QrshWordmark(),
                SizedBox(
                  height: wide ? AppDimensions.spaceXxl : AppDimensions.spaceXl,
                ),
                Text(s.onboardingTitle, style: theme.textTheme.displayMedium),
                const SizedBox(height: AppDimensions.spaceMd),
                Text(
                  s.onboardingBody,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceXl),
                QrshCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.insights_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppDimensions.spaceSm),
                          Text(
                            s.wealthOverview,
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spaceSm),
                      Text(
                        s.onboardingPreview,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceLg),
                Row(
                  children: [
                    QrshSecondaryButton(
                      label: s.language,
                      icon: Icons.language,
                      onPressed: () => settings.setLocale(
                        s.isArabic ? const Locale('en') : const Locale('ar'),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spaceMd),
                    Expanded(
                      child: QrshPrimaryButton(
                        label: s.getStarted,
                        icon: Icons.arrow_forward,
                        onPressed: settings.completeOnboarding,
                      ),
                    ),
                  ],
                ),
              ],
            );

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.spaceLg),
                  child: wide ? content : SingleChildScrollView(child: content),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
