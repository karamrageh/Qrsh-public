# QRSH Sprint 1 Verification Report

Date: 2026-11-26 · Scope: QRSH-001 Sprint 1 + Hotfix 01/02 — Design System & Application Shell

This report records **actual command results** in this workspace. It does not
claim physical-device installation, deployment, or remote publication.

## 1. Baseline and authorization

- Task brief `QRSH-001` explicitly authorized Sprint 1 after the Sprint 0.1
  verification report.
- Local Git baseline checkpoint: `d8701c8 Sprint 0 baseline checkpoint before
  Sprint 1`.
- GitHub source `https://github.com/karamrageh/Qrsh` and its API endpoint
  remained HTTP 404; the connector is unsupported and `gh` is absent. No push
  was attempted.
- Pinned toolchain used: Flutter 3.50.1 / Dart 3.14.0, OpenJDK 21, Android SDK
  36, Gradle wrapper 9.5.0.
- Baseline Phase A commands logged in `artifacts/sprint1-phase-a-logs.txt`:
  `flutter pub get` ✓, `flutter analyze --fatal-infos` ✓ (`No issues found!`),
  `flutter test --reporter expanded` ✓ (4/4).

## 2. Commands executed and results

| Command | Result | Log |
| --- | --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | ✅ 31 files, 0 changed | `artifacts/sprint1-format.log` |
| `flutter analyze --fatal-infos` | ✅ `No issues found!` | `artifacts/sprint1-final-analyze.log` |
| `flutter test --reporter expanded` | ✅ `+9: All tests passed!` | `artifacts/sprint1-final-test.log` |
| `flutter build web --release --no-wasm-dry-run` | ✅ `✓ Built build/web` | Final rebuild before screenshots |
| `flutter build bundle --debug --target-platform android-arm64` with `DART_VM_OPTIONS=--old_gen_heap_size=384` | ✅ kernel snapshot built | `artifacts/sprint1-bundle-capped.log` |
| `flutter build apk --debug --target-platform android-arm64` with capped Dart heap and Gradle heap 384m | ✅ `✓ Built build/app/outputs/flutter-apk/app-debug.apk` in 55.6s | `artifacts/sprint1-apk-build-final3.log` |
| Secret scan of tracked/untracked text files | ✅ no matches; only `.env.example` exists | Section 5 below |

### APK verification

- Copied artifact: `artifacts/QRSH-Sprint-1-arm64-debug.apk`
- Package: `com.qrsh.qrsh` (unchanged)
- Version: `1.0.0` (code 1)
- minSdk 24 / targetSdk 36 / compileSdk 36
- ABI: `arm64-v8a`
- Signature: `apksigner verify --verbose` → verified with **v2 scheme**; 1 signer
- Size: 92,013,172 bytes
- SHA-256: `c7a58b3944d9b5767b30120f590693480092d3dd887d75335532b122e42b5642`
- APK `FontManifest.json` includes IBM Plex Sans Arabic and Space Grotesk;
  `kernel_blob.bin` grew from 73,910,144 bytes (Sprint 0.1) to 83,126,824
  bytes, confirming the Sprint 1 code is bundled.
- Build configuration preserved: application ID and signing config unchanged;
  Gradle heap reduced to 384m, Kotlin compiler in-process, daemon off, one
  worker, Kotlin daemon disabled, to fit the 1982 MiB sandbox.

Earlier APK attempts OOM-killed either the Dart frontend compiler or the Gradle
Java process. The successful sequence pre-built the kernel snapshot with a
capped Dart heap, then ran Gradle with a 384m Java heap.

## 3. Screenshots

20 PNGs were captured from the release web preview in headless Chromium at
900×700 using `?theme=light|dark&lang=en|ar&screen=...` query parameters:

- EN light/dark: onboarding, home, money, wealth, journey, quick-add, profile,
  settings (16 images).
- AR light/dark: onboarding and home (4 images).

Location: `artifacts/screenshots/`. These are browser renders of the real app,
not mockups. Flutter golden capture was attempted and abandoned because the
headless test runner hung during image conversion; it is not part of the test
suite.

## 4. Acceptance mapping

