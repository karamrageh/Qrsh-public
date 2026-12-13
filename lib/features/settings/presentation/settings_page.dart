import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_build_info.dart';
import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../../app/providers.dart';

/// The switch that turns demonstration data on and off, on every screen.
const demoDataSwitchKey = ValueKey('demo-data-switch');

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.settingsTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.spaceLg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    s.settingsSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  QrshCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.appearance,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppDimensions.spaceMd),
                        Wrap(
                          spacing: AppDimensions.spaceSm,
                          children: [
                            _Choice(
                              label: s.system,
                              selected: settings.themeMode == ThemeMode.system,
                              onTap: () =>
                                  settings.setThemeMode(ThemeMode.system),
                            ),
                            _Choice(
                              label: s.light,
                              selected: settings.themeMode == ThemeMode.light,
                              onTap: () =>
                                  settings.setThemeMode(ThemeMode.light),
                            ),
                            _Choice(
                              label: s.dark,
                              selected: settings.themeMode == ThemeMode.dark,
                              onTap: () =>
                                  settings.setThemeMode(ThemeMode.dark),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  QrshCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.languageAndRegion,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppDimensions.spaceMd),
                        Wrap(
                          spacing: AppDimensions.spaceSm,
                          children: [
                            _Choice(
                              label: s.english,
                              selected: settings.locale.languageCode == 'en',
                              onTap: () =>
                                  settings.setLocale(const Locale('en')),
                            ),
                            _Choice(
                              label: s.arabic,
                              selected: settings.locale.languageCode == 'ar',
                              onTap: () =>
                                  settings.setLocale(const Locale('ar')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  Text(s.data, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppDimensions.spaceXs),
                  QrshCard(
                    child: SwitchListTile(
                      key: demoDataSwitchKey,
                      contentPadding: EdgeInsets.zero,
                      value: settings.demoData,
                      onChanged: settings.setDemoData,
                      title: Text(s.useDemoData),
                      subtitle: Text(s.demoDataSubtitle),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  Text(
                    s.authLockApp,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppDimensions.spaceXs),
                  QrshCard(
                    child: ListTile(
                      key: const ValueKey('lock-app'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.lock_outline),
                      title: Text(s.authLockApp),
                      subtitle: Text(s.authLockBody),
                      onTap: () => ref.read(identityProvider).lock(),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  Text(s.about, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Text(
                    '${s.version} \u200E${AppBuildInfo.versionLabel}',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppDimensions.spaceXs),
                  SelectableText(
                    '${s.buildCommit} \u200E${AppBuildInfo.commitLabel}',
                    style: Theme.of(context).textTheme.labelMedium,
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

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
