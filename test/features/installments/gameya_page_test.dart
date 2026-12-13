import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/installments/presentation/gameya_page.dart';

Widget _app() => MaterialApp(
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    flutter_localizations.GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    AppLocalizations(),
  ],
  home: const GameyaPage(),
);

void main() {
  testWidgets('the seats are priced, and the early one differs from the late', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('gameya-positions')), findsOneWidget);
    // Seat one and the last seat both have a rate, and they are not the same.
    final first = find.byKey(const ValueKey('gameya-rate-1'));
    expect(first, findsOneWidget);
    final texts = tester
        .widgetList<Text>(find.textContaining('%'))
        .map((t) => t.data!)
        .where((d) => d.endsWith('%'))
        .toList();
    expect(texts.length, greaterThanOrEqualTo(2));
    expect(texts.first, isNot(texts.last));
  });

  testWidgets('the screen says an early seat borrows and a late seat lends', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(
      find.textContaining('borrows from the members after it'),
      findsOneWidget,
    );
    expect(find.textContaining('Not a quote'), findsOneWidget);
  });
}
