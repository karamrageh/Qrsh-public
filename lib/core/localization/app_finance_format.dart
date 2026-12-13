import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/finance/domain/entities/money.dart';

/// Locale-aware formatting for financial values.
///
/// No value is calculated here; only presentation of numeric values is
/// localized. Accounting always stays in integer minor currency units.
abstract final class AppFinanceFormat {
  static String currency(
    String raw, {
    required Locale locale,
    required String symbol,
  }) {
    final sign = RegExp(r'^[+-]').firstMatch(raw)?.group(0) ?? '';
    final digits = raw.replaceFirst(RegExp(r'^[+-]'), '').replaceAll(',', '');
    final value = double.tryParse(digits) ?? 0;
    final formatted = NumberFormat.currency(
      locale: locale.toString(),
      symbol: symbol,
      decimalDigits: 2,
    ).format(value);
    return '$sign$formatted';
  }

  /// Formats a [Money] amount (integer minor units) for display.
  static String money(
    Money money, {
    required Locale locale,
    required String symbol,
  }) {
    final sign = money.amount < 0 ? '-' : '';
    final abs = money.amount.abs();
    final pow = Money.pow10(money.currency.decimalDigits);
    final major = abs ~/ pow;
    final minor = abs % pow;
    final minorStr = minor.toString().padLeft(
      money.currency.decimalDigits,
      '0',
    );
    final value = double.tryParse('$major.$minorStr') ?? 0;
    final formatted = NumberFormat.currency(
      locale: locale.toString(),
      symbol: symbol,
      decimalDigits: money.currency.decimalDigits,
    ).format(value);
    return '$sign$formatted';
  }

  /// Formats a [DateTime] as an ISO-shaped short date: 2026-12-13.
  ///
  /// The pattern is numeric and the app shows Latin digits by design, so no
  /// locale data is involved. [locale] is accepted to keep call sites honest
  /// about which locale they are rendering for, but the output does not vary
  /// with it, and formatting never depends on `initializeDateFormatting`
  /// having run.
  static String date(DateTime date, {Locale? locale}) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// Formats a scaled integer (for example an asset quantity) using at most
  /// [decimalDigits] decimal places. Presentation only; values stay integers.
  static String scaled(
    int value, {
    required int decimalDigits,
    required Locale locale,
  }) {
    final pow = Money.pow10(decimalDigits);
    final magnitude = value.abs();
    final major = magnitude ~/ pow;
    final minor = magnitude % pow;
    final sign = value < 0 ? '-' : '';
    if (minor == 0) {
      return '$sign${NumberFormat.decimalPattern(locale.toString()).format(major)}';
    }
    final decimal = minor / pow;
    final pattern = '#,##0.${'#' * decimalDigits}';
    return '$sign${NumberFormat(pattern, locale.toString()).format(major + decimal)}';
  }

  /// Parses decimal currency text (Western or Arabic-Indic digits) into
  /// integer minor units, returning `null` if invalid or negative.
  static int? parseMinorUnits(String raw, {int decimalDigits = 2}) {
    return parseScaled(raw, decimalDigits: decimalDigits);
  }

  /// Parses a decimal string into a scaled integer with exactly
  /// [decimalDigits] fractional digits. Inputs with more fractional digits than
  /// supported, non-numeric characters, or negative values are rejected.
  static int? parseScaled(String raw, {required int decimalDigits}) {
    final normalized = _normalizeNumericInput(raw.trim());
    if (normalized.isEmpty) return null;
    if (normalized.startsWith('-') || normalized.startsWith('+')) return null;

    final parts = normalized.split('.');
    if (parts.length > 2) return null;
    final wholeText = parts[0];
    final fractionText = parts.length == 2 ? parts[1] : '';

    if (wholeText.isEmpty && fractionText.isEmpty) return null;
    if (wholeText.isNotEmpty && !RegExp(r'^\d+$').hasMatch(wholeText)) {
      return null;
    }
    if (fractionText.isNotEmpty && !RegExp(r'^\d+$').hasMatch(fractionText)) {
      return null;
    }
    if (fractionText.length > decimalDigits) return null;

    final whole = wholeText.isEmpty ? 0 : int.tryParse(wholeText);
    if (whole == null) return null;
    final fraction = fractionText.isEmpty
        ? 0
        : int.parse(fractionText.padRight(decimalDigits, '0'));
    final pow = Money.pow10(decimalDigits);
    if (whole > (0x7FFFFFFFFFFFFFFF - fraction) ~/ pow) return null;
    return whole * pow + fraction;
  }

  static String _normalizeNumericInput(String input) {
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    const easternArabicIndic = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      final idx1 = arabicIndic.indexOf(ch);
      if (idx1 >= 0) {
        buffer.write(idx1);
        continue;
      }
      final idx2 = easternArabicIndic.indexOf(ch);
      if (idx2 >= 0) {
        buffer.write(idx2);
        continue;
      }
      if (ch == '٫') {
        buffer.write('.');
        continue;
      }
      if (ch == ',' || ch == '٬') {
        continue;
      }
      buffer.write(ch);
    }
    return buffer.toString();
  }
}
