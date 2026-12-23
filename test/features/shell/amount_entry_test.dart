import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/shell/domain/amount_entry.dart';

void main() {
  group('AmountEntry', () {
    test('starts empty and builds up a number one digit at a time', () {
      var entry = AmountEntry.empty;
      expect(entry.isEmpty, isTrue);

      entry = entry.appendDigit('1').appendDigit('2').appendDigit('5');
      expect(entry.text, '125');
      expect(entry.isEmpty, isFalse);
    });

    test('a lone zero is replaced, not kept as a leading digit', () {
      final entry = AmountEntry.empty.appendDigit('0').appendDigit('5');
      expect(entry.text, '5');
    });

    test('the separator is placed once, and opens as 0. when empty', () {
      final opened = AmountEntry.empty.appendSeparator();
      expect(opened.text, '0.');
      expect(opened.appendSeparator().text, '0.');
      expect(opened.appendDigit('5').text, '0.5');
    });

    test('keeps the separator after it is typed, so the cents have a home', () {
      final entry = AmountEntry.empty.appendDigit('1').appendSeparator();
      expect(entry.text, '1.');
      expect(entry.fractionDigits, 0);
      expect(entry.text, '1.');
    });

    test('never takes a third decimal: what is shown is what is recorded', () {
      final entry = AmountEntry.empty
          .appendDigit('1')
          .appendDigit('2')
          .appendSeparator()
          .appendDigit('3')
          .appendDigit('4')
          .appendDigit('5');
      expect(entry.text, '12.34');
    });

    test('backspace removes one character and stops at empty', () {
      var entry = AmountEntry.empty.appendDigit('7').appendSeparator();
      expect(entry.backspace().text, '7');
      expect(entry.backspace().backspace().text, '');
      expect(AmountEntry.empty.backspace().text, '');
    });

    test('a stuck key cannot grow the amount past what money can hold', () {
      var entry = AmountEntry.empty;
      for (var i = 0; i < 30; i++) {
        entry = entry.appendDigit('9');
      }
      expect(entry.text.length, AmountEntry.maxWholeDigits);
    });

    test('refuses anything that is not a digit', () {
      expect(AmountEntry.empty.appendDigit('a').text, '');
      expect(AmountEntry.empty.appendDigit('-').text, '');
    });
  });
}
