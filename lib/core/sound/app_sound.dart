import 'package:audioplayers/audioplayers.dart';

/// The sounds this app can make.
///
/// Four, one family, and only for things that happened: a transaction was
/// recorded, a transfer completed, a goal was reached, a stage was completed.
/// There is no sound for opening a sheet, pressing a button, scrolling or an
/// error, because a sound that fires on everything stops meaning anything.
enum AppSound {
  recorded('recorded.wav'),
  transfer('transfer.wav'),
  goal('goal.wav'),
  stage('stage.wav');

  const AppSound(this.asset);

  /// The file, in the one folder sounds live in.
  final String asset;

  String get path => 'sounds/$asset';
}

/// Plays a sound, or does not.
///
/// Behind an interface so the app can be built and tested without audio, and so
/// a platform that needs a different player gets an implementation rather than
/// a rewrite. Nothing above this decides whether a sound is allowed: the
/// settings and the device's own silent mode do.
abstract interface class AppSoundPlayer {
  Future<void> play(AppSound sound);
  Future<void> dispose();
}

/// The real one.
///
/// It respects the device's silent mode on purpose: a sound that ignores silent
/// mode is a sound that interrupts a meeting. It never takes audio focus, so it
/// cannot stop music that is already playing.
class AssetSoundPlayer implements AppSoundPlayer {
  AssetSoundPlayer({AudioPlayer? player})
    : _player = player ?? AudioPlayer(playerId: 'qrsh-sounds');

  final AudioPlayer _player;

  @override
  Future<void> play(AppSound sound) async {
    try {
      await _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.assistanceSonification,
            // Sonification goes through the notification stream, which the
            // phone silences in silent mode, and taking no focus means it can
            // never stop music that is already playing.
            audioFocus: AndroidAudioFocus.none,
            stayAwake: false,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
        ),
      );
      await _player.setVolume(0.55);
      await _player.play(AssetSource(sound.path));
    } on Object {
      // A sound that fails is not worth a message, a retry or a crash: the
      // screen already shows what happened.
    }
  }

  @override
  Future<void> dispose() => _player.dispose();
}

/// For tests and for a platform with no audio: every call is a no-op.
class SilentSoundPlayer implements AppSoundPlayer {
  const SilentSoundPlayer();

  @override
  Future<void> play(AppSound sound) async {}

  @override
  Future<void> dispose() async {}
}
