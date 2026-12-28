import 'dart:io';

/// The source of the build configuration, from the two client IDs.
///
/// Kept as a pure function so the shape of the generated file is tested rather
/// than trusted: the checked-in copy has to match this exactly, or a build that
/// forgot to run the generator looks the same as one that ran it.
String buildConfigSource({
  required String androidClientId,
  required String serverClientId,
}) {
  final android = _literal(androidClientId);
  final server = _literal(serverClientId);
  return '''
// GENERATED FILE - do not edit by hand.
//
// Written by tool/generate_build_config.dart before a build, from the
// environment, and overwritten in CI before the APK is compiled. The
// checked-in copy is empty on purpose: a build that has not run the generator
// says so on the screen instead of refusing after a tap.
//
// An OAuth client ID is public by design. A client *secret* is not, and must
// never be written here: everything in this file is compiled into the app and
// can be read out of it.
abstract final class BuildConfig {
  static const String googleClientId = '$android';

  static const String googleServerClientId = '$server';
}
''';
}

/// A Dart string literal for [value], with the characters that would end it
/// escaped. A client ID never contains them; a malformed one must not be able to
/// write code into the build.
String _literal(String value) {
  return value
      .replaceAll(r'\', r'\\')
      .replaceAll(r'$', r'\$')
      .replaceAll("'", r"\'");
}

void main(List<String> args) {
  final allowEmpty = args.contains('--allow-empty');
  final positional = args.where((a) => !a.startsWith('--')).toList();
  final output = positional.isEmpty
      ? 'lib/generated/build_config.dart'
      : positional.first;

  final android = Platform.environment['QRSH_GOOGLE_CLIENT_ID'] ?? '';
  final server = Platform.environment['QRSH_GOOGLE_SERVER_CLIENT_ID'] ?? '';

  if (!allowEmpty && (android.isEmpty || server.isEmpty)) {
    stderr.writeln(
      'A client ID is empty. Refusing to write a build configuration that '
      'cannot sign in. Set QRSH_GOOGLE_CLIENT_ID and '
      'QRSH_GOOGLE_SERVER_CLIENT_ID, or pass --allow-empty for a local build.',
    );
    exit(1);
  }

  final file = File(output)..parent.createSync(recursive: true);
  file.writeAsStringSync(
    buildConfigSource(androidClientId: android, serverClientId: server),
  );
  stdout.writeln('Wrote $output for both clients.');
}
