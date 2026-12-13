# QRSH Design System

## Approval status

The palette and typography below were **explicitly approved in the QRSH-001
Sprint 1 brief**. They are centralized in `lib/core/design_tokens/`; any future
change must be approved and recorded in `CHANGELOG.md`.

## 1. Colour tokens

Defined in `lib/core/design_tokens/app_colors.dart`.

| Token | Hex | Use |
| --- | --- | --- |
| `midnightNavy` | `#0B1220` | Dark background, high-contrast text |
| `digitalBlue` | `#579CFF` | Secondary brand accent |
| `deepOcean` | `#142238` | Dark surface |
| `skyBlue` | `#93C5FD` | Light surface accent |
| `softSlate` | `#94A3B8` | Muted text / outlines |
| `softWhite` | `#F1F5F9` | Dark-mode primary text, light surface accent |
| `lightBackground` | `#F5F8FC` | Light background |
| `lightPrimary` | `#2563EB` | Light-mode primary action / selected state |
| `success` | `#2F855A` | Positive financial indicator |
| `warning` | `#B45309` | Caution indicator |
| `error` | `#B91C1C` | Negative / error indicator |

Semantic aliases (`primary`, `surface`, `onSurface`, etc.) remain for Sprint 0
compatibility but new code should use the named palette tokens or
`Theme.of(context).colorScheme`.

## 2. Typography

Defined in `app_typography.dart` and registered in `pubspec.yaml`:

- **IBM Plex Sans Arabic** — Regular/400, Medium/500, SemiBold/600, Bold/700;
  primary UI and Arabic text.
- **Space Grotesk** (variable) — financial numbers and compatible Latin text.

`AppTheme` applies the text theme with semantic body/display colours from the
current `ColorScheme`, so dark-mode numbers remain readable.

## 3. Spacing, radius, elevation, touch targets

Defined in `app_dimensions.dart`: `spaceXs` 4, `spaceSm` 8, `spaceMd` 16,
`spaceLg` 24, `spaceXl` 32, `spaceXxl` 48; radii 8/14/20 plus `sheetRadius` 28;
`maxContentWidth` 720; `touchTarget` 48; `navHeight` 76; `cardElevation` 0.
Elevation is intentionally low; cards use a border instead of a heavy shadow.

## 4. Themes

`AppTheme.light` and `AppTheme.dark` build explicit `ColorScheme` values from
the approved palette. `QrshApp` supports `ThemeMode.light`, `dark`, and
`system`, persisted with `SharedPreferences`. No excessive gradients,
animations, or decorative elements are used.

## 5. Reusable components

`lib/shared/widgets/qrsh_widgets.dart` provides:

- `QrshCard`, `QrshPrimaryButton`, `QrshSecondaryButton`
- `QrshTextField`
- `FinancialIndicator`
- `QrshEmptyState`, `QrshLoadingState`
- `QrshSectionHeader`
- `QrshWordmark` (temporary text wordmark only; no invented logo)

## 6. Usage rules

1. Import `package:qrsh/core/design_tokens/design_tokens.dart` for tokens.
2. Prefer `Theme.of(context).colorScheme` for semantic colours.
3. Do not define literal hex colours in feature widgets.
4. Add new tokens centrally with semantic names.
5. Keep touch targets at least 48×48 and support text scaling without clipping.
6. Avoid generic Material appearance and unnecessary decoration.

## 7. Accessibility

- Body text targets WCAG AA contrast.
- Icons/buttons carry semantics labels where interactive.
- RTL and LTR layouts were checked at 900×700 via web screenshots; full
  device-level accessibility audit remains a later-sprint activity.
