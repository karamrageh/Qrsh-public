import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_build_info.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/routing/qrsh_page_route.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../backup/presentation/backup_page.dart';
import '../../../app/providers.dart';

/// The switch that turns demonstration data on and off, on every screen.
const demoDataSwitchKey = ValueKey('demo-data-switch');
const soundSwitchKey = ValueKey('sound-switch');

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _pickTheme(
    BuildContext context,
    AppSettingsController settings,
    AppStrings s,
  ) async {
    final picked = await showDialog<ThemeMode>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(s.theme),
        children: [
          for (final mode in ThemeMode.values)
            ListTile(
              key: ValueKey('theme-option-${mode.name}'),
              title: Text(switch (mode) {
                ThemeMode.light => s.light,
                ThemeMode.dark => s.dark,
                ThemeMode.system => s.system,
              }),
              trailing: settings.themeMode == mode
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.of(dialogContext).pop(mode),
            ),
        ],
      ),
    );
    if (picked != null) await settings.setThemeMode(picked);
  }

  Future<void> _pickLanguage(
    BuildContext context,
    AppSettingsController settings,
    AppStrings s,
  ) async {
    final picked = await showDialog<Locale>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(s.language),
        children: [
          for (final locale in const [Locale('en'), Locale('ar')])
            ListTile(
              key: ValueKey('language-option-${locale.languageCode}'),
              title: Text(locale.languageCode == 'ar' ? s.arabic : s.english),
              trailing: settings.locale.languageCode == locale.languageCode
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.of(dialogContext).pop(locale),
            ),
        ],
      ),
    );
    if (picked != null) await settings.setLocale(picked);
  }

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

                  _SettingsSection(
                    title: s.appearance,
                    rows: [
                      _SettingsRow(
                        key: const ValueKey('settings-theme-row'),
                        icon: Icons.brightness_6_outlined,
                        title: s.theme,
                        value: switch (settings.themeMode) {
                          ThemeMode.light => s.light,
                          ThemeMode.dark => s.dark,
                          ThemeMode.system => s.system,
                        },
                        onTap: () => _pickTheme(context, settings, s),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings-language-row'),
                        icon: Icons.translate_outlined,
                        title: s.language,
                        value: settings.locale.languageCode == 'ar'
                            ? s.arabic
                            : s.english,
                        onTap: () => _pickLanguage(context, settings, s),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),

                  _SettingsSection(
                    title: s.soundSection,
                    rows: [
                      _SettingsRow(
                        key: soundSwitchKey,
                        icon: Icons.volume_up_outlined,
                        title: s.soundTitle,
                        subtitle: s.soundSubtitle,
                        trailing: Switch(
                          value: settings.soundEnabled,
                          onChanged: settings.setSoundEnabled,
                        ),
                        onTap: () =>
                            settings.setSoundEnabled(!settings.soundEnabled),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),

                  _SettingsSection(
                    title: s.data,
                    rows: [
                      _SettingsRow(
                        key: demoDataSwitchKey,
                        icon: Icons.science_outlined,
                        title: s.useDemoData,
                        subtitle: s.demoDataSubtitle,
                        trailing: Switch(
                          value: settings.demoData,
                          onChanged: settings.setDemoData,
                        ),
                        onTap: () => settings.setDemoData(!settings.demoData),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),

                  _SettingsSection(
                    title: s.backupTitle,
                    rows: [
                      _SettingsRow(
                        key: const ValueKey('settings-backup-row'),
                        icon: Icons.backup_outlined,
                        title: s.backupOpen,
                        subtitle: s.backupIntro,
                        onTap: () => QrshPageRoute.push<void>(
                          context,
                          const BackupPage(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),

                  _SettingsSection(
                    title: s.authLockApp,
                    rows: [
                      _SettingsRow(
                        key: const ValueKey('lock-app'),
                        icon: Icons.lock_outline,
                        title: s.authLockApp,
                        subtitle: s.authLockBody,
                        onTap: () => ref.read(identityProvider).lock(),
                      ),
                    ],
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

/// One titled group of settings rows.
///
/// Every group is a title above a card of rows, so a new setting has one place
/// to go and the screen keeps one shape as it grows.
class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppDimensions.spaceXs,
            bottom: AppDimensions.spaceSm,
          ),
          child: Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        QrshCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, indent: AppDimensions.spaceLg),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One row: what it is on the left, its current value or control on the right.
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceMd,
        vertical: AppDimensions.spaceXs,
      ),
      leading: Icon(
        icon,
        size: AppDimensions.iconSm,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(title, style: theme.textTheme.bodyLarge),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      trailing:
          trailing ??
          (value == null || onTap == null
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      value!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spaceXs),
                    Icon(
                      Icons.chevron_right,
                      size: AppDimensions.iconSm,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                )),
      onTap: onTap,
    );
  }
}
