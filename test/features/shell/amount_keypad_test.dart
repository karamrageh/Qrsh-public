import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/features/shell/presentation/amount_keypad.dart';

Widget _host({
  required ValueChanged<String> onDigit,
  VoidCallback? onSeparator,
  VoidCallback? onBackspace,
  Locale locale = const Locale('en'),
  double height = 220,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: 360,
          height: height,
          child: AmountKeypad(
            locale: locale,
            backspaceLabel: 'Delete digit',
            onDigit: onDigit,
            onSeparator: onSeparator ?? () {},
            onBackspace: onBackspace ?? () {},
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('every digit, the separator and backspace are there', (
    tester,
  ) async {
    await tester.pumpWidget(_host(onDigit: (_) {}));

    for (var d = 0; d <= 9; d++) {
      expect(find.byKey(ValueKey('keypad-$d')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('keypad-separator')), findsOneWidget);
    expect(find.byKey(const ValueKey('keypad-backspace')), findsOneWidget);
  });

  testWidgets('a tap reports the digit it stands for', (tester) async {
    final tapped = <String>[];
    await tester.pumpWidget(_host(onDigit: tapped.add));

    await tester.tap(find.byKey(const ValueKey('keypad-7')));
    await tester.tap(find.byKey(const ValueKey('keypad-0')));
    expect(tapped, ['7', '0']);
  });

  testWidgets('separator and backspace report their own actions', (
    tester,
  ) async {
    var separators = 0;
    var backspaces = 0;
    await tester.pumpWidget(
      _host(
        onDigit: (_) {},
        onSeparator: () => separators++,
        onBackspace: () => backspaces++,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('keypad-separator')));
    await tester.tap(find.byKey(const ValueKey('keypad-backspace')));
    expect(separators, 1);
    expect(backspaces, 1);
  });

  testWidgets('1, 2, 3 read left to right even when the app is in Arabic', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: _host(onDigit: (_) {}, locale: const Locale('ar')),
      ),
    );

    final one = tester.getCenter(find.byKey(const ValueKey('keypad-1'))).dx;
    final three = tester.getCenter(find.byKey(const ValueKey('keypad-3'))).dx;
    expect(one, lessThan(three));
    // And the keys are written in Arabic numerals, like the amount above them.
    expect(find.text('١'), findsOneWidget);
  });

  testWidgets('keys are big enough to hit with a thumb at full height', (
    tester,
  ) async {
    await tester.pumpWidget(_host(onDigit: (_) {}));
    final size = tester.getSize(find.byKey(const ValueKey('keypad-5')));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, greaterThanOrEqualTo(48));
  });

  testWidgets('a short screen gets shorter keys rather than an overflow', (
    tester,
  ) async {
    await tester.pumpWidget(_host(onDigit: (_) {}, height: 120));

    // Four rows fit in the height they are given: no striped band, no
    // exception, and the keys simply get smaller.
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('keypad-5')), findsOneWidget);
    expect(find.byKey(const ValueKey('keypad-backspace')), findsOneWidget);
  });

  testWidgets('the backspace key says what it does to a screen reader', (
    tester,
  ) async {
    await tester.pumpWidget(_host(onDigit: (_) {}));
    expect(find.bySemanticsLabel('Delete digit'), findsOneWidget);
  });
}