| Acceptance criterion | Status / evidence |
| --- | --- |
| Five nav destinations work | `AppShell` uses `IndexedStack`; smoke test verifies shell; screenshots for home, money, wealth, journey. |
| Quick Add opens/closes | Smoke test `Quick Add opens and closes a modal sheet`; screenshots `qrsh-quick-add-{light,dark}.png`. |
| Arabic RTL + English LTR, no overflow | Localization delegate + directional layout; EN and AR web screenshots inspected. Some demo detail labels remain English (limitation). |
| Light/dark/system themes | `AppTheme` light/dark, `ThemeMode.system` supported; both screenshot sets inspected. |
| Theme/language preferences persist | `SharedPreferences` controller test `settings persist theme, locale, demo data and onboarding`. |
| Flutter analysis | Passed, see Section 2. |
| Unit/widget tests | 9 passed, see Section 2. |
| No secrets | See Section 5. |
| Docs updated | This report, `PROJECT_STATE.md`, `CHANGELOG.md`, `DESIGN_SYSTEM.md`, `ROADMAP.md`, `BACKLOG.md`, `README.md`, `AGENTS.md`. |
| One installable APK | Built and signature-verified; no physical-device install performed. |
| Screenshots all primary screens, both themes | 20 PNGs in `artifacts/screenshots/`. |
| Stop after Sprint 1 | Sprint 2 not started; awaiting Product Owner approval. |

## 5. Secret scan

125 tracked/untracked text files were scanned for common API-key patterns,
encoded token patterns, credential-bearing database URLs, service-role
credentials, and inline secret assignments. No matches were found outside `.env.example`, which
contains placeholders only. No `.env` file with real values exists in the
workspace.

## 6. Known limitations

- No physical Android device installation was performed; "installable" is
  based on successful build plus `apksigner`/`aapt2` verification.
- The APK is debug-signed and ARM64 only.
- Web query parameters (`theme`, `lang`, `demo`, `screen`) exist only to
  capture screenshots; they are not a production navigation or security layer.
- Demo data is static and clearly labelled; no authoritative balance,
  transaction, score, or progression calculation is implemented.
- Some demo detail labels (e.g. Cash, Rent) remain English in Arabic views.
- Quick Add opens a visual modal only; it does not create transactions.
- GitHub remote is unavailable, so no remote commit/push was possible.
- Chrome/Chromium was installed for screenshots but `flutter doctor` still
  reports no `google-chrome` binary and missing Linux desktop dependencies;
  neither affects Android or web builds.

---

## 7. Sprint 1 Hotfix 01 — Android acceptance fix

The original Sprint 1 APK failed physical-device acceptance: the device showed
the Sprint 0 `Foundation ready · dev` screen. See
`docs/ANDROID_ACCEPTANCE_FIX.md` for the full root-cause evidence.

### 7.1 Root cause summary

- The legacy string exists only in `d8701c8` and in the Sprint 0.1 APK.
- The original Sprint 1 APK contained no legacy string and did contain the
  Sprint 1 kernel and fonts, so it was not a stale-kernel build.
- Both Sprint 0.1 and the original Sprint 1 APK used package `com.qrsh.qrsh`,
  versionCode `1`, and the same debug certificate
  (`dba56779b86ec6e64cb164fd324057d72ed97566ce3f5dd510ed20e8781d2f76`).
  A non-replacing install leaves the old app on the device, which explains the
  reported screen.
- Android entry point is unchanged and shared with Web: `lib/main.dart` calls
  `runApp(const QrshApp())`; there are no flavors or alternate `main()` files.

### 7.2 Fix

- Version raised to `1.0.1+2` (Android versionCode **2**, versionName `1.0.1`).
- Settings → About now shows `Version 1.0.1+2` and
  `Build commit 542c15f` (short Git commit injected with
  `--dart-define=QRSH_GIT_COMMIT=542c15f`).
- Added `test/core/app_build_info_test.dart`; total tests now **10**.
- Ran `flutter clean` and `flutter pub get` before the fresh build.
- Prebuilt and **verified** a fresh kernel, then used that verified kernel for
  the final APK. No unverified compiled kernel was reused.

### 7.3 Fresh build evidence

| Check | Result |
| --- | --- |
| `flutter clean` | ✅ Deleted `build`, `.dart_tool`, plugin deps |
| `flutter pub get` | ✅ Resolved |
| `dart format --output=none --set-exit-if-changed lib test` | ✅ Clean |
| `flutter analyze --fatal-infos` | ✅ `No issues found!` |
| `flutter test --reporter expanded` | ✅ **`+10: All tests passed!`** |
| `flutter build bundle --debug --target-platform android-arm64 --dart-define=QRSH_GIT_COMMIT=542c15f` | ✅ Fresh kernel built |
| Fresh kernel `Foundation ready` marker | ✅ 0 occurrences |
| Fresh kernel `542c15f` marker | ✅ 1 occurrence |
| Fresh kernel SHA-256 | `ceca30f9af39ce7c36b69835840debb26655c599474ea9d78d9d26c43fb8df04` |
| `flutter build apk --debug --target-platform android-arm64 --dart-define=QRSH_GIT_COMMIT=542c15f` | ✅ Built in 76.0s |
| APK kernel SHA-256 | `ceca30f9af39ce7c36b69835840debb26655c599474ea9d78d9d26c43fb8df04` (matches verified fresh kernel) |
| APK `Foundation ready` marker | ✅ 0 occurrences |
| APK `542c15f` marker | ✅ 1 occurrence |
| APK `1.0.1+2` marker | ✅ 1 occurrence |

