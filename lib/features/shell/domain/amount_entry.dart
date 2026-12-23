/// An amount as it is typed on a keypad, before it is money.
///
/// The keypad is the only way an amount is entered, so this is the one place
/// that decides what a sequence of taps means: one separator at most, never
/// more cents than the currency has, and a leading zero that is replaced
/// rather than kept. It holds ASCII digits and a point; the locale's numerals
/// are applied when it is drawn, and [AppFinanceFormat.parseMinorUnits] turns
/// it into integer minor units when it is recorded. Nothing here rounds,
/// guesses or pads a value.
class AmountEntry {
  const AmountEntry._(this.text);

  /// Nothing typed yet.
  static const AmountEntry empty = AmountEntry._('');

  /// Digits as typed, with a `.` once a separator has been placed. Kept as
  /// text because `12.` and `12` are different states: the first is waiting
  /// for its cents, and losing that makes the point disappear under the
  /// person's finger.
  final String text;

  /// The most whole digits an amount may have. Twelve is beyond any amount
  /// this app will hold and stops a stuck key from becoming a number the
  /// database cannot store.
  static const int maxWholeDigits = 12;

  bool get isEmpty => text.isEmpty;

  /// Whether a separator has been placed, so the keypad can stop offering it.
  bool get hasSeparator => text.contains('.');

  /// How many cents have been typed.
  int get fractionDigits {
    final separator = text.indexOf('.');
    return separator < 0 ? 0 : text.length - separator - 1;
  }

  /// [digit], appended, or this entry unchanged when it cannot be.
  ///
  /// A digit past the currency's precision is dropped rather than rounding the
  /// amount: the person sees what they typed, and what they typed is what is
  /// recorded.
  AmountEntry appendDigit(String digit, {int decimalDigits = 2}) {
    if (!RegExp(r'^[0-9]$').hasMatch(digit)) return this;
    if (hasSeparator) {
      if (fractionDigits >= decimalDigits) return this;
      return AmountEntry._('$text$digit');
    }
    // A lone zero is a placeholder, not a leading digit: 0 then 5 is 5.
    if (text == '0') return AmountEntry._(digit);
    if (text.length >= maxWholeDigits) return this;
    return AmountEntry._('$text$digit');
  }

  /// The decimal separator, placed once. On an empty entry it opens as `0.`
  /// so the amount on screen is always a number rather than a stray point.
  AmountEntry appendSeparator() {
    if (hasSeparator) return this;
    return AmountEntry._(text.isEmpty ? '0.' : '$text.');
  }

  /// The last character removed, or this entry unchanged when it is empty.
  AmountEntry backspace() {
    if (text.isEmpty) return this;
    return AmountEntry._(text.substring(0, text.length - 1));
  }

  @override
  bool operator ==(Object other) => other is AmountEntry && other.text == text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => 'AmountEntry($text)';
}
