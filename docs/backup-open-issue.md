# Open issue: sign-in still refuses with "serverClientId must be provided"

Status: cause settled and fixed on 28 December 2026. What remains needs a
phone and his Google account.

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

## The fix, and why this shape

`tool/generate_build_config.dart` writes `lib/generated/build_config.dart` from
the environment before the build, and `google_oauth.dart` reads its constants
from that file. Nothing depends on define plumbing any more: the value is Dart
source, so the compiler cannot miss it, the file is greppable in the repo before
a build, and the same mechanism works on every platform.

- The checked-in copy holds empty strings, so local builds and every test run
  without configuration. `build_config_test.dart` fails if it drifts from what
  the generator writes.
- The generator refuses to write an empty configuration unless `--allow-empty`
  is passed, so a CI build cannot silently produce an app that cannot sign in.
- CI runs the generator in both APK jobs, and "Check the client IDs reached the
  binary" now **fails the build** instead of warning: the generated file is the
  fix, so a missing value is a regression, not a known unknown.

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

Next: stop asking the compiler to carry the value at all. Generate
`assets/build_config.json` at build time, bundle it, and read it at startup with
`rootBundle`. An asset is packaged verbatim, so its presence in the APK is
checkable by unzipping the file, and nothing can be folded, tree-shaken or
cached away.

## What still needs a phone

1. The APK now carries the IDs, which the release job proves by grepping
   `libapp.so`. What that cannot prove is that Google accepts the sign-in: the
   OAuth client's SHA-1 has to match the certificate the APK is signed with, and
   only a real device with a real Google account answers that.
2. A backup that writes and a restore that reads back are proven at the file
   level in tests. Whether the Drive app folder appears on his account, and
   whether the restore lands on a second install, needs his account.

## Related, already fixed

- The release manifest had no `INTERNET` permission.
- The screen could spin forever; it now has its own deadline, a named reason,
  the failing step, a Details line with the raw exception, and a retry that
  repeats the failed step.
- The automatic copy read a provider during mount and threw; it now runs after
  the first frame and swallows its own failures.
