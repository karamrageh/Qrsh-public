import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A screen that waits on something outside the app must be able to give up.
///
/// This is a source guard, not a behavioural proof: it says that a file which
/// shows a loading state and also reaches outside the app has a deadline in it.
/// The behaviour itself is proven where it matters, in the backup screen's own
/// tests, which hang the service and the provider and check that a card and a
/// retry are drawn instead of a spinner.
///
/// It exists because the same defect shipped twice: a spinner with no deadline
/// behind it, on a screen that looked like it was working.
void main() {
  test('no screen that calls out can show a spinner without a deadline', () {
    const outbound = [
      'GoogleIdentity',
      'DriveDestination',
      'backupServiceProvider',
      'http.Client',
      'getApplicationDocumentsDirectory',
    ];
    final offenders = <String>[];

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final source = entity.readAsStringSync();
      if (!source.contains('QrshLoadingState(')) continue;
      final callsOut = outbound.any(source.contains);
      if (!callsOut) continue;
      if (source.contains('.timeout(')) continue;
      offenders.add(entity.path);
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'these screens show a loading state and reach outside the app with no '
          'deadline in the file: ${offenders.join(', ')}',
    );
  });
}
