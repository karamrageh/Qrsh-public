import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/design_tokens/app_theme.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/identity/domain/identity_service.dart';
import 'package:qrsh/features/identity/presentation/pages/login_page.dart';
import 'package:qrsh/features/identity/presentation/pages/otp_page.dart';

import '../../support/identity_fixtures.dart';

Future<AppSettingsController> _settings() async {
  final settings = AppSettingsController(storage: InMemorySettingsStorage());
  await settings.load();
  return settings;
}

Widget _host(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      flutter_localizations.GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      AppLocalizations(),
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

/// Taps something that may sit below the fold on the test viewport.
Future<void> _tapKey(WidgetTester tester, String key) async {
  final target = find.byKey(ValueKey(key));
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
}

Future<void> _pumpLogin(WidgetTester tester, IdentityService identity) async {
  final settings = await _settings();
  await identity.load();
  await tester.pumpWidget(
    _host(LoginPage(settings: settings, identity: identity)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the front door shows both ways in, as designed', (tester) async {
    await _pumpLogin(tester, testIdentity());

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email or phone number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot your password?'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Sign in with a code on your phone'), findsOneWidget);
    expect(find.text('No account yet?'), findsOneWidget);
    // One quiet line, so nobody believes a passcode encrypts the file.
    expect(
      find.text(
        'The passcode locks the app. It does not encrypt the file on this phone.',
      ),
      findsOneWidget,
    );
    expect(find.text('English'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
  });

  testWidgets('a wrong passcode is refused and the app stays locked', (
    tester,
  ) async {
    final identity = testIdentity(unlocked: false);
    await _pumpLogin(tester, identity);

    await tester.enterText(
      find.byKey(const ValueKey('login-identifier')),
      'name@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'not the password',
    );
    await _tapKey(tester, 'login-submit');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login-error')), findsOneWidget);
    expect(
      find.text('That password does not match the one on this device.'),
      findsOneWidget,
    );
    expect(identity.unlocked, isFalse);
  });

  testWidgets('the right passcode opens the app', (tester) async {
    final identity = testIdentity(unlocked: false);
    await _pumpLogin(tester, identity);

    await tester.enterText(
      find.byKey(const ValueKey('login-identifier')),
      'name@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      testPassword,
    );
    await _tapKey(tester, 'login-submit');
    await tester.pumpAndSettle();

    expect(identity.unlocked, isTrue);
    expect(find.byKey(const ValueKey('login-error')), findsNothing);
  });

  testWidgets('creating an account needs eight characters', (tester) async {
    final identity = testIdentity(hasAccount: false);
    await _pumpLogin(tester, identity);

    expect(find.text('Create your account'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('login-identifier')),
      'name@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'short',
    );
    await _tapKey(tester, 'login-submit');
    await tester.pumpAndSettle();

    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(identity.hasAccount, isFalse);

    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'a long passcode',
    );
    await _tapKey(tester, 'login-submit');
    await tester.pumpAndSettle();

    expect(identity.hasAccount, isTrue);
    expect(identity.unlocked, isTrue);
  });

  testWidgets('the code screen opens, and its code opens the app', (
    tester,
  ) async {
    final identity = testIdentity(unlocked: false);
    await _pumpLogin(tester, identity);

    final codeButton = find.byKey(const ValueKey('login-code'));
    await tester.ensureVisible(codeButton);
    await tester.pumpAndSettle();
    await tester.tap(codeButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(OtpPage), findsOneWidget);
    expect(find.text('Sign in with a code'), findsOneWidget);
    final code = identity.pendingChallenge!.code;

    final field = find.descendant(
      of: find.byKey(const ValueKey('otp-code')),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, '0000' == code ? '1111' : '0000');
    await tester.pump();
    final confirm = find.byKey(const ValueKey('otp-confirm'));
    await tester.ensureVisible(confirm);
    await tester.pump();
    await tester.tap(confirm);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const ValueKey('otp-error')), findsOneWidget);
    expect(identity.unlocked, isFalse);

    await tester.enterText(field, code);
    await tester.pump();
    await tester.ensureVisible(confirm);
    await tester.pump();
    await tester.tap(confirm);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(identity.unlocked, isTrue);
  });
}
