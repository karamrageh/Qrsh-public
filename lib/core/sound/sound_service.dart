import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../settings/app_settings_controller.dart';
import 'app_sound.dart';

/// Decides whether a sound is allowed, and plays it if it is.
///
/// The one place that answers "should this make a noise": the settings own the
/// switch, the player owns the audio, and every screen asks this. A sound is
/// never the only signal that something happened - the screen shows it too -
/// so a silent phone loses nothing.
// Private fields with named parameters: Dart does not allow an initializing
// formal to start with an underscore.
// ignore_for_file: prefer_initializing_formals
class SoundService {
  SoundService({
    required AppSettingsController settings,
    required AppSoundPlayer player,
  }) : _settings = settings,
       _player = player;

  final AppSettingsController _settings;
  final AppSoundPlayer _player;

  /// Plays [sound] when sounds are on. Never throws: a sound is the least
  /// important thing happening at that moment.
  Future<void> play(AppSound sound) async {
    if (!_settings.soundEnabled) return;
    try {
      // A sound gets two seconds and no more: it must never hold up the screen
      // that triggered it, and a player that does not answer is not worth
      // waiting for.
      await _player.play(sound).timeout(const Duration(seconds: 2));
    } on Object {
      // Silence is the correct failure for a sound.
    }
  }

  Future<void> dispose() => _player.dispose();
}

/// The sound service, provided once by the root widget like the other services.
final soundServiceProvider = Provider<SoundService>((ref) {
  final settings = ref.watch(settingsProvider);
  final service = SoundService(settings: settings, player: AssetSoundPlayer());
  ref.onDispose(service.dispose);
  return service;
});
