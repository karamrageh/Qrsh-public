import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/qrsh_app.dart';
import 'features/backup/data/build_config.dart';
import 'features/backup/data/google_configuration.dart';

Future<void> main() async {
  // The configuration is a bundled asset, so it is read once here rather than
  // carried by a compiler define. A debug build says immediately if what it
  // needs is missing, instead of failing after someone taps sign in; a release
  // build says it in words on the screen.
  if (kDebugMode) {
    WidgetsFlutterBinding.ensureInitialized();
    final config = await BuildConfig.load();
    assertGoogleConfiguration(
      androidClientId: config.googleClientId,
      serverClientId: config.googleServerClientId,
    );
  }
  runApp(const ProviderScope(child: QrshApp()));
}
