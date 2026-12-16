import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../domain/backup_envelope.dart';
import '../domain/backup_service.dart';

/// The backup screen.
///
/// It shows the state [BackupService] owns and calls it; it computes no figure
/// of its own. A backup that silently stops is worse than none, so "no backup
/// yet" and "backups have stopped" are as loud as the good state.
class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key, this.service});

  /// Injected by tests. In the app the service comes from the provider graph.
  final BackupService? service;

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  BackupStatus? _status;
  bool _busy = false;
  bool _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    // The service is a future in the app (it needs the documents directory) and
    // a value in tests, so it is resolved once here rather than in build.
    final injected = widget.service;
    if (injected != null) {
      _load(injected);
    } else {
      ref.read(backupServiceProvider.future).then((service) {
        if (service != null && mounted) _load(service);
      });
    }
  }

  BackupService? _service;

  Future<void> _load(BackupService service) async {
    _service = service;
    final status = await service.load();
    if (mounted) setState(() => _status = status);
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
                  if (status == null)
                    QrshLoadingState(label: s.backupTitle)
                  else ...[
                    _StatusCard(status: status, strings: s),
                    const SizedBox(height: AppDimensions.spaceMd),
                    _FolderCard(
                      status: status,
                      strings: s,
                      onChoose: _busy ? null : _chooseFolder,
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),
                    QrshPrimaryButton(
                      key: const ValueKey('backup-now'),
                      label: s.backupNow,
                      onPressed: _busy ? null : _backupNow,
                    ),
                    const SizedBox(height: AppDimensions.spaceSm),
                    QrshSecondaryButton(
                      key: const ValueKey('backup-restore'),
                      label: s.backupRestore,
                      onPressed: _busy ? null : _restore,
                    ),
                    const SizedBox(height: AppDimensions.spaceLg),
                    Text(
                      s.backupWhatIsIn,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceXs),
                    Text(
                      s.backupWhatIsOut,
                      key: const ValueKey('backup-what-is-out'),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _chooseFolder() async {
    final service = _service;
    if (service == null) return;
    final granted = await service.chooseFolder();
    if (!mounted) return;
    await _load(service);
    if (!granted && mounted) _say(AppLocalizations.of(context).backupStopped);
  }

  /// The first backup shows the recovery code once. It is generated here, shown
  /// here, and never stored: this dialog is the only time he will see it.
  Future<void> _backupNow() async {
    final service = _service;
    if (service == null) return;
    final s = AppLocalizations.of(context);
    final passphrase = TextEditingController();
    final code = BackupEnvelope.generateRecoveryCode();
    var saved = false;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final ready = saved && passphrase.text.trim().isNotEmpty;
          return AlertDialog(
            title: Text(s.backupNow),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QrshTextField(
                    controller: passphrase,
                    label: s.backupPassphrase,
                  ),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Text(
                    s.backupPassphraseHint,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  Text(
                    s.backupRecoveryCode,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppDimensions.spaceXs),
                  SelectableText(
                    code,
                    key: const ValueKey('backup-recovery-code'),
                    style: AppTypography.number(size: 18),
                  ),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Text(
                    s.backupRecoveryBody,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  CheckboxListTile(
                    key: const ValueKey('backup-recovery-saved'),
                    value: saved,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(s.backupRecoverySaved),
                    onChanged: (value) =>
                        setDialogState(() => saved = value ?? false),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(s.close),
              ),
              FilledButton(
                onPressed: ready
                    ? () {
                        Navigator.pop(context);
                        _runBackup(passphrase.text, code);
                      }
                    : null,
                child: Text(s.save),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Writes the backup the dialog asked for. Separate from the dialog so the
  /// dialog's only job is to collect the secret and show the code once.
  Future<void> _runBackup(String passphrase, String code) async {
    final service = _service;
    if (service == null) return;
    final s = AppLocalizations.of(context);
    setState(() => _busy = true);
    final status = await service.backupNow(
      passphrase: passphrase,
      recoveryCode: code,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = status;
    });
    _say(status.lastError == null ? s.backupDone : s.backupFailed);
  }

  Future<void> _restore() async {
    final service = _service;
    if (service == null) return;
    final s = AppLocalizations.of(context);
    final names = await service.listBackups();
    if (!mounted) return;
    if (names.isEmpty) {
      _say(s.backupNoBackups);
      return;
    }

    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(s.backupOpenBackup),
        children: [
          for (final name in names)
            SimpleDialogOption(
              key: ValueKey('backup-file-$name'),
              onPressed: () => Navigator.pop(context, name),
              child: Text(name),
            ),
        ],
      ),
    );
    if (chosen == null || !mounted) return;

    final secret = TextEditingController();
    final kind = await showDialog<BackupSecret>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.backupWhichSecret),
        content: QrshTextField(controller: secret, label: s.backupPassphrase),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, BackupSecret.recoveryCode),
            child: Text(s.backupRecoveryCode),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, BackupSecret.passphrase),
            child: Text(s.backupPassphrase),
          ),
        ],
      ),
    );
    if (kind == null || !mounted) return;

    setState(() => _busy = true);
    try {
      final file = await service.readBackup(chosen);
      if (file == null) throw const BackupUnreadable('missing file');
      final bytes = await service.openBackup(
        file: file,
        secret: secret.text,
        kind: kind,
      );
      await service.restore(databaseBytes: bytes);
      if (mounted) _say(s.backupRestored);
    } on BackupUnreadable {
      if (mounted) _say(s.backupFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status, required this.strings});

  final BackupStatus status;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = strings;
    final written = status.lastWrittenAt;

    if (written == null) {
      return QrshCard(
        key: const ValueKey('backup-never'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.backupNever, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              s.backupNeverBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final size = status.lastSizeBytes;
    final date = AppFinanceFormat.date(written, locale: s.locale);
    return QrshCard(
      key: const ValueKey('backup-status'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.backupLast,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            size == null ? date : s.backupLastLine(date, '$size B'),
            key: const ValueKey('backup-last-line'),
            style: theme.textTheme.titleSmall,
          ),
          if (!status.automaticPossible) ...[
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              s.backupAutomaticUnavailable,
              key: const ValueKey('backup-automatic-unavailable'),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FolderCard extends StatelessWidget {
  const _FolderCard({
    required this.status,
    required this.strings,
    required this.onChoose,
  });

  final BackupStatus status;
  final AppStrings strings;
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = strings;
    return QrshCard(
      key: const ValueKey('backup-folder'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.backupFolder,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            status.folderGranted ? s.backupFolderGranted : s.backupFolderNone,
            style: theme.textTheme.titleSmall,
          ),
          if (!status.folderGranted) ...[
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              s.backupStopped,
              key: const ValueKey('backup-stopped'),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: QrshSecondaryButton(
                key: const ValueKey('backup-choose-folder'),
                label: s.backupChooseFolder,
                onPressed: onChoose,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
