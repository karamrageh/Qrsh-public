import 'package:material_ui/material_ui.dart';

import '../../../../core/design_tokens/design_tokens.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/routing/qrsh_page_route.dart';
import '../../../../core/settings/app_settings_controller.dart';
import '../../../../shared/widgets/qrsh_widgets.dart';
import '../../domain/identity_identifier.dart';
import '../../domain/identity_service.dart';
import '../widgets/auth_chrome.dart';
import 'otp_page.dart';

/// Which job the same form is doing: opening an account that exists on this
/// device, or making the one it signs in with.
enum LoginMode { signIn, create }

/// The front door.
///
/// It is a real passcode gate, and the copy says exactly what it is: the
/// passcode is checked on this phone, and nothing is sent anywhere. What it is
/// not is a server account, so "Forgot your password?" tells the truth about
/// there being no reset to email and offers to remove the lock instead.
class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.settings,
    required this.identity,
    this.initialMode,
  });

  final AppSettingsController settings;
  final IdentityService identity;
  final LoginMode? initialMode;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _password = TextEditingController();

  late LoginMode _mode =
      widget.initialMode ??
      (widget.identity.hasAccount ? LoginMode.signIn : LoginMode.create);

  bool _obscure = true;
  bool _busy = false;
  String? _identifierError;
  String? _passwordError;
  String? _failure;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  AppStrings get _s => AppLocalizations.of(context);

  String _message(IdentityFailure failure, AppStrings s) {
    return switch (failure) {
      IdentityFailure.identifierInvalid => s.authIdentifierInvalid,
      IdentityFailure.passwordRequired => s.authPasswordRequired,
      IdentityFailure.passwordTooShort => s.authPasswordTooShort,
      IdentityFailure.accountExists => s.authAccountExists,
      IdentityFailure.unknownAccount => s.authUnknownAccount,
      IdentityFailure.wrongPassword => s.authWrongPassword,
      IdentityFailure.wrongCode => s.otpWrongCode,
      IdentityFailure.codeExpired => s.otpExpired,
    };
  }

  Future<void> _submit() async {
    if (_busy) return;
    final s = _s;
    final identifier = _identifier.text;
    final password = _password.text;

    setState(() {
      _identifierError = null;
      _passwordError = null;
      _failure = null;
    });

    if (!IdentityIdentifier.isValid(identifier)) {
      setState(() => _identifierError = s.authIdentifierInvalid);
      return;
    }
    if (password.isEmpty) {
      setState(() => _passwordError = s.authPasswordRequired);
      return;
    }
    if (_mode == LoginMode.create &&
        password.length < IdentityService.minPasswordLength) {
      setState(() => _passwordError = s.authPasswordTooShort);
      return;
    }

    setState(() => _busy = true);
    try {
      if (_mode == LoginMode.create) {
        await widget.identity.createAccount(identifier, password);
      } else {
        await widget.identity.signIn(identifier, password);
      }
    } on IdentityException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failure = _message(error.failure, s);
      });
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
  }

  void _switchMode() {
    setState(() {
      _mode = _mode == LoginMode.signIn ? LoginMode.create : LoginMode.signIn;
      _identifierError = null;
      _passwordError = null;
      _failure = null;
    });
  }

  Future<void> _showForgotPassword() async {
    final s = _s;
    final theme = Theme.of(context);
    final remove = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.spaceLg,
            AppDimensions.spaceSm,
            AppDimensions.spaceLg,
            AppDimensions.spaceLg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.authForgotTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppDimensions.spaceSm),
              Text(
                s.authForgotBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),
              QrshPrimaryButton(
                label: s.authResetLock,
                onPressed: () => Navigator.of(sheetContext).pop(true),
              ),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(false),
                child: Text(s.authCancel),
              ),
            ],
          ),
        ),
      ),
    );
    if (remove != true || !mounted) return;
    await widget.identity.removeLock();
    if (!mounted) return;
    setState(() {
      _mode = LoginMode.create;
      _password.clear();
      _failure = null;
      _identifierError = null;
      _passwordError = null;
    });
  }

  Future<void> _openCodeSignIn() async {
    await QrshPageRoute.push<void>(context, OtpPage(identity: widget.identity));
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    final theme = Theme.of(context);
    final creating = _mode == LoginMode.create;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AppDimensions.spaceLg),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - AppDimensions.spaceXl,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AuthLanguageToggle(
                            locale: widget.settings.locale,
                            onChanged: widget.settings.setLocale,
                          ),
                          const SizedBox(height: AppDimensions.spaceXl),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: QrshWordmark(label: s.authAppName),
                          ),
                          const SizedBox(height: AppDimensions.spaceLg),
                          Text(
                            creating ? s.authCreateTitle : s.authSignInTitle,
                            style: theme.textTheme.displayMedium,
                          ),
                          const SizedBox(height: AppDimensions.spaceSm),
                          Text(
                            creating
                                ? s.authCreateSubtitle
                                : s.authSignInSubtitle,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spaceSm),
                          Text(
                            s.authPasscodeScope,
                            key: const ValueKey('login-passcode-scope'),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spaceLg),
                          AuthFieldLabel(text: s.authIdentifierLabel),
                          TextField(
                            key: const ValueKey('login-identifier'),
                            controller: _identifier,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            autofillHints: const [
                              AutofillHints.username,
                              AutofillHints.email,
                              AutofillHints.telephoneNumber,
                            ],
                            decoration: InputDecoration(
                              hintText: s.authIdentifierHint,
                              errorText: _identifierError,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spaceMd),
                          AuthFieldLabel(text: s.authPasswordLabel),
                          TextField(
                            key: const ValueKey('login-password'),
                            controller: _password,
                            obscureText: _obscure,
                            textInputAction: TextInputAction.done,
                            autofillHints: creating
                                ? const [AutofillHints.newPassword]
                                : const [AutofillHints.password],
                            onSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              hintText: creating ? s.authPasswordHint : null,
                              errorText: _passwordError,
                              suffixIcon: IconButton(
                                key: const ValueKey('login-show-password'),
                                tooltip: _obscure
                                    ? s.authShowPassword
                                    : s.authHidePassword,
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: AppDimensions.iconSm,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                          ),
                          if (!creating)
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                key: const ValueKey('login-forgot'),
                                onPressed: _showForgotPassword,
                                style: TextButton.styleFrom(
                                  foregroundColor: theme.colorScheme.primary,
                                ),
                                child: Text(s.authForgotPassword),
                              ),
                            ),
                          const SizedBox(height: AppDimensions.spaceSm),
                          if (_failure != null)
                            QrshInlineError(
                              key: const ValueKey('login-error'),
                              message: _failure!,
                            ),
                          SizedBox(
                            height: 56,
                            child: _busy
                                ? FilledButton(
                                    onPressed: null,
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  )
                                : QrshPrimaryButton(
                                    key: const ValueKey('login-submit'),
                                    label: creating
                                        ? s.authCreate
                                        : s.authSignIn,
                                    onPressed: _submit,
                                  ),
                          ),
                          if (!creating) ...[
                            const SizedBox(height: AppDimensions.spaceLg),
                            AuthOrDivider(label: s.authOr),
                            const SizedBox(height: AppDimensions.spaceLg),
                            SizedBox(
                              height: 56,
                              child: QrshSecondaryButton(
                                key: const ValueKey('login-code'),
                                label: s.authSignInWithCode,
                                onPressed: _openCodeSignIn,
                              ),
                            ),
                          ],
                          const Spacer(),
                          const SizedBox(height: AppDimensions.spaceXl),
                          AuthFooter(
                            question: creating
                                ? s.authHaveAccount
                                : s.authNoAccount,
                            action: creating
                                ? s.authSignInInstead
                                : s.authCreateOne,
                            legal: s.authLegal,
                            onAction: _switchMode,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
