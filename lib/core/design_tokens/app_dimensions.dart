/// Central spacing, radius, elevation and layout tokens.
abstract final class AppDimensions {
  // -- Space ----------------------------------------------------------------
  static const double spaceXs = 4;

  /// The 12pt step. Sits between [spaceSm] and [spaceMd] and is the gap between
  /// rows inside a group.
  static const double spaceMs = 12;

  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;
  static const double spaceXxl = 48;

  // -- Radius ---------------------------------------------------------------
  static const double radiusSm = 8;

  /// Cards, fields and buttons share one radius. The old 14 was on no scale.
  static const double radiusMd = 20;
  static const double radiusLg = 20;
  static const double sheetRadius = 28;

  // -- Strokes --------------------------------------------------------------
  static const double borderHairline = 1;

  /// The focus ring is 2px with a 2px offset, never a colour change alone.
  static const double focusRingWidth = 2;
  static const double focusRingOffset = 2;

  // -- Icons ----------------------------------------------------------------
  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double iconLg = 32;

  // -- Layout ---------------------------------------------------------------
  /// Content is fluid to this width and centred above it. The old 720 stretched
  /// a money row until a figure and its label were a hand-span apart.
  static const double maxContentWidth = 428;
  static const double cardElevation = 0;
  static const double navHeight = 76;

  /// The quick-add action: a circle, lifted above the bar's top edge.
  static const double addButtonSize = 54;
  static const double addButtonLift = 24;
  static const double touchTarget = 48;
}
