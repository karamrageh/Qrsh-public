# QRSH Sprint 0.1 — Android Build Verification

Date: 2026-11-26

## Toolchain compatibility

| Component | Version | Status |
| --- | --- | --- |
| Flutter | 3.50.1 stable | ✅ |
| Dart | 3.14.0 | ✅ |
| JDK | OpenJDK 21.0.13.1 | ✅ (Gradle 9.5 requires 17–25) |
| Gradle wrapper | 9.5.0 (`-bin` distribution) | ✅ |
| AGP | 9.3.1 (from `settings.gradle.kts`) | ✅ |
| Android SDK | 36.0.0, build-tools 36.0.0, platform 36 | ✅ |
| NDK | 28.2.13676358 (auto-installed by Flutter build) | ✅ |
| compileSdk / minSdk / targetSdk | 36 / 24 / 36 | ✅ Android 13 (API 33) is within range |
| ABIs requested | `android-arm64` | ✅ `lib/arm64-v8a` only |

`AndroidManifest.xml` contains no `package` attribute (namespace is declared in
Gradle as `com.qrsh.qrsh`); the launcher label is `QRSH`. No ABI filter was
manually added; the target-platform flag selected ARM64.

## Required commands — actual results

| Command | Result |
| --- | --- |
| `flutter doctor -v` | Flutter ✓, Android toolchain ✓, network ✓. doctor reports 2 unrelated issues: Chrome and Linux desktop toolchain missing. |
| `flutter pub get` | ✅ Dependencies resolved. |
| `flutter analyze --fatal-infos` | ✅ `No issues found!` |
| `flutter test` | ✅ `All tests passed!` (4/4). |
| `flutter build apk --debug` | Initially failed/blocked; see root cause. |
| `flutter build apk --debug --target-platform android-arm64` | ✅ `✓ Built build/app/outputs/flutter-apk/app-debug.apk` in 89.0s. |

Full command output is preserved in `artifacts/verification-logs.txt`.

## Root cause of the previous Gradle timeout

The sandbox has **1982 MiB total RAM**. The Flutter template's
`org.gradle.jvmargs=-Xmx8G` was far larger than physical memory. It was first
reduced to 2G; the Kotlin compile daemon inherited the same heap, and the
kernel OOM killer killed the Gradle daemon.

Kernel evidence from `dmesg`:

```text
Out of memory: Killed process 3284 (java) total-vm:2820440kB,
anon-rss:730592kB ... oom_score_adj:100
```

Grad daemon log ended with `Starting build in new daemon [memory: 768 MiB]`
followed by `Gradle build daemon disappeared unexpectedly`. This was an
environment memory limit, not a source-code or dependency fault.

### Stabilization applied

- `org.gradle.jvmargs=-Xmx512m -XX:MaxMetaspaceSize=384m
  -XX:ReservedCodeCacheSize=96m -XX:+HeapDumpOnOutOfMemoryError`
- `kotlin.compiler.execution.strategy=in-process`
- `org.gradle.daemon=false`
- `org.gradle.workers.max=1`
- Gradle wrapper changed from `gradle-9.5.0-all.zip` to
  `gradle-9.5.0-bin.zip` in the previous sprint (smaller download).

No dependency upgrades and no `flutter clean` were performed. Only the stale
Kotlin/Gradle Java processes from failed builds were terminated.

## APK verification

Artifact: `artifacts/QRSH-Sprint-0.1-arm64-debug.apk`

| Check | Result |
| --- | --- |
| `apksigner verify --verbose --print-certs` | ✅ `Verifies`; v2 scheme true; 1 signer |
| Signer | `C=US, O=Android, CN=Android Debug` (debug key, RSA 2048) |
| Signer SHA-256 digest | `dba56779b86ec6e64cb164fd324057d72ed97566ce3f5dd510ed20e8781d2f76` |
| Package name | `com.qrsh.qrsh` |
| Version | `1.0.0` (versionCode 1) |
| minSdk / targetSdk | 24 / 36 (Android 13 / API 33 supported) |
| compileSdk | 36 |
| ABI | `lib/arm64-v8a` only |
| Manifest | `aapt2 dump xmltree --file AndroidManifest.xml` succeeded; label `QRSH`; `android:debuggable=true` |
| SHA-256 (APK) | `b7529803d46d7d29bb7b7232dbdc1ee15c9a607e8fb0e9f08b509e9ea4524c4b` |
| File size | 86,242,053 bytes (~83 MiB) |
| Integrity | `apksigner` and `aapt2` parsed the APK successfully; `sha256sum` recorded |

The APK is a **debug-signed** build using the standard Android debug keystore.
It is not a release-signed artifact.

## Not tested

- No physical device or emulator installation was performed.
- No runtime launch test on Android hardware was performed.
- No Web rebuild was attempted after the APK was preserved.

## Source control note

The `.git` directory was not present in the restored workspace, and the
instruction was not to reinitialize it. Therefore local Git history could not
be updated in this sprint. No repository was reinitialized or overwritten.
