import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/config/app_build_info.dart';

void main() {
  test('build info exposes the hotfix version and build number', () {
    expect(AppBuildInfo.version, '1.1.1');
    expect(AppBuildInfo.buildNumber, 5);
    expect(AppBuildInfo.versionLabel, '1.1.1+5');
    expect(AppBuildInfo.commitLabel, isNotEmpty);
  });
}
