# Sign-in refused with "serverClientId must be provided"

Status: **fixed in 1.1.5+9.** The build now carries its client IDs as a bundled
asset and reads them at startup, and the release job proves it by reading the
file back out of the APK. What is still open is not this bug: see
"What is still open" at the end.

## The symptom

On the phone, tapping "تسجيل الدخول بحساب Google" fails with:

```
BackupAccountRefused(clientConfigurationError: serverClientId must be provided
on Android, refused)
```

That is google_sign_in_android refusing to initialise because
`_serverClientId` is null. It is null in our code only when the value we read
from the build is empty:

```dart
serverClientId: (serverClientId == null || serverClientId.isEmpty) ? null : serverClientId,
```

So the value is not reaching Dart. Everything up to the binary looks right.

## What has been ruled out

Everything in this section describes the pipeline as it was in December 2026,
before the fix. The `.env` step and the `--dart-define` flags are gone from the
workflow now, and `google_oauth.dart` no longer exists: it was replaced by
`build_config.dart` reading the bundled asset.

- **The value is in the workflow.** `.github/workflows/ci.yml` has both client
  IDs at the top under `env:`, as plain public identifiers.
- **CI writes `.env` before the build.** The step "Write .env from the
  repository configuration" runs first in both APK jobs and prints
  "Configuration written for both clients." only after both values are
  non-empty; it fails the job otherwise.
- **The build command carries the flag.** The release job log shows:
  `flutter build apk --release --target-platform android-arm64 --dart-define-from-file=.env`
  (run 50126237897, job "Build release APK (arm64)", line 387).
- **The read is a const expression.** `lib/features/backup/data/google_oauth.dart`
  declares both as `const String x = String.fromEnvironment('...')`, which is
  the form the compiler folds.

## Which candidate it was, settled on 28 December

**Candidate 1: the define never reaches the Dart compiler in this repository's
`flutter build apk`.** The other three are ruled out by evidence, not by
argument:

- Candidate 2, a stale kernel snapshot: the workflow caches the Flutter SDK and
  the debug keystore and nothing else, so every build starts with no `build/`
  and no `.dart_tool/`. There is no snapshot to reuse.
- Candidate 3, the `.env` the build reads: the release job passes the two values
  as explicit `--dart-define` flags and does not use the file at all. The value
  still did not arrive, so the file was never the variable.
- Candidate 4, an older installed APK: the check was run against the newest
  artifact (1.1.4+8, run 51837103057), extracted by hand. Both client IDs are
  absent from `libapp.so` in that binary, while the control string
  `qrsh-copy.qrshbackup` is present twice. The method finds strings; the value
  is genuinely not there.

What that leaves is the define itself: `String.fromEnvironment` is folded by the
frontend from `-D` flags, and on this build path the flags do not reach it. The
mechanism is fine - `flutter test --dart-define-from-file` prints the value back
- which is why the same declaration worked in tests and produced `''` in the
APK.

## The fix that shipped, and why this shape

The configuration is a Flutter asset. `tool/generate_build_config.dart` writes
`assets/build_config.json` from the environment before the build,
`lib/features/backup/data/build_config.dart` reads it with `rootBundle` when the
backup service is built, and nothing asks the compiler to carry the value.

Why an asset and not the two things tried before it: both of those were folded
to an empty string in the release build while working in debug (a compiler
define, then a generated Dart constant - see the two findings below). An asset
is packaged as it is written, so what the build was told to carry is what the
APK contains, and that is checkable by opening the APK instead of searching a
compiled snapshot.

- The checked-in `assets/build_config.json` holds empty strings, so local builds
  and every test run need no configuration. `build_config_test.dart` fails if it
  drifts from what the generator writes.
- The generator refuses to write an empty configuration unless `--allow-empty`
  is passed, so CI cannot silently build an app that cannot sign in.
- Anything unreadable - a missing asset, malformed JSON, a half-filled file - is
  an unconfigured build, which the screen already knows how to say, rather than
  a crash.
- CI runs the generator in both APK jobs, and the step "Check the client IDs
  reached the binary" unzips the release APK, prints the packaged JSON, and
  **fails the build** if either client ID is missing from it. That step is the
  proof: it was read out of the 1.1.5+9 artifact by hand before the version was
  bumped, and both IDs were there.

What a bundled client ID does and does not protect: it identifies the app to
Google by package name and signing certificate. It is public - anyone can read
it out of the APK - and it is not a credential. What protects the user is that
no client *secret* ships, and that the backend checks the id token it receives.
The generator writes only client IDs; a secret in that file would be readable by
anyone holding the APK.

## Second finding, 28 December: the generated Dart const does not survive the release build

The generated file works in debug. In the debug APK from commit e6b5055, the
server client ID appears twice inside `assets/flutter_assets/kernel_blob.bin`.

It does not reach the release snapshot. Run 52296813503, job "Build release
APK (arm64)", step "Check the client IDs reached the binary":

```
565855725530-p7jjesjfc7msu... ascii=0 utf16=0 in /tmp/apk-check/lib/arm64-v8a/libapp.so
```

and in that same `libapp.so`, `qrsh-copy.qrshbackup` is present twice and
`serverClientId` three times. So the search method finds strings, the code that
uses the value is compiled in, and the value itself is not there: at the point
of use the compiler folded an empty string.

That means the const is not a safe carrier either. It is read from a file the
build wrote, so the file cannot be the problem - unless the release compile ran
before the write, which the log order rules out.

That ruled out the second carrier, and the fix above is what followed: stop
asking the compiler to carry the value at all, package it as an asset, and read
it at startup with `rootBundle`. An asset is packaged verbatim, so its presence
in the APK is checkable by unzipping the file, and nothing can be folded,
tree-shaken or cached away.

## What is still open

The configuration bug is closed. These are not, and none of them is proven:

1. **A real upload into his Drive app folder.** The backup writes and the
   restore reads back at the file level in tests, and the envelope round trip
   passes there. Whether a copy actually appears in his Drive app folder, with
   his account, is unproven.
2. **A restore on a second device.** Nothing has read a real backup back on a
   fresh install. Until that happens the backup is a promise, not a feature.
3. **Google accepting the sign-in.** The APK now carries both client IDs, which
   the release job proves. What no build can prove is that Google accepts the
   request: the OAuth client's registered SHA-1 has to match the certificate the
   APK is signed with, and only a real device with a real account answers that.
   The signing key is now committed at `android/keystore/debug.keystore` with
   its fingerprints recorded, so this is a console question rather than a build
   question.

Read this file as: sign-in configuration fixed, backup still unproven end to
end.

## Related, already fixed

- The release manifest had no `INTERNET` permission.
- The screen could spin forever; it now has its own deadline, a named reason,
  the failing step, a Details line with the raw exception, and a retry that
  repeats the failed step.
- The automatic copy read a provider during mount and threw; it now runs after
  the first frame and swallows its own failures.
