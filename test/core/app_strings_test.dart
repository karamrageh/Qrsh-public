import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/localization/app_strings.dart';
import 'package:qrsh/core/localization/app_localizations.dart';

void main() {
  test('English and Arabic catalogues provide all shell labels', () {
    final en = const AppStrings(Locale('en'));
    final ar = const AppStrings(Locale('ar'));

    for (final strings in [en, ar]) {
      expect(strings.home, isNotEmpty);
      expect(strings.money, isNotEmpty);
      expect(strings.quickAdd, isNotEmpty);
      expect(strings.wealth, isNotEmpty);
      expect(strings.journey, isNotEmpty);
      expect(strings.stage1, isNotEmpty);
      expect(strings.stage5, isNotEmpty);
    }

    expect(ar.isArabic, isTrue);
    expect(en.isArabic, isFalse);
    expect(ar.home, 'الرئيسية');
  });

  test('asset and summary labels are localized in both languages', () {
    for (final locale in [const Locale('en'), const Locale('ar')]) {
      final strings = AppStrings(locale);
      final labels = [
        strings.totalAssets,
        strings.assetHoldings,
        strings.archiveAsset,
        strings.unarchiveAsset,
        strings.deleteAsset,
        strings.netWorthHint,
        strings.journeyProgressHint,
      ];
      for (final label in labels) {
        expect(label, isNotEmpty);
        expect(label, isNot(startsWith('totalAssets')));
        expect(label, isNot(startsWith('assetHoldings')));
      }
    }

    final en = const AppStrings(Locale('en'));
    final ar = const AppStrings(Locale('ar'));
    expect(en.totalAssets, 'Total assets');
    expect(ar.totalAssets, isNot(en.totalAssets));
    expect(en.archiveAsset, 'Archive asset');
    expect(ar.archiveAsset, isNot(en.archiveAsset));
  });

  test('delegate supports English and Arabic only', () {
    const delegate = AppLocalizations();
    expect(delegate.isSupported(const Locale('en')), isTrue);
    expect(delegate.isSupported(const Locale('ar')), isTrue);
    expect(delegate.isSupported(const Locale('fr')), isFalse);
  });
}