`flutter test` compilation initially OOM-killed the Dart frontend compiler in
this 1,982 MiB sandbox. A 1 GiB swapfile was enabled at the OS level for the
verification run, after which all 10 tests passed. Memory optimization for the
APK retained `DART_VM_OPTIONS=--old_gen_heap_size=384`, Gradle heap 384m,
in-process Kotlin compilation, no daemon, one worker, and Kotlin daemon off.

### 7.4 Hotfix APK

- Artifact: `artifacts/QRSH-Sprint1-Hotfix01-arm64-debug.apk`
- Package: `com.qrsh.qrsh`
- Version: `1.0.1` (versionCode **2**, above the previously installed 1)
- ABI: `arm64-v8a`
- Signature: v2 verified; certificate SHA-256
  `dba56779b86ec6e64cb164fd324057d72ed97566ce3f5dd510ed20e8781d2f76`
- Size: 92,014,360 bytes
- SHA-256: `26fafcb1113e5005cb925d67f31b36714b5a9186e300cbda331ae53efa87368e`
- Source commit embedded in the binary and shown in Settings: **`542c15f`**

The Git commit embedded in the APK is the source revision used to build it.
The documentation-only commit recording these verification results comes after
the build and does not change the bundled source.

### 7.5 Android runtime verification limitation

No Android emulator or connected Android device is available in this
environment:

```text
flutter devices       → Linux (desktop) only
adb devices -l        → no devices listed
emulator -list-avds   → no AVDs listed
```

Therefore the exact exported APK was **not** installed or screenshotted on an
Android runtime. Web screenshots are not being offered as Android evidence.
Physical-device acceptance must be repeated by the Product Owner using
`artifacts/QRSH-Sprint1-Hotfix01-arm64-debug.apk`.

Sprint 2 remains stopped.

---

## 8. Sprint 1 Hotfix 02 — Arabic localization

The physical-device build from Hotfix01 launched successfully, but switching to
Arabic threw `No MaterialLocalizations found` because `MaterialApp` registered
only the app-specific `AppLocalizations` delegate. See
`docs/ARABIC_LOCALIZATION_FIX.md` for full evidence and token comparison.

### 8.1 Fix and commit

- Added `flutter_localizations`, `cupertino_ui` and `intl` as explicit
  dependencies.
- Registered `GlobalMaterialLocalizations.delegate`,
  `GlobalWidgetsLocalizations.delegate`, `GlobalCupertinoLocalizations.delegate`
  and preserved `AppLocalizations()`.
- Localized all remaining hardcoded demo labels, language names and currency
  formatting; no approved design token or layout was redesigned.
- Version raised to `1.0.2+3` (Android versionCode **3**, versionName `1.0.2`).
- Source commit used for the binary: **`3a3a198`**.

### 8.2 Results

| Command | Result |
| --- | --- |
| Format check | ✅ clean, 35 files |
| `flutter analyze --fatal-infos` | ✅ `No issues found!` |
| `flutter test --reporter expanded` | ✅ **`+19: All tests passed!`** |
| `flutter build web --release --no-wasm-dry-run` | ✅ `✓ Built build/web` |
| Fresh Android kernel | ✅ SHA-256 `50722f2d5df8b0afbd6dcb6736634063695953ed6b99b57ed1c854ff256050bd` |
| APK kernel | ✅ identical to verified fresh kernel |
| `flutter build apk --debug --target-platform android-arm64` | ✅ built in 52.0s |

### 8.3 Hotfix02 APK

- Artifact: `artifacts/QRSH-Sprint1-Hotfix02-arm64-debug.apk`
- Package: `com.qrsh.qrsh`
- Version: `1.0.2` / versionCode `3`
- ABI: `arm64-v8a`
- v2 signature verified; certificate SHA-256
  `dba56779b86ec6e64cb164fd324057d72ed97566ce3f5dd510ed20e8781d2f76`
- Size: 92,020,076 bytes
- SHA-256: `8ae2627272213e40187021c55eee2b7c0ec8699bdd1d63f87bac89c3fb72f20e`

No emulator/device is available (`flutter devices` → Linux desktop only, no
ADB devices, no AVDs), so physical-device acceptance of Arabic switching is
still pending. Sprint 2 remains stopped.
