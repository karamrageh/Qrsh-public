import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../domain/account_backup_service.dart';

/// The backup screen.
///
/// It shows the state [AccountBackupService] owns and calls it; it computes no
/// figure of its own. The model is the one everybody already knows: sign in
/// once, the copy goes to your own account by itself, and a new phone signed in
/// to the same account gets it back. There is no folder to pick and no code to
/// keep.
class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({
    super.key,
    this.service,
    this.readyDeadline = const Duration(seconds: 12),
  });

  /// Injected by tests. In the app the service comes from the provider graph.
  final AccountBackupService? service;

  /// The longest this screen may wait for anything before it draws a state.
  ///
  /// The deadline is the screen's own, not only the service's: a future that
  /// never completes anywhere under this screen - the plugin setting itself up,
  /// the service being built, the account being asked - must end in a card he
  /// can read and a button he can press. A spinner with nothing behind it is
  /// the defect this screen has now been twice.
  final Duration readyDeadline;

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  AccountBackupService? _service;
  BackupStatus? _status;
  bool _busy = false;
  bool _started = false;

  /// Set when the screen could not get a state at all: the service never came
  /// up, or the account never answered. The screen draws this as a card with a
  /// retry, never as a spinner.
  BackupStatus? _bootProblem;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  Future<void> _start() async {
    if (mounted) {
      setState(() {
        _status = null;
        _bootProblem = null;
      });
    }
    final injected = widget.service;
    if (injected != null) return _load(injected);
    try {
      final service = await ref
          .read(backupServiceProvider.future)
          .timeout(widget.readyDeadline);
      if (!mounted) return;
      if (service == null) {
        setState(() => _bootProblem = _boot(BackupFailure.unknown, null));
        return;
      }
      await _load(service);
    } on TimeoutException catch (error) {
      if (mounted) {
        setState(
          () => _bootProblem = _boot(BackupFailure.unreachable, '$error'),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _bootProblem = _boot(BackupFailure.unknown, '$error'));
      }
    }
  }

  Future<void> _load(AccountBackupService service) async {
    _service = service;
    try {
      final status = await service.load().timeout(widget.readyDeadline);
      if (mounted) setState(() => _status = status);
    } on TimeoutException catch (error) {
      if (mounted) {
        setState(
          () => _bootProblem = _boot(BackupFailure.unreachable, '$error'),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _bootProblem = _boot(BackupFailure.unknown, '$error'));
      }
    }
  }

  /// A problem with the screen itself rather than with the copy: it carries the
  /// step so the card can say what it was doing, and the words so he can send
  /// them.
  BackupStatus _boot(BackupFailure failure, String? details) => BackupStatus(
    failure: failure,
    failedStep: BackupStep.load,
    details: details,
  );

  /// Repeats the step that failed, rather than starting the screen over: a copy
  /// that failed to write does not need the status read again.
  void _retryStep(BackupStatus status) {
    switch (status.failedStep) {
      case BackupStep.signIn:
        _signIn();
      case BackupStep.write:
        _backupNow();
      case BackupStep.restore:
        _restore();
      case BackupStep.load:
      case null:
        _retry();
    }
  }

  /// Tries the whole start again, from the provider down. The service is thrown
  /// away first so a plugin that failed to set itself up gets a fresh attempt.
  void _retry() {
    ref.invalidate(backupServiceProvider);
    _start();
  }

  Future<void> _run(
    Future<BackupStatus> Function(AccountBackupService) work,
  ) async {
    final service = _service;
    if (service == null || _busy) return;
    setState(() => _busy = true);
    final status = await work(service);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = status;
    });
  }

  Future<void> _signIn() => _run((service) => service.signIn());

  Future<void> _signOut() => _run((service) => service.signOut());

  Future<void> _backupNow() async {
    await _run((service) => service.backupNow());
    if (!mounted) return;
    final failure = _status?.failure;
    _say(failure == null ? AppLocalizations.of(context).backupDone : null);
  }

  Future<void> _restore() async {
    final s = AppLocalizations.of(context);
    final service = _service;
    if (service == null || _busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.backupRestore),
        content: Text(s.backupRestoreBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.backupCancel),
          ),
          FilledButton(
            key: const ValueKey('backup-restore-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.backupRestoreConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    // The database holds the file a restore replaces: close it first, or the
    // write lands under an open connection and appears to do nothing.
    await ref.read(financeProvider).close();
    final path = await service.restore();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = service.status;
    });
    if (path != null) await _showReopen(s.backupRestored);
  }

  Future<void> _showReopen(String message) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).backupCancel),
          ),
        ],
      ),
    );
  }

  void _say(String? message) {
    if (message == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = _status;

    return Scaffold(
      appBar: AppBar(title: Text(s.backupTitle)),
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
                  Text(s.backupIntro, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppDimensions.spaceLg),
                  if (status == null && _bootProblem != null) ...[
                    _FailureCard(
                      status: _bootProblem!,
                      strings: s,
                      onRetry: _retry,
                    ),
                  ] else if (status == null)
                    QrshLoadingState(label: s.backupTitle)
                  else ...[
                    _AccountCard(
                      status: status,
                      strings: s,
                      busy: _busy,
                      onSignIn: _signIn,
                      onSignOut: _signOut,
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),
                    if (status.signedIn)
                      _CopyCard(
                        status: status,
                        strings: s,
                        busy: _busy,
                        onBackup: _backupNow,
                        onRestore: _restore,
                      ),
                    if (status.failure != null) ...[
                      const SizedBox(height: AppDimensions.spaceMd),
                      _FailureCard(
                        status: status,
                        strings: s,
                        onRetry: _busy ? null : () => _retryStep(status),
                      ),
                    ],
                    const SizedBox(height: AppDimensions.spaceMd),
                    _WhatCard(strings: s),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.status,
    required this.strings,
    required this.busy,
    required this.onSignIn,
    required this.onSignOut,
  });

  final BackupStatus status;
  final AppStrings strings;
  final bool busy;
  final VoidCallback onSignIn;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final signedIn = status.signedIn;

    return QrshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                signedIn ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                color: signedIn
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppDimensions.spaceSm),
              Expanded(
                child: Text(
                  strings.backupAccount,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          if (signedIn) ...[
            Text(
              '${strings.backupSignedIn} ${status.signedInAs}',
              key: const ValueKey('backup-account'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const ValueKey('backup-sign-out'),
                onPressed: busy ? null : onSignOut,
                child: Text(strings.backupSignOut),
              ),
            ),
          ] else ...[
            Text(strings.backupSignInBody, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppDimensions.spaceMd),
            QrshPrimaryButton(
              key: const ValueKey('backup-sign-in'),
              label: strings.backupSignIn,
              onPressed: busy ? null : onSignIn,
            ),
          ],
        ],
      ),
    );
  }
}

