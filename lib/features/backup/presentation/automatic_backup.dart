import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/account_backup_service.dart';

/// Writes the copy that nobody asked for.
///
/// It has no pixels on purpose: a backup that only runs when someone opens the
/// backup screen is not a backup, and a banner that announces every write would
/// be noise. It runs once when the app opens, and [AccountBackupService]
/// decides whether a copy is due.
class AutomaticBackup extends ConsumerStatefulWidget {
  const AutomaticBackup({super.key, this.service});

  /// Injected by tests. In the app the service comes from the provider graph.
  final AccountBackupService? service;

  @override
  ConsumerState<AutomaticBackup> createState() => _AutomaticBackupState();
}

class _AutomaticBackupState extends ConsumerState<AutomaticBackup> {
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      _started = true;
      // After the frame, never during mount: a backup is the least important
      // thing happening while the app opens, and reading a provider mid-mount
      // is how this widget once crashed the app on its first screen.
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    }
    return const SizedBox.shrink();
  }

  Future<void> _run() async {
    try {
      final injected = widget.service;
      if (injected != null) {
        await injected.backupIfDue();
        return;
      }
      if (!mounted) return;
      final service = await ref.read(backupServiceProvider.future);
      await service?.backupIfDue();
    } on Object {
      // Whatever goes wrong here is the backup screen's business, never the
      // shell's: a failed automatic copy must not take the app down with it.
    }
  }
}
