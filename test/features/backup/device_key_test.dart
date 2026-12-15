import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/backup/domain/device_key.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.qrsh.qrsh/device_key');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('a wrapped key comes back as the same bytes', () async {
    final stored = Uint8List.fromList(List.generate(32, (i) => i));
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'available':
          return true;
        case 'wrap':
          // The platform wraps whatever it is given; the test only needs the
          // round trip through the channel to be intact.
          return base64Encode(stored);
        case 'unwrap':
          return base64Encode(stored);
        default:
          return null;
      }
    });

    const key = PlatformDeviceKey();
    expect(await key.isAvailable(), isTrue);
    expect(await key.wrap([1, 2, 3]), stored);
    expect(await key.unwrap([9, 9]), stored);
  });

  test('an invalidated key is a case, not an exception to log', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'available') return true;
      throw PlatformException(code: 'KEY_INVALIDATED');
    });

    const key = PlatformDeviceKey();
    expect(() => key.unwrap([1, 2, 3]), throwsA(isA<DeviceKeyGone>()));
  });

  test('no keystore on the platform means no automatic backup', () async {
    // No handler registered at all: the channel is missing.
    const key = PlatformDeviceKey();
    expect(await key.isAvailable(), isFalse);
    expect(() => key.wrap([1]), throwsA(isA<DeviceKeyGone>()));
  });
}