class _CopyCard extends StatelessWidget {
  const _CopyCard({
    required this.status,
    required this.strings,
    required this.busy,
    required this.onBackup,
    required this.onRestore,
  });

  final BackupStatus status;
  final AppStrings strings;
  final bool busy;
  final VoidCallback onBackup;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasCopy = status.hasCopy;

    return QrshCard(
      key: const ValueKey('backup-status'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.backupCopyTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppDimensions.spaceSm),
          if (hasCopy)
            Text(
              strings.backupLastLine(
                _when(status.lastWrittenAt!),
                _size(status.lastSizeBytes ?? 0),
              ),
              key: const ValueKey('backup-last'),
              style: theme.textTheme.bodyMedium,
            )
          else ...[
            Text(
              strings.backupCopyNever,
              key: const ValueKey('backup-never'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppDimensions.spaceXs),
            Text(strings.backupCopyNeverBody, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: AppDimensions.spaceMd),
          QrshPrimaryButton(
            key: const ValueKey('backup-now'),
            label: strings.backupNow,
            onPressed: busy ? null : onBackup,
          ),
          if (hasCopy) ...[
            const SizedBox(height: AppDimensions.spaceSm),
            OutlinedButton(
              key: const ValueKey('backup-restore'),
              onPressed: busy ? null : onRestore,
              child: Text(strings.backupRestore),
            ),
          ],
        ],
      ),
    );
  }
}

