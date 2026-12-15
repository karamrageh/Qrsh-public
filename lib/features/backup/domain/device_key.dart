import 'dart:convert';

import 'package:flutter/services.dart';

/// The device key a backup's third wrap is written under.
///
/// On Android the key lives inside the keystore and never leaves it: this
/// interface can ask for 32 bytes to be wrapped and unwrapped, and nothing more.
/// A key that can be read out is not a keystore key, and a wrap under one would
/// be theatre.
abstract interface class DeviceKey {
  /// Whether a device key can be used at all. False means automatic backups
  /// cannot be written on this device, and the app must say so rather than fall
  /// back to something weaker.
  Future<bool> isAvailable();

  /// Wraps [key] and returns the wrapped bytes. [key] is the backup's data key,
  /// which exists only for the length of a backup.
  Future<Uint8List> wrap(List<int> key);

  /// Unwraps what [wrap] produced. Throws [DeviceKeyGone] when the key has been
  /// invalidated, which is a case to handle, not an exception to log.
  Future<Uint8List> unwrap(List<int> wrapped);

  /// Discards the current key so the next wrap generates a fresh one inside the
  /// keystore. Called when the key is invalidated.
  Future<void> reset();
}

/// The device key cannot be used: it was invalidated by a factory reset or a
/// changed lock screen, or the device does not have a keystore at all.
class DeviceKeyGone implements Exception {
  const DeviceKeyGone(this.reason);
  final String reason;

  @override
  String toString() => 'DeviceKeyGone($reason)';
}

/// The Android implementation, over a method channel to the keystore.
class PlatformDeviceKey implements DeviceKey {
  const PlatformDeviceKey({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.qrsh.qrsh/device_key');

  final MethodChannel _channel;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('available') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      // Not a platform with a keystore: no automatic backup here.
      return false;
    }
  }

  @override
  Future<Uint8List> wrap(List<int> key) async {
    final wrapped = await _call('wrap', {'plain': base64Encode(key)});
    return Uint8List.fromList(base64Decode(wrapped));
  }

  @override
  Future<Uint8List> unwrap(List<int> wrapped) async {
    final plain = await _call('unwrap', {'wrapped': base64Encode(wrapped)});
    return Uint8List.fromList(base64Decode(plain));
  }

  @override
  Future<void> reset() async {
    await _channel.invokeMethod<bool>('reset');
  }

  Future<String> _call(String method, Map<String, Object?> arguments) async {
    try {
      final value = await _channel.invokeMethod<String>(method, arguments);
      if (value == null) throw const DeviceKeyGone('empty result');
      return value;
    } on PlatformException catch (error) {
      if (error.code == 'KEY_INVALIDATED') {
        throw const DeviceKeyGone('invalidated');
      }
      throw DeviceKeyGone(error.code);
    } on MissingPluginException {
      throw const DeviceKeyGone('no keystore on this platform');
    }
  }
}
