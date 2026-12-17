import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/core/sound/app_sound.dart';
import 'package:qrsh/core/sound/sound_service.dart';

class _Recorder implements AppSoundPlayer {
  final List<AppSound> played = [];
  bool hang = false;
  int disposed = 0;

  @override
  Future<void> play(AppSound sound) async {
    if (hang) return Completer<void>().future;
    played.add(sound);
  }

  @override
  Future<void> dispose() async => disposed++;
}

void main() {
  late AppSettingsController settings;
  late _Recorder player;
  late SoundService service;

  setUp(() async {
    settings = AppSettingsController(storage: InMemorySettingsStorage());
    await settings.load();
    player = _Recorder();
    service = SoundService(settings: settings, player: player);
  });

  test('sounds are on by default and play what happened', () async {
    await service.play(AppSound.recorded);

    expect(player.played, [AppSound.recorded]);
  });

  test('turning sounds off silences every one of them', () async {
    await settings.setSoundEnabled(false);

    await service.play(AppSound.recorded);
    await service.play(AppSound.stage);

    expect(player.played, isEmpty);
  });

  test('a player that never answers cannot hold the screen', () async {
    player.hang = true;

    // The service gives up rather than waiting: a sound is never worth a stall.
    await expectLater(
      service.play(AppSound.goal).timeout(const Duration(seconds: 5)),
      completes,
    );
  });

  test('the setting survives a restart', () async {
    final storage = InMemorySettingsStorage();
    final first = AppSettingsController(storage: storage);
    await first.load();
    await first.setSoundEnabled(false);

    final second = AppSettingsController(storage: storage);
    await second.load();

    expect(second.soundEnabled, isFalse);
  });

  test('every sound has a file, and each one is a real wav', () {
    for (final sound in AppSound.values) {
      final file = File('assets/sounds/${sound.asset}');
      expect(file.existsSync(), isTrue, reason: '${sound.name} has no file');
      final header = file.readAsBytesSync().sublist(0, 12);
      // RIFF....WAVE
      expect(String.fromCharCodes(header.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(header.sublist(8, 12)), 'WAVE');
      expect(file.lengthSync(), greaterThan(10000));
    }
  });
}
