import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/config/app_build_info.dart';

void main() {
  test('build info exposes the hotfix version and build number', () {
    expect(AppBuildInfo.version, '1.1.4');
    expect(AppBuildInfo.buildNumber, 8);
    expect(AppBuildInfo.versionLabel, '1.1.4+8');
    expect(AppBuildInfo.commitLabel, isNotEmpty);
  });

  // The version shown in Settings is what tells a person which binary they
  // installed. If it drifts from pubspec, a build is installed over an old one
  // and the app still claims to be the old one, which is a diagnosis nobody
  // should have to make twice.
  test('the visible version is the one pubspec declares', () {
    final pubspec = File('pubspec.yaml').readAsLinesSync();
    final line = pubspec.firstWhere((l) => l.startsWith('version:'));
    final declared = line.split(':').last.trim();
    expect(
      AppBuildInfo.versionLabel,
      declared,
      reason: 'AppBuildInfo and pubspec.yaml disagree',
    );
  });
}
