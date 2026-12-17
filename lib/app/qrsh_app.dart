import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design_tokens/design_tokens.dart';
import '../core/localization/app_localizations.dart';
import '../core/settings/app_settings_controller.dart';
import '../features/finance/finance_service.dart';
import '../features/identity/domain/identity_service.dart';
import '../features/identity/presentation/pages/login_page.dart';
import '../features/shell/presentation/app_shell.dart';
import '../features/splash/presentation/splash_page.dart';
import '../shared/widgets/qrsh_widgets.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import 'preview_route.dart';
import 'providers.dart';

/// Root application widget. Owns persisted settings and the financial
/// persistence service, and selects either the first-launch onboarding shell
/// or the persistent application shell.
class QrshApp extends StatefulWidget {
  const QrshApp({
    super.key,
    this.settingsController,
    this.financeService,
    this.identityService,
  });

  /// Injectable for tests and previews. The app creates its own controller,
  /// finance service and front door when none are supplied.
  final AppSettingsController? settingsController;
  final FinanceService? financeService;
  final IdentityService? identityService;

  @override
  State<QrshApp> createState() => _QrshAppState();
}

class _QrshAppState extends State<QrshApp> {
  late final AppSettingsController _settings;
  late final FinanceService _finance;
  late final bool _ownsController;
  late final bool _ownsFinance;
  late final IdentityService _identity;
  late final bool _ownsIdentity;

  /// False until settings and the finance service have both finished loading.
  /// The splash covers exactly that window.
  bool _ready = false;

  /// Set when onboarding finishes, so the shell opens the add sheet and the
  /// last onboarding step delivers what it promised.
  bool _startWithAdd = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.settingsController == null;
    _settings = widget.settingsController ?? AppSettingsController();
    _ownsFinance = widget.financeService == null;
    _finance = widget.financeService ?? FinanceService(settings: _settings);
    _ownsIdentity = widget.identityService == null;
    _identity = widget.identityService ?? IdentityService();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    await _settings.load();
    applyPreviewOverrides(_settings);
    await _identity.load();
    await _finance.initialize();
    if (!mounted) return;
    setState(() => _ready = true);
  }

  /// The screen the app opens: the preview entry point when a web preview
  /// asked for one, otherwise onboarding or the shell.
  Widget _startScreen() {
    final preview = previewScreen(_settings);
    if (preview != null) return preview;
    if (!_settings.onboardingComplete) {
      return OnboardingPage(
        settings: _settings,
        onFinish: () => setState(() => _startWithAdd = true),
      );
    }
    // Onboarding collects nothing personal; the front door is where the
    // account is made, and the app does not open until it is unlocked.
    if (!_identity.unlocked) {
      return LoginPage(settings: _settings, identity: _identity);
    }
    return AppShell(autoOpenQuickAdd: _startWithAdd);
  }

  @override
  void dispose() {
    if (_ownsController) {
      _settings.dispose();
    }
    if (_ownsFinance) {
      _finance.dispose();
    }
    if (_ownsIdentity) {
      _identity.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_settings, _identity]),
      builder: (context, _) {
        // The two services this widget owns are the ones every screen sees.
        return ProviderScope(
          overrides: [
            settingsProvider.overrideWith(
              (ref) => _settings,
              disposeNotifier: false,
            ),
            financeProvider.overrideWith(
              (ref) => _finance,
              disposeNotifier: false,
            ),
            identityProvider.overrideWith(
              (ref) => _identity,
              disposeNotifier: false,
            ),
            // The backup service is built here, from the services this widget
            // owns, so nothing below has to read a provider that only exists in
            // this scope.
            backupServiceProvider.overrideWith(
              (ref) => buildBackupService(
                database: _finance.database,
                storage: _settings.storage,
              ),
            ),
          ],
          child: MaterialApp(
            title: 'QRSH',
            debugShowCheckedModeBanner: false,
            locale: _settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              // Flutter 3.50 moves this delegate into material_ui; it is the
              // same GlobalMaterialLocalizations.delegate required by the brief.
              GlobalMaterialLocalizations.delegate,
              flutter_localizations.GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              AppLocalizations(),
            ],
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _settings.themeMode,
            home: _ready ? _startScreen() : const SplashPage(),
          ),
        );
      },
    );
  }
}

/// Legacy Sprint 0 startup view retained for backward compatibility.
/// Sprint 1 uses [OnboardingPage] and [AppShell] instead.
class QrshStartupView extends StatelessWidget {
  const QrshStartupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QRSH')),
      body: const Center(child: QrshWordmark()),
    );
  }
}
