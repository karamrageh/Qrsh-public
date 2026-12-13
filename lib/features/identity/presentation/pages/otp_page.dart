import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/design_tokens/design_tokens.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../shared/widgets/qrsh_widgets.dart';
import '../../domain/identity_service.dart';
import '../widgets/auth_code_field.dart';

/// The code screen, as designed: four boxes, a countdown, a way back.
///
/// The design has the code arrive by SMS. There is no SMS service in this
/// build, so the code is made on the device and shown in the card, and the card
/// says so. Nothing else about the screen changes: when an account service is
/// connected, `IdentityService.sendCode` returns a server-issued code and the
/// card goes back to the design's hint.
class OtpPage extends StatefulWidget {
  const OtpPage({super.key, required this.identity});

  final IdentityService identity;

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  static const int _resendSeconds = 30;

  final TextEditingController _code = TextEditingController();
  final FocusNode _focus = FocusNode();

  late OtpChallenge _challenge = widget.identity.sendCode();
  Timer? _timer;
  int _remaining = _resendSeconds;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _code.addListener(_onCodeChanged);
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code
      ..removeListener(_onCodeChanged)
      ..dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onCodeChanged() => setState(() {});

  void _startCountdown() {
    _timer?.cancel();
    _remaining = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remaining <= 1) {
        timer.cancel();
        setState(() => _remaining = 0);
        return;
      }
      setState(() => _remaining -= 1);
    });
  }

  void _resend() {
    setState(() {
      _challenge = widget.identity.sendCode();
      _error = null;
      _code.clear();
    });
    _startCountdown();
    _focus.requestFocus();
  }

  Future<void> _confirm() async {
    if (_busy || _code.text.length != IdentityService.codeLength) return;
    final s = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.identity.verifyCode(_code.text);
    } on IdentityException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.failure == IdentityFailure.codeExpired
            ? s.otpExpired
            : s.otpWrongCode;
      });
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final complete = _code.text.length == IdentityService.codeLength;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.spaceLg),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - AppDimensions.spaceXl,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _CircleButton(
                              key: const ValueKey('otp-back'),
                              tooltip: s.otpBack,
                              icon: Icons.arrow_back_ios_new,
                              onTap: () => Navigator.of(context).maybePop(),
                            ),
                            const SizedBox(width: AppDimensions.spaceMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.otpTitle,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: AppDimensions.spaceXs),
                                  Text(
                                    '${s.otpSentTo} ${_challenge.deliveredTo}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spaceXl),
                        Text(
                          s.otpEnterCode,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceMs),
                        AuthCodeField(
                          key: const ValueKey('otp-code'),
                          controller: _code,
                          focusNode: _focus,
                          hasError: _error != null,
                          semanticLabel: s.otpCodeField,
                        ),
                        const SizedBox(height: AppDimensions.spaceSm),
                        Row(
                          children: [
                            Expanded(
                              child: _remaining > 0
                                  ? Text(
                                      '${s.otpResendIn} $_remaining'
                                      '${s.otpSecondsSuffix}',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    )
                                  : TextButton(
                                      key: const ValueKey('otp-resend'),
                                      onPressed: _resend,
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        foregroundColor: scheme.primary,
                                      ),
                                      child: Text(s.otpResend),
                                    ),
                            ),
                            TextButton(
                              key: const ValueKey('otp-change-number'),
                              onPressed: () => Navigator.of(context).maybePop(),
                              style: TextButton.styleFrom(
                                foregroundColor: scheme.primary,
                              ),
                              child: Text(s.otpChangeNumber),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spaceMd),
                        QrshCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.otpDeviceDelivery,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: AppDimensions.spaceMs),
                              Row(
                                children: [
                                  Text(
                                    s.otpYourCode,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                  ),
                                  const SizedBox(width: AppDimensions.spaceSm),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDimensions.spaceMs,
                                      vertical: AppDimensions.spaceXs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(
                                        AppDimensions.radiusSm,
                                      ),
                                    ),
                                    child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Text(
                                        _challenge.code,
                                        key: const ValueKey(
                                          'otp-delivered-code',
                                        ),
                                        style: AppTypography.number(
                                          size: 20,
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: AppDimensions.spaceSm),
                          QrshInlineError(
                            key: const ValueKey('otp-error'),
                            message: _error!,
                          ),
                        ],
                        const Spacer(),
                        TextButton(
                          key: const ValueKey('otp-use-password'),
                          onPressed: () => Navigator.of(context).maybePop(),
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.primary,
                          ),
                          child: Text(s.otpUsePassword),
                        ),
                        const SizedBox(height: AppDimensions.spaceSm),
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
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                )
                              : QrshPrimaryButton(
                                  key: const ValueKey('otp-confirm'),
                                  label: s.otpConfirm,
                                  onPressed: complete ? _confirm : null,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: AppDimensions.touchTarget,
      height: AppDimensions.touchTarget,
      child: IconButton.outlined(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, size: AppDimensions.iconSm),
        style: IconButton.styleFrom(
          side: BorderSide(color: scheme.outlineVariant),
          foregroundColor: scheme.onSurface,
        ),
      ),
    );
  }
}
