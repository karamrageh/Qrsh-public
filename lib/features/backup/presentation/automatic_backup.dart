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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final injected = widget.service;
    if (injected != null) {
      injected.backupIfDue();
      return;
    }
    // A backup is never a reason for the app to fail to open: whatever goes
    // wrong here is the backup screen's business, not the shell's.
    ref
        .read(backupServiceProvider.future)
        .then((service) async {
          await service?.backupIfDue();
        })
        .catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
