import 'dart:convert';
import 'dart:io';

/// The contents of the bundled build configuration, from the two client IDs.
///
/// A pure function so the shape of the file is tested rather than trusted: the
/// checked-in copy has to match this exactly, or a build that forgot to run the
/// generator looks the same as one that ran it.
String buildConfigJson({
  required String androidClientId,
  required String serverClientId,
}) {
  const encoder = JsonEncoder.withIndent('  ');
  return '${encoder.convert({'googleClientId': androidClientId, 'googleServerClientId': serverClientId})}\n';
}

void main(List<String> args) {
  final allowEmpty = args.contains('--allow-empty');
  final positional = args.where((a) => !a.startsWith('--')).toList();
  final output = positional.isEmpty
      ? 'assets/build_config.json'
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
    buildConfigJson(androidClientId: android, serverClientId: server),
  );
  stdout.writeln('Wrote $output for both clients.');
}
