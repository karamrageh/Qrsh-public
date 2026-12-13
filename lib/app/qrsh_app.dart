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
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/shell/presentation/app_shell.dart';
import '../features/splash/presentation/splash_page.dart';
import '../shared/widgets/qrsh_widgets.dart';
import 'providers.dart';

const bool _isWeb = bool.fromEnvironment('dart.library.js_interop');

/// Root application widget. Owns persisted settings and the financial
/// persistence service, and selects either the first-launch onboarding shell
/// or the persistent application shell.
class QrshApp extends StatefulWidget {
  const QrshApp({super.key, this.settingsController, this.financeService});

  /// Injectable for tests and previews. The app creates its own controller
  /// and finance service when none are supplied.
  final AppSettingsController? settingsController;
  final FinanceService? financeService;

  @override
  State<QrshApp> createState() => _QrshAppState();
}

class _QrshAppState extends State<QrshApp> {
  late final AppSettingsController _settings;
  late final FinanceService _finance;
  late final bool _ownsController;
  late final bool _ownsFinance;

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
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    await _settings.load();
    if (_isWeb) _applyWebPreviewOverrides();
    await _finance.initialize();
    if (!mounted) return;
    setState(() => _ready = true);
  }

  /// Web-only query parameters are used for screenshot generation and manual
  /// preview. They have no effect on the Android build.
  void _applyWebPreviewOverrides() {
    final params = Uri.base.queryParameters;
    if (params['theme'] == 'dark') {
      _settings.setThemeMode(ThemeMode.dark);
    } else if (params['theme'] == 'light') {
      _settings.setThemeMode(ThemeMode.light);
    }
    if (params['lang'] == 'ar') {
      _settings.setLocale(const Locale('ar'));
    } else if (params['lang'] == 'en') {
      _settings.setLocale(const Locale('en'));
    }
    if (params['demo'] == 'false') {
      _settings.setDemoData(false);
    }
    if (params['screen'] != 'onboarding') {
      _settings.completeOnboarding();
    }
  }

  Widget _homeForPreview() {
    final screen = _isWeb ? Uri.base.queryParameters['screen'] : null;
    switch (screen) {
      case 'onboarding':
        return OnboardingPage(settings: _settings);
      case 'profile':
        return const ProfilePage();
      case 'settings':
        return const SettingsPage();
      case 'money':
        return AppShell(initialIndex: 1);
      case 'wealth':
        return AppShell(initialIndex: 2);
      case 'journey':
        return AppShell(initialIndex: 3);
      case 'quick-add':
        return AppShell(autoOpenQuickAdd: true);
      default:
        return _settings.onboardingComplete
            ? AppShell(autoOpenQuickAdd: _startWithAdd)
            : OnboardingPage(
                settings: _settings,
                onFinish: () => setState(() => _startWithAdd = true),
              );
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _settings.dispose();
    }
    if (_ownsFinance) {
      _finance.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _settings,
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
            home: _ready ? _homeForPreview() : const SplashPage(),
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
