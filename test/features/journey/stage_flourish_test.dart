import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/app/providers.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/core/sound/app_sound.dart';
import 'package:qrsh/core/sound/sound_service.dart';
import 'package:qrsh/features/journey/presentation/stage_flourish.dart';

class _Recorder implements AppSoundPlayer {
  final List<AppSound> played = [];

  @override
  Future<void> play(AppSound sound) async => played.add(sound);

  @override
  Future<void> dispose() async {}
}

void main() {
  late _Recorder player;
  late AppSettingsController settings;

  setUp(() async {
    player = _Recorder();
    settings = AppSettingsController(storage: InMemorySettingsStorage());
    await settings.load();
  });

  Future<void> pump(
    WidgetTester tester, {
    required bool completed,
    bool reduced = false,
  }) {
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            (ref) => settings,
            disposeNotifier: false,
          ),
          soundServiceProvider.overrideWith(
            (ref) => SoundService(settings: settings, player: player),
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: Scaffold(
              body: StageFlourish(
                completed: completed,
                child: const SizedBox(height: 100, width: 100),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a stage that completes while he watches gets its tone', (
    tester,
  ) async {
    await pump(tester, completed: false);
    expect(player.played, isEmpty);

    await pump(tester, completed: true);
    await tester.pumpAndSettle();

    expect(player.played, [AppSound.stage]);
  });

  testWidgets('opening a stage that was already complete celebrates nothing', (
    tester,
  ) async {
    await pump(tester, completed: true);
    await tester.pumpAndSettle();

    expect(player.played, isEmpty);
  });

  testWidgets('with motion reduced the tone still marks it, with no lift', (
    tester,
  ) async {
    await pump(tester, completed: false, reduced: true);
    await pump(tester, completed: true, reduced: true);

    expect(player.played, [AppSound.stage]);
    expect(find.byKey(const ValueKey('stage-flourish')), findsNothing);
  });

  testWidgets('with sounds off the flourish is silent', (tester) async {
    await settings.setSoundEnabled(false);
    await pump(tester, completed: false);
    await pump(tester, completed: true);
    await tester.pumpAndSettle();

    expect(player.played, isEmpty);
  });
}
