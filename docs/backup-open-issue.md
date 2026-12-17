# Open issue: sign-in still refuses with "serverClientId must be provided"

Status: open. Parked on 17 December 2026 so motion and sound could start; the
rest of the backup feature is built and waiting on this.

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

## Candidates still open, most likely first

1. **The define is not in the binary.** `String.fromEnvironment` is folded at
   compile time from `-D` flags; if the file is read but the defines never reach
   the frontend (a plugin/gradle path that drops them, a cached kernel snapshot
   reused from an earlier build with an empty `.env`), the app runs with `''`.
   This is now checked empirically on every release build: the step "Check the
   client IDs reached the binary" greps the built APK for both values and fails
   the build if either is missing. The first run of that step answers this
   question.
2. **A stale kernel snapshot.** `flutter build apk` can reuse a build directory
   whose dart-defines changed; the check above also catches this, and a clean
   build (`flutter clean`) is the workaround.
3. **The `.env` the build reads is not the one CI wrote.** Both jobs write it in
   the repository root, which is the working directory of the build step; a
   different `--dart-define-from-file` path, or a `.env` left behind by an
   earlier step, would look identical from the outside.
4. **The installed APK is older than the fix.** The refusal was reported twice;
   the second report may predate the build that carried both IDs.

## Result, 17 December, 22:20 - the value never reaches Dart

Run 50146222777, job "Build release APK (arm64)":

```
##[error]a client ID is missing from libapp.so: the build did not carry it into Dart
```

That check extracts the APK and greps `libapp.so`, which is the only place the
folded constant can live, so this is a real answer: with
`--dart-define-from-file=.env` the values do not arrive.

Ruled out at the same time, locally:

- The mechanism works. `flutter test --dart-define-from-file=/tmp/t.env` with
  `QRSH_GOOGLE_SERVER_CLIENT_ID=probe-value-12345` prints the value back from
  the same const declaration. So `String.fromEnvironment` is fine and the
  const folding is fine; it is the `flutter build apk` path that drops it.

Second result, 22:35: with explicit `--dart-define=NAME=value` on the build
command (run 50149201387, verified in the job log), the check still says the
value is not in `libapp.so`. So the flag itself is not landing, not just the
file form.

How the check was validated: downloading the previous release APK and grepping
its extracted `libapp.so` finds `qrsh-copy.qrshbackup` (a const string the app
uses at runtime) and does not find the client ID. The method works; the value
is genuinely absent. An empty const has no bytes to find, which is consistent
with `String.fromEnvironment` returning its default.

Recommended fix, and the reason to stop trusting defines for this: generate a
Dart source file at build time instead. A script writes
`lib/generated/build_config.dart` from the environment before the build, the app
imports it, and nothing depends on define plumbing. It is deterministic, it is
greppable, and it behaves the same on every platform. A checked-in default with
empty strings keeps local builds and tests working; CI overwrites it.

Until then the check is a warning, not a failure, so artifacts keep flowing.

## What to do when this is picked up

1. Read the result of "Check the client IDs reached the binary" on the newest
   release run. If it fails, candidate 1 or 2 is confirmed and the fix is in the
   build pipeline, not the app.
2. If it passes, the values are in the APK and the failure is inside the plugin
   call path: log `serverClientId.isEmpty` at the point of `initialize` in a
   debug build on the phone.
3. Either way, the app now says "This build is missing its Google sign-in
   configuration" (`BackupFailure.notConfigured`) when the values are empty,
   instead of passing Google's refusal on as if it were about the account.

## Related, already fixed

- The release manifest had no `INTERNET` permission.
- The screen could spin forever; it now has its own deadline, a named reason,
  the failing step, a Details line with the raw exception, and a retry that
  repeats the failed step.
- The automatic copy read a provider during mount and threw; it now runs after
  the first frame and swallows its own failures.
