# QRSH-001 Hotfix02 — Arabic Localization Fix

Date: 2026-11-26 · Status: implementation and verification complete; physical-device acceptance pending

## 1. Reported failure

After the physical-device acceptance of Hotfix01, switching the app to Arabic
produced:

> No MaterialLocalizations found. AppBar widgets require MaterialLocalizations
> to be provided by a Localizations widget ancestor.

The dashboard was visible behind the Flutter error overlay. This was a real
localization configuration failure, not an overlay-only problem.

## 2. Root cause

`lib/app/qrsh_app.dart` built `MaterialApp` with only:

```dart
localizationsDelegates: const [AppLocalizations()],
```

`AppLocalizations` is a `LocalizationsDelegate<AppStrings>`; it provides only
the QRSH string catalogue. It does **not** provide `MaterialLocalizations`,
`WidgetsLocalizations`, or `CupertinoLocalizations`.

When the locale changed to Arabic, `AppBar`, bottom sheets, dialogs and other
Material widgets looked up `MaterialLocalizations` in the `Localizations`
ancestor and found none. That is the exact source of the runtime exception.

Other contributing findings:

- `pubspec.yaml` did not declare `flutter_localizations` as a direct dependency.
- `supportedLocales` was correct (`en`, `ar`) but cannot itself supply delegates.
- The exception was independent of the locale persistence logic, which was
  already storing `ar` / `en` correctly.

## 3. Fix

### 3.1 Delegates

`lib/app/qrsh_app.dart` now registers:

```dart
localizationsDelegates: const [
  GlobalMaterialLocalizations.delegate,
  flutter_localizations.GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  AppLocalizations(),
],
```

- `GlobalMaterialLocalizations.delegate` comes from `material_ui` on Flutter
  3.50; it is the same material delegate required by the brief, and the package
  deprecates the older `flutter_localizations` copy.
- `GlobalWidgetsLocalizations.delegate` is imported from
  `package:flutter_localizations/flutter_localizations.dart`.
- `GlobalCupertinoLocalizations.delegate` comes from `cupertino_ui`, the
  non-deprecated Flutter 3.50 location for that delegate.
- `AppLocalizations()` is preserved for QRSH copy.

`flutter_localizations`, `cupertino_ui` (already transitive via `material_ui`)
and `intl` are now explicit SDK/direct dependencies. No router, state manager,
backend client, or other unnecessary dependency was added.

### 3.2 Locales and dynamic switching

`AppLocalizations.supportedLocales` remains `[Locale('en'), Locale('ar')]`.
`MaterialApp.locale` is driven by `AppSettingsController.locale`, so dynamic
switching and persisted preferences are unchanged.

### 3.3 Remaining hardcoded English labels

The static demo data in `lib/features/demo/presentation/demo_finance_data.dart`
was converted to locale-aware functions. Labels now resolve through
`AppStrings`:

- Cash → `نقد`
- Savings → `مدخرات`
- Investments → `استثمارات`
- Rent / Internet / Salary / Groceries / Transfer to savings
- Account, asset, liability and goal names
- Demo dates such as `01 Dec` → `١ ديسمبر`

The `English` / `العربية` language choices in Settings are now localized too.

### 3.4 Currency formatting

Added `AppFinanceFormat.currency`, using `intl.NumberFormat.currency` with the
active locale and a localized currency label (`EGP` / `ج.م.`). Numeric values
remain static demonstration strings; no calculation or authoritative financial
logic was introduced.

### 3.5 RTL and Material widgets

- `MaterialApp.locale` + `supportedLocales` drive `Directionality`, so AppBars,
  bottom navigation, dialogs, bottom sheets and SnackBars follow RTL/LTR.
- Directional icons use their matching text-direction variants where available.
- Interactive icon buttons retain localized tooltips, which also supply
  accessibility labels.
- The Quick Add sheet and all navigation destinations were exercised in Arabic
  widget tests.

## 4. Design token comparison

No approved visual value was changed.

| Area | Approved QRSH identity | Implemented | Difference |
| --- | --- | --- | --- |
| Palette | `#0B1220`, `#579CFF`, `#142238`, `#93C5FD`, `#94A3B8`, `#F1F5F9`, `#F5F8FC`, `#2563EB` | Exact values in `AppColors` | None |
| Typography | IBM Plex Sans Arabic; Space Grotesk for financial numbers | Bundled and registered; number style uses Space Grotesk | None |
| Light/dark/system themes | Required | Implemented with approved palette | None |
| Navigation shell | Home, Money, Quick Add, Wealth, Journey | Implemented unchanged | None |
| Semantic state colours | Not specified in the approval list | Added `success`, `warning`, `error` | Additions only; no approved value overridden |
| Radius/elevation/touch targets | Not numerically specified in the brief | `radiusSm 8`, `radiusMd 14`, `radiusLg 20`, `sheetRadius 28`, `cardElevation 0`, `touchTarget 48`, `navHeight 76` | Sprint 1 implementation choices; no redesign in this hotfix |

No redesign or token change was made without approval.

## 5. Regression tests

Added `test/localization/arabic_localization_test.dart`, covering:

- Cold start with Arabic selected
- Cold start with English selected
- English → Arabic switching
- Arabic → English switching
- Material widget localization in both locales
- All navigation destinations in Arabic
- Quick Add in Arabic
- Light, dark and system themes in both languages
- Persisted locale after restarting the controller
- `expect(tester.takeException(), isNull)` after rendering and switching

Final execution results are recorded in `docs/SPRINT1_VERIFICATION.md`.

Sprint 2 remains stopped pending physical-device acceptance.

## 6. Verification results

- Formatting: clean (35 files, 0 changed)
- `flutter analyze --fatal-infos`: `No issues found!`
- `flutter test --reporter expanded`: **`+19: All tests passed!`**
- Web build: `flutter build web --release --no-wasm-dry-run` succeeded
- Fresh Android kernel SHA-256:
  `50722f2d5df8b0afbd6dcb6736634063695953ed6b99b57ed1c854ff256050bd`
- APK kernel hash matches the verified fresh kernel exactly
- APK contains `3a3a198` and `1.0.2+3` markers and no legacy marker
- APK: `artifacts/QRSH-Sprint1-Hotfix02-arm64-debug.apk`
  - package `com.qrsh.qrsh`
  - versionCode `3`, versionName `1.0.2`
  - v2 signature verified
  - SHA-256 `8ae2627272213e40187021c55eee2b7c0ec8699bdd1d63f87bac89c3fb72f20e`
  - size 92,020,076 bytes
- Source commit embedded in the binary and shown in Settings: **`3a3a198`**

No emulator or connected Android device is available here, so the APK was not
installed on Android in this environment. Physical-device acceptance of Arabic
switching is still required. Sprint 2 remains stopped.
