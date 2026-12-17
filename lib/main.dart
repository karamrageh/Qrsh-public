import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/qrsh_app.dart';
import 'features/backup/data/google_configuration.dart';
import 'features/backup/data/google_oauth.dart';

void main() {
  // A debug build says immediately if the configuration it needs is missing,
  // instead of failing after someone taps sign in. A release build carries the
  // values and says what is missing in words on the screen.
  if (kDebugMode) {
    assertGoogleConfiguration(
      androidClientId: googleOAuthClientId,
      serverClientId: googleOAuthServerClientId,
    );
  }
  runApp(const ProviderScope(child: QrshApp()));
}
