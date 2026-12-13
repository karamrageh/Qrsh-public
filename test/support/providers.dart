import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/app/providers.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/features/finance/finance_service.dart';

/// Puts a widget under test in front of the services it reads from providers.
///
/// Screens no longer take the services by constructor, so a test supplies them
/// the same way the app does: as provider overrides.
Widget withProviders(
  Widget child, {
  AppSettingsController? settings,
  FinanceService? finance,
}) {
  return ProviderScope(
    overrides: [
      if (settings != null)
        settingsProvider.overrideWith(
          (ref) => settings,
          disposeNotifier: false,
        ),
      if (finance != null)
        financeProvider.overrideWith((ref) => finance, disposeNotifier: false),
    ],
    child: child,
  );
}
