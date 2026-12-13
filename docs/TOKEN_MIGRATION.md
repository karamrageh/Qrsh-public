# Design token migration

The app's palette is being replaced with the QRSH brand system. This note records
what changed, why, and what is deliberately left for later.

## What changed in this pass

Four files in `lib/core/design_tokens/` only. No screen, no widget, no dependency.

### `app_colors.dart`

Replaced. The old palette was a generic blue set: `midnightNavy #0B1220`,
`digitalBlue #579CFF`, `deepOcean #142238`, `skyBlue #93C5FD`,
`lightPrimary #2563EB`. None of those values appeared in the brand system. The
new file carries the brand primitives (abyss, deep, electric, biolum, coral,
foam, paper) and, above them, per-brightness semantic tokens.

Every legacy constant name is retained as an alias pointing at a brand value, so
no existing call site had to change to compile.

### `app_typography.dart`

The nine text styles no longer carry a colour. Colour now comes from the theme,
per brightness. A hardcoded colour here was why dark mode was at risk of dark
text on a dark surface: `labelMedium` carried `softSlate #94A3B8` directly.

`AppTypography.number()` gained tabular figures, and its `color` parameter is now
nullable. When it is null the style inherits the surrounding colour, which is
correct in both themes. Callers that pass a colour are unaffected.

### `app_dimensions.dart`

- Added `spaceMs = 12`.
- `radiusMd` 14 to 20, so cards, fields and buttons share one radius.
- `maxContentWidth` 720 to 428. A money row stretched to 720 logical pixels
  separates a figure from its label by a hand-span.
- Added `borderHairline`, `focusRingWidth`, `focusRingOffset`.

### `app_theme.dart`

- `primary` and `error` are now brightness-dependent. Previously `primary` was
  the light theme's blue in both themes, and `error` was `#B91C1C` in both, which
  measures 2.89:1 on the dark canvas.
- `outline`, every input border and every card border now use a strong border
  token. The old values measured 1.23 to 1.40 against their surfaces; a control
  edge needs 3:1.
- `outlineVariant` and `dividerTheme` use the subtle token, for separation that
  is not a control boundary.
- Added `focusColor`, `focusedBorder` and `focusedErrorBorder` at 2px, so focus
  is a ring rather than a colour change alone.
- Added `disabledBorder` and `errorBorder`, which were previously falling through
  to defaults.
- `splashFactory` is disabled; the app's own pressed state replaces the ripple.
- Text colours are applied through `TextTheme.apply` with all four colour
  arguments, so titles and labels are covered and not just body text.

## Measured result

| Pair | Before | After | Requirement |
|---|---|---|---|
| Secondary text, light | 2.41 | 4.57 to 4.92 | 4.5 |
| Secondary text, dark | 6.23 | 5.37 | 4.5 |
| Control border, light | 1.23 to 1.31 | 3.33 to 3.58 | 3.0 |
| Control border, dark | 1.40 | 3.05 to 3.11 | 3.0 |
| Error text, dark | 2.89 | 5.81 to 6.75 | 4.5 |
| Success text, dark | 4.12 | 9.73 | 4.5 |
| Selected tab label, dark | 3.09 | 10.04 | 4.5 |

## What is deliberately not done

- **No screen was touched.** Spacing and layout are unchanged apart from the two
  dimension values above.
- **`AppColors.softSlate` is left at its old value and deprecated.** One constant
  cannot be correct in both themes. Repointing it would have fixed light mode and
  broken dark. It is safe to leave because nothing outside the token files reads
  it any more: every use was in `app_typography.dart` and `app_theme.dart`, both
  replaced here. The constant can be deleted once a compile confirms no reader
  remains.
- **`AppDimensions.spaceMd` stays at 16.** The 12pt step was added as a new token
  rather than repointing `spaceMd`, because 60 call sites use `spaceMd` and
  changing its value would reflow every screen in a commit that no screen review
  covers. Mapping the ladder onto the screens is a Phase 2 change.
- **The tab bar is still hand-rolled and still uses `MaterialPageRoute`.** Route
  transitions are a shell change, not a token change.
- **No contrast test exists yet.** The values above were measured when they were
  chosen. A test that asserts them belongs with the token layer's test suite.
