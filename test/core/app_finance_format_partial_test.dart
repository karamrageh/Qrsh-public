import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_finance_format.dart';

void main() {
  const en = Locale('en');
  const ar = Locale('ar');

  group('partialAmount', () {
    test('groups the whole part while it is still being typed', () {
      expect(
        AppFinanceFormat.partialAmount('1234567', locale: en),
        '1,234,567',
      );
    });

    test('keeps the separator and the cents exactly as typed', () {
      expect(AppFinanceFormat.partialAmount('1234.', locale: en), '1,234.');
      expect(AppFinanceFormat.partialAmount('1234.5', locale: en), '1,234.5');
      expect(AppFinanceFormat.partialAmount('1234.05', locale: en), '1,234.05');
    });

    test(
      'an empty entry stays empty, so the caller decides the placeholder',
      () {
        expect(AppFinanceFormat.partialAmount('', locale: en), '');
      },
    );

    test('Arabic writes the same amount in Arabic numerals and separators', () {
      expect(AppFinanceFormat.partialAmount('1234.5', locale: ar), '١٬٢٣٤٫٥');
    });

    test(
      'the separator a person types matches the one the amount is drawn with',
      () {
        expect(AppFinanceFormat.decimalSeparator(en), '.');
        expect(AppFinanceFormat.decimalSeparator(ar), '٫');
      },
    );

    test('localizeDigits leaves other characters alone', () {
      expect(AppFinanceFormat.localizeDigits('12', locale: en), '12');
      expect(AppFinanceFormat.localizeDigits('12', locale: ar), '١٢');
    });
  });
}
