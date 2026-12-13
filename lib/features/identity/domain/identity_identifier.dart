/// What a person signs in with: an email address or a phone number.
///
/// Both are normalised before they are stored or compared, so `Name@X.com` and
/// `name@x.com` are the same account, and `+20 106 602 1103` and
/// `+201066021103` are the same number.
abstract final class IdentityIdentifier {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phone = RegExp(r'^\+?\d{8,15}$');

  /// Lower-cases an email address and strips everything but digits and a
  /// leading `+` from a phone number.
  static String normalise(String raw) {
    final trimmed = raw.trim();
    if (trimmed.contains('@')) return trimmed.toLowerCase();
    return _digitsOf(trimmed);
  }

  static bool isValid(String raw) {
    final value = normalise(raw);
    return _email.hasMatch(value) || _phone.hasMatch(value);
  }

  static bool isPhone(String normalised) => !normalised.contains('@');

  /// The form shown back to the person: a phone keeps its country code, its
  /// first group and its last four digits, and an email keeps its first letter
  /// and its domain. Enough to recognise, not enough to read off a screenshot.
  static String masked(String normalised) {
    if (!isPhone(normalised)) {
      final at = normalised.indexOf('@');
      if (at <= 0) return normalised;
      return '${normalised.substring(0, 1)}•••${normalised.substring(at)}';
    }
    final digits = _digitsOf(normalised).replaceAll('+', '');
    final plus = normalised.startsWith('+') ? '+' : '';
    if (digits.length < 9) return normalised;
    return '$plus${digits.substring(0, 2)} ${digits.substring(2, 5)} '
        '… ${digits.substring(digits.length - 4)}';
  }

  static String _digitsOf(String raw) {
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final unit = raw.codeUnitAt(i);
      final isDigit = unit >= 0x30 && unit <= 0x39;
      if (isDigit) {
        buffer.writeCharCode(unit);
      } else if (unit == 0x2B && buffer.isEmpty) {
        buffer.writeCharCode(unit);
      }
    }
    return buffer.toString();
  }
}