/// What went wrong, which step it was, and the raw line underneath.
///
/// The named sentence is for reading; the step is for knowing where to look;
/// the details are for sending to someone who can fix it. All three exist
/// because "something unexpected happened" was all the last version could say,
/// and that is not a bug report.
class _FailureCard extends StatefulWidget {
  const _FailureCard({
    required this.status,
    required this.strings,
    required this.onRetry,
  });

  final BackupStatus status;
  final AppStrings strings;
  final VoidCallback? onRetry;

  @override
  State<_FailureCard> createState() => _FailureCardState();
}

class _FailureCardState extends State<_FailureCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = widget.strings;
    final status = widget.status;
    final failure = status.failure ?? BackupFailure.unknown;
    final details = status.details;

    return QrshCard(
      key: const ValueKey('backup-failure'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, color: theme.colorScheme.error),
              const SizedBox(width: AppDimensions.spaceSm),
              Expanded(
                child: Text(
                  _messageFor(failure, strings),
                  key: const ValueKey('backup-failure-message'),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          if (status.failedStep != null) ...[
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              '${strings.backupFailedAt} ${_stepLabel(status.failedStep!, strings)}',
              key: const ValueKey('backup-failure-step'),
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (details != null && details.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spaceXs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const ValueKey('backup-details-toggle'),
                onPressed: () => setState(() => _open = !_open),
                child: Text(strings.backupDetails),
              ),
            ),
            if (_open)
              SelectableText(
                details,
                key: const ValueKey('backup-details'),
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  fontFamilyFallback: const ['monospace'],
                ),
              ),
          ],
          const SizedBox(height: AppDimensions.spaceSm),
          QrshPrimaryButton(
            key: const ValueKey('backup-retry'),
            label: strings.backupRetry,
            onPressed: widget.onRetry,
          ),
        ],
      ),
    );
  }

  static String _stepLabel(BackupStep step, AppStrings strings) {
    return switch (step) {
      BackupStep.load => strings.backupStepLoad,
      BackupStep.signIn => strings.backupStepSignIn,
      BackupStep.write => strings.backupStepWrite,
      BackupStep.restore => strings.backupStepRestore,
    };
  }

  static String _messageFor(BackupFailure failure, AppStrings strings) {
    return switch (failure) {
      BackupFailure.notSignedIn => strings.backupFailNotSignedIn,
      BackupFailure.needsSignIn => strings.backupFailNeedsSignIn,
      BackupFailure.unreachable => strings.backupFailUnreachable,
      BackupFailure.unreadable => strings.backupFailUnreadable,
      BackupFailure.noCopy => strings.backupFailNoCopy,
      BackupFailure.signInNoNetwork => strings.backupFailSignInNetwork,
      BackupFailure.signInNotAllowed => strings.backupFailSignInNotAllowed,
      BackupFailure.signInRefused => strings.backupFailSignInRefused,
      BackupFailure.notConfigured => strings.backupFailNotConfigured,
      BackupFailure.unknown => strings.backupFailUnknown,
    };
  }
}

class _WhatCard extends StatelessWidget {
  const _WhatCard({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return QrshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.backupWhatIsIn, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(strings.backupWhatIsOut, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppDimensions.spaceSm),
          Text(
            strings.backupEncryption,
            key: const ValueKey('backup-encryption'),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// The copy's time, as a person reads it: the date the app already uses, then
/// the clock time. Local time on purpose: he compares it to his own day.
String _when(DateTime at) {
  final hour = at.hour.toString().padLeft(2, '0');
  final minute = at.minute.toString().padLeft(2, '0');
  return '${AppFinanceFormat.date(at)} $hour:$minute';
}

/// A size a person can judge: bytes only while they are small, then KB, then MB.
String _size(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(0)} KB';
  return '${(kb / 1024).toStringAsFixed(1)} MB';
}
