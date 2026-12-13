# Android Acceptance Failure — Root Cause and Hotfix

Date: 2026-11-26 · Scope: QRSH-001 Sprint 1 Hotfix 01 · Status: fix built and statically verified; physical-device acceptance pending

## 1. Reported failure

The Product Owner installed the delivered Android APK and saw the Sprint 0
foundation screen:

- Blue AppBar with `QRSH`
- QR-style icon
- `Foundation ready · dev`

This does not match the 20 Sprint 1 web screenshots. Sprint 1 physical-device
acceptance is recorded as **FAILED** for the original APK.

Sprint 2 remains stopped. No Sprint 2 work was started.

## 2. Exact-string search

A repository-wide search for the exact string `Foundation ready` in the
current source (`59c001d`) returned **no matches**.

The same search in the Git baseline returned:

```text
d8701c8:lib/app/qrsh_app.dart:47:
  'Foundation ready · ${AppConfig.environment.value}',
d8701c8:test/app_smoke_test.dart:16:
  expect(find.text('Foundation ready · dev'), findsOneWidget);
```

`git log -S'Foundation ready'` shows the string was introduced in `d8701c8`
and removed in `59c001d`.

## 3. Widget and entry point that render the legacy screen

At `d8701c8`, `lib/main.dart` called `runApp(const QrshApp())`. The baseline
`QrshApp` in `lib/app/qrsh_app.dart` was a `StatelessWidget` whose `home` was
`const QrshStartupView()`. `QrshStartupView` rendered:

- `AppBar(title: const Text('QRSH'))`
- `Icon(Icons.qr_code_rounded, size: 64)`
- `Text('QRSH', style: theme.textTheme.displayMedium)`
- `Text('Foundation ready · ${AppConfig.environment.value}')`

This is exactly the screen reported by the Product Owner.

At `59c001d`, `lib/main.dart` is unchanged in shape (`runApp(const QrshApp())`),
but `QrshApp` is now a `StatefulWidget` that loads persisted settings and sets
`home` to either `OnboardingPage` or `AppShell`. The retained
`QrshStartupView` class no longer renders that copy and is not referenced by
the live app.

## 4. Web vs Android entry points

There is a single Dart entry point, `lib/main.dart`, for both web and Android.
There are no product flavors, no alternate `main()` files, no conditional
imports, and no platform-specific routing. The only platform branch is
`bool.fromEnvironment('dart.library.js_interop')` in `QrshApp`, which enables
screenshot query parameters **only** on web. It cannot select the legacy
screen on Android.

Android uses `com.qrsh.qrsh.MainActivity`, a plain `FlutterActivity`, and the
unchanged `applicationId = "com.qrsh.qrsh"`.

## 5. Did the exported APK contain Sprint 0 code?

No. Static inspection of the two APKs gives the following:

| Evidence | Sprint 0.1 APK | Original Sprint 1 APK |
| --- | --- | --- |
| `kernel_blob.bin` contains `Foundation ready` | **Yes** | **No** |
| `kernel_blob.bin` contains `class QrshApp extends StatelessWidget` | Yes | No |
| `kernel_blob.bin` contains `class QrshApp extends StatefulWidget` | No | Yes |
| `FontManifest.json` includes IBM Plex Sans Arabic / Space Grotesk | No | Yes |
| package ID | `com.qrsh.qrsh` | `com.qrsh.qrsh` |
| versionCode / versionName | `1` / `1.0.0` | `1` / `1.0.0` |
| signing certificate SHA-256 | `dba56779b86ec6e64cb164fd324057d72ed97566ce3f5dd510ed20e8781d2f76` | `dba56779b86ec6e64cb164fd324057d72ed97566ce3f5dd510ed20e8781d2f76` |

A scan of all `assets/*` inside the original Sprint 1 APK found no
`Foundation ready` marker. The kernel SHA-256 inside the exported APK matched
the freshly built `build/flutter_assets/kernel_blob.bin`
(`48bcf102acb1570f00b0b0af3660d9b219125b8db86b5399155c279524b2e06f`).

Cached `app.dill` files were also checked. The legacy marker exists only in
the old cache directory `d8af7c20…`, timestamped 16:16. The kernel used by the
exported Sprint 1 APK came from cache directory `ea700de…`, timestamped 18:24,
after the Sprint 1 source was in place. Therefore the precompiled kernel did
**not** reuse Sprint 0 code.

## 6. Exact root cause supported by evidence

The physical device was running Sprint 0.1 code, not the exported Sprint 1
APK. The only source of the reported text in any built artifact is the Sprint
0.1 APK / baseline `QrshApp`.

The enabling delivery defect is a **version collision**: both APKs used
package `com.qrsh.qrsh`, signing certificate `dba56779b86ec6e64cb164fd324057d72ed97566ce3f5dd510ed20e8781d2f76`, and versionCode
`1`. An install that does not explicitly replace the existing package (plain
`adb install`, or some file-manager installers) leaves the already-installed
Sprint 0.1 application in place. The user then launches the old app and sees
the old screen. The exact installer command used by the Product Owner was not
provided, so this is the supported technical explanation based on artifact
and device-observable evidence, not a claim about the specific installer UI.

This is a release-engineering acceptance defect, not a stale-kernel defect and
not a source/routing defect.

## 7. Hotfix changes

- `pubspec.yaml` version raised from `1.0.0+1` to `1.0.1+2`, so Android
  versionCode is **2**, above the previously installed versionCode **1**.
- Added `lib/core/config/app_build_info.dart` exposing version `1.0.1+2` and
  `QRSH_GIT_COMMIT` via `--dart-define`.
- Settings → About now shows the visible version and the Git commit that
  produced the binary.
- Added a widget test asserting that Settings shows the version and commit.
- No package ID, signing configuration, architecture, design, or Sprint 1
  feature was changed.

Final verification results and artifact hashes are recorded in
`docs/SPRINT1_VERIFICATION.md` after the fresh build.

## 8. Fresh build and verification results

- Source commit used for the binary: **`542c15f`**.
- The APK Settings screen displays `Version 1.0.1+2` and
  `Build commit 542c15f`.
- `flutter clean` and `flutter pub get` were executed before rebuilding.
- A fresh Android kernel was precompiled with a capped Dart heap, checked for
  the legacy string (0 occurrences), and its SHA-256 recorded:
  `ceca30f9af39ce7c36b69835840debb26655c599474ea9d78d9d26c43fb8df04`.
- The final APK contains a kernel with the identical SHA-256 and contains the
  `542c15f` and `1.0.1+2` markers; it contains no `Foundation ready` marker.
- All 10 tests pass, analysis is clean, and formatting is clean.
- Fresh APK: `artifacts/QRSH-Sprint1-Hotfix01-arm64-debug.apk`
  - package `com.qrsh.qrsh`
  - versionCode `2`, versionName `1.0.1`
  - v2 signature verified
  - SHA-256 `26fafcb1113e5005cb925d67f31b36714b5a9186e300cbda331ae53efa87368e`
  - size 92,014,360 bytes

No emulator or connected Android device exists in this environment, so the
APK could not be installed or screenshotted here. Physical-device acceptance
must be repeated by the Product Owner. Sprint 2 remains stopped.
