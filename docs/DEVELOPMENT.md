# Development environment

This document holds the workstation setup that used to sit in the README. It is
specific to one machine and is kept here so the README can stay readable.

## Toolchain

Flutter 3.50.1 stable, Dart 3.14.0, pinned in `pubspec.yaml` and in
`.github/workflows/ci.yml`.

On the original workstation the project SDK is installed separately from the
global one:

- Project SDK: `flutter-3.50.1`
- Global `PATH` / `FLUTTER_ROOT` point at an older Flutter (3.35.5), which is why
  every command below uses the project executable explicitly.

Always invoke the project-specific executable from the repository root.

## Commands

```
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test --reporter expanded
flutter build apk --debug --target-platform android-arm64
flutter build web --release --no-wasm-dry-run
```

## Compile-time environment

Copy `.env.example` to `.env.local` for local reference only. The app does not
parse `.env` files at runtime; it reads `String.fromEnvironment` values passed
through `--dart-define`, such as `QRSH_ENV`, `QRSH_API_BASE_URL` or
`QRSH_DEMO_DATA`. `.env.local`, every other `.env.*` file and
`lib/secrets.dart` are git-ignored. Never commit real values.

## Android

- JDK 17 (Eclipse Temurin 17.0.21.1). Gradle 9.5.0 supports JVM 17 to 26.
  `android/app/build.gradle.kts` targets `JavaVersion.VERSION_17`.
- Android SDK: `platforms;android-36`, `build-tools;36.0.0`,
  `ndk;28.2.13676358`, `platform-tools`, `cmdline-tools;latest`.
- `android/gradle.properties` sets `-Xmx768m` for Gradle and `-Xmx256m` for
  Kotlin, with `org.gradle.daemon=false` and `org.gradle.workers.max=1`.
- Release builds currently sign with the debug signing config. That is fine for
  internal development and must not be used for a store build.

## Platforms

Android (`com.qrsh.qrsh`, minSdk 24, compileSdk and targetSdk 36) and Web. There
is no `ios/` directory.
