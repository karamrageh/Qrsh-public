import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../../shared/widgets/qrsh_widgets.dart';

/// The front door, three steps.
///
/// It asks for nothing personal. There is no account system behind this, so a
/// name, an email or a phone number here would be collected for no reason and
/// stored for no purpose.
///
/// Skip is available on every step, and the last step ends in the first real
/// action rather than in an empty dashboard.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.settings, this.onFinish});

  final AppSettingsController settings;

  /// Called after the last step. The shell uses it to open the add sheet, so
  /// the first thing the user does is the thing the last step promised.
  final VoidCallback? onFinish;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const int _stepCount = 3;
  final PageController _controller = PageController();
  int _step = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    widget.settings.completeOnboarding();
    widget.onFinish?.call();
  }

  void _next() {
    if (_step == _stepCount - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: const Cubic(0.2, 0, 0, 1),
    );
  }

  ({String title, String body}) _content(int index, AppStrings s) {
    switch (index) {
      case 1:
        return (title: s.onboarding2Title, body: s.onboarding2Body);
      case 2:
        return (title: s.onboarding3Title, body: s.onboarding3Body);
      default:
        return (title: s.onboarding1Title, body: s.onboarding1Body);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const QrshWordmark(),
                      const Spacer(),
                      TextButton(onPressed: _finish, child: Text(s.skip)),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _stepCount,
                      onPageChanged: (i) => setState(() => _step = i),
                      itemBuilder: (context, index) {
                        final content = _content(index, s);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              content.title,
                              style: theme.textTheme.displayMedium,
                            ),
                            const SizedBox(height: AppDimensions.spaceMd),
                            Text(
                              content.body,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _stepCount; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.spaceXs,
                          ),
                          width: i == _step ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i == _step
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  QrshPrimaryButton(
                    label: _step == _stepCount - 1 ? s.addFirstAccount : s.next,
                    icon: _step == _stepCount - 1
                        ? Icons.add
                        : Icons.arrow_forward,
                    onPressed: _next,
                  ),
                  const SizedBox(height: AppDimensions.spaceSm),
                  TextButton(
                    onPressed: () => widget.settings.setLocale(
                      s.isArabic ? const Locale('en') : const Locale('ar'),
                    ),
                    child: Text(s.language),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
