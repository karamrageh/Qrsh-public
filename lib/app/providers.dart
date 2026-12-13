// ChangeNotifierProvider lives in the legacy entry point in Riverpod 3.
// The services are plain ChangeNotifiers; converting them to Notifier is a
// separate change and not one a provider graph needs.
import 'package:flutter_riverpod/legacy.dart';

import '../core/settings/app_settings_controller.dart';
import '../features/finance/finance_service.dart';
import '../features/identity/domain/identity_service.dart';

/// The application's two long-lived services, reachable from any screen.
///
/// Screens used to take these by constructor and subscribe to them by hand,
/// which meant every screen held its own copy of the state and could decide
/// its own figure. They are provided once here, overridden by the root widget
/// with the instances it owns, and watched by the screens that need them.
final settingsProvider = ChangeNotifierProvider<AppSettingsController>(
  (ref) => throw UnimplementedError(
    'settingsProvider must be overridden by the root widget',
  ),
);

final financeProvider = ChangeNotifierProvider<FinanceService>(
  (ref) => throw UnimplementedError(
    'financeProvider must be overridden by the root widget',
  ),
);

/// The front door. Screens read it to lock the app; the root widget owns the
/// instance so the gate and the settings row see the same state.
final identityProvider = ChangeNotifierProvider<IdentityService>(
  (ref) => throw UnimplementedError(
    'identityProvider must be overridden by the root widget',
  ),
);
