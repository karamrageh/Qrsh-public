import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The configuration a build carries: the two OAuth clients this app signs in
/// with.
///
/// It is a bundled asset, not a compiler define and not a generated constant.
/// Both of those were tried and both were folded to an empty string in the
/// release snapshot while working in debug, which left a build that refused at
/// sign-in with nothing on screen to explain why. An asset is packaged as it
/// is written, so what the build was told to carry is what the APK contains,
/// and that is checkable by opening the APK.
///
/// An OAuth client ID is public by design. A client *secret* is not, and must
/// never be written here: everything in this file ships inside the app and can
/// be read out of it.
@immutable
class BuildConfig {
  const BuildConfig({
    required this.googleClientId,
    required this.googleServerClientId,
  });

  /// A build that has not run the generator: every value empty, nothing
  /// pretending to be configured.
  static const BuildConfig empty = BuildConfig(
    googleClientId: '',
    googleServerClientId: '',
  );

  /// Where the asset lives, and the path the build writes to.
  static const String assetPath = 'assets/build_config.json';

  final String googleClientId;
  final String googleServerClientId;

  /// Both are needed: Android refuses to initialise google_sign_in without the
  /// server client, and the Android client names the app.
  bool get isConfigured =>
      googleClientId.isNotEmpty && googleServerClientId.isNotEmpty;

  /// Reads a configuration from the asset's text.
  ///
  /// Anything unreadable is an unconfigured build rather than a crash: the
  /// screen already knows how to say that the build is missing its sign-in
  /// configuration, and that is a better answer than a dead app.
  static BuildConfig fromJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return empty;
      final android = decoded['googleClientId'];
      final server = decoded['googleServerClientId'];
      if (android is! String || server is! String) return empty;
      return BuildConfig(
        googleClientId: android.trim(),
        googleServerClientId: server.trim(),
      );
    } on FormatException {
      return empty;
    }
  }

  /// Loads the configuration that this build was packaged with.
  static Future<BuildConfig> load({AssetBundle? bundle}) async {
    try {
      final raw = await (bundle ?? rootBundle).loadString(assetPath);
      return fromJson(raw);
    } on Object {
      // A missing asset is a build that was packaged without configuration.
      return empty;
    }
  }
}
