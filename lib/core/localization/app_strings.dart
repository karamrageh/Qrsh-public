import 'package:material_ui/material_ui.dart';

import '../../features/finance/domain/entities/account.dart';
import '../../features/finance/domain/entities/asset.dart';
import '../../features/finance/domain/entities/money.dart';
import '../../features/finance/domain/entities/transaction.dart';

/// Immutable string catalogue. All user-facing copy lives here.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  String t(String key) {
    final map = isArabic ? _ar : _en;
    return map[key] ?? key;
  }

  String get appName => t('appName');
  String get getStarted => t('getStarted');
  String get onboardingTitle => t('onboardingTitle');
  String get onboardingBody => t('onboardingBody');
  String get onboardingPreview => t('onboardingPreview');
  String get skip => t('skip');
  String get next => t('next');
  String get onboarding1Title => t('onboarding1Title');
  String get onboarding1Body => t('onboarding1Body');
  String get onboarding2Title => t('onboarding2Title');
  String get onboarding2Body => t('onboarding2Body');
  String get onboarding3Title => t('onboarding3Title');
  String get onboarding3Body => t('onboarding3Body');
  String get addFirstAccount => t('addFirstAccount');
  String get home => t('home');
  String get money => t('money');
  String get quickAdd => t('quickAdd');
  String get wealth => t('wealth');
  String get journey => t('journey');

  /// The tab label for the Journey destination. It reads Journey, not
  /// Learn: the destination is the user's progress, not a course.
  String get journeyTab => t('journeyTab');
  String get addTab => t('addTab');
  String get addMoney => t('addMoney');
  String get profile => t('profile');
  String get settings => t('settings');
  String get greeting => t('greeting');
  String get netWorth => t('netWorth');
  String get viewWealth => t('viewWealth');
  String get toolsSection => t('toolsSection');
  String get toolInstallments => t('toolInstallments');
  String get toolGameya => t('toolGameya');
  String get toolCredit => t('toolCredit');
  String get toolInstallmentsHint => t('toolInstallmentsHint');
  String get toolGameyaHint => t('toolGameyaHint');
  String get toolCreditHint => t('toolCreditHint');
  String get periodNoMovements => t('periodNoMovements');
  String get backupTitle => t('backupTitle');
  String get backupIntro => t('backupIntro');
  String get backupAccount => t('backupAccount');
  String get backupSignInBody => t('backupSignInBody');
  String get backupSignIn => t('backupSignIn');
  String get backupSignedIn => t('backupSignedIn');
  String get backupSignOut => t('backupSignOut');
  String get backupCopyTitle => t('backupCopyTitle');
  String get backupCopyNever => t('backupCopyNever');
  String get backupCopyNeverBody => t('backupCopyNeverBody');
  String get backupLast => t('backupLast');
  String get backupNow => t('backupNow');
  String get backupRestore => t('backupRestore');
  String get backupRestoreBody => t('backupRestoreBody');
  String get backupRestoreConfirm => t('backupRestoreConfirm');
  String get backupCancel => t('backupCancel');
  String get backupRestored => t('backupRestored');
  String get backupEncryption => t('backupEncryption');
  String get backupWhatIsIn => t('backupWhatIsIn');
  String get backupWhatIsOut => t('backupWhatIsOut');
  String get backupDone => t('backupDone');
  String get backupFailNotSignedIn => t('backupFailNotSignedIn');
  String get backupFailNeedsSignIn => t('backupFailNeedsSignIn');
  String get backupFailUnreachable => t('backupFailUnreachable');
  String get backupFailUnreadable => t('backupFailUnreadable');
  String get backupFailNoCopy => t('backupFailNoCopy');
  String get backupRetry => t('backupRetry');
  String get backupDetails => t('backupDetails');
  String get soundSection => t('soundSection');
  String get soundTitle => t('soundTitle');
  String get soundSubtitle => t('soundSubtitle');
  String get backupFailNotConfigured => t('backupFailNotConfigured');
  String get backupFailedAt => t('backupFailedAt');
  String get backupStepLoad => t('backupStepLoad');
  String get backupStepSignIn => t('backupStepSignIn');
  String get backupStepWrite => t('backupStepWrite');
  String get backupStepRestore => t('backupStepRestore');
  String get backupFailSignInNetwork => t('backupFailSignInNetwork');
  String get backupFailSignInNotAllowed => t('backupFailSignInNotAllowed');
  String get backupFailSignInRefused => t('backupFailSignInRefused');
  String get backupFailUnknown => t('backupFailUnknown');
  String get backupOpen => t('backupOpen');
  String get creditTitle => t('creditTitle');
  String get creditIntro => t('creditIntro');
  String get creditEmptyTitle => t('creditEmptyTitle');
  String get creditEmptyBody => t('creditEmptyBody');
  String get creditSetLimit => t('creditSetLimit');
  String get creditEditLimit => t('creditEditLimit');
  String get creditAddCard => t('creditAddCard');
  String get creditCardName => t('creditCardName');
  String get creditNameRequired => t('creditNameRequired');
  String get creditLimitField => t('creditLimitField');
  String get creditLimitInvalid => t('creditLimitInvalid');
  String get creditNoLimitSet => t('creditNoLimitSet');
  String get clearLimitAction => t('clearLimitAction');
  String get gameyaYourSeat => t('gameyaYourSeat');
  String get gameyaPot => t('gameyaPot');
  String get gameyaInstallment => t('gameyaInstallment');

  /// The member count is derived from the pot and the instalment, so the
  /// screen states it rather than asking for it.
  String gameyaDerivedMembers(int members) => isArabic
      ? 'عدد الأعضاء: $members، محسوب من المبلغ والقسط.'
      : 'Members: $members, worked out from the pot and the instalment.';

  /// Said when the pot does not divide evenly: the app does not round a member
  /// into existence to make the arithmetic tidy.
  String gameyaUnevenPot(String remainder) => isArabic
      ? 'المبلغ مش بينقسم على القسط بالظبط: فاضل $remainder. الحساب مبني على '
            'عدد صحيح من الأعضاء، والباقي مش عضو زيادة.'
      : 'The pot does not divide evenly by the instalment: $remainder left '
            'over. The figures use whole members, and the remainder is not a '
            'member.';
  String get gameyaSeatCost => t('gameyaSeatCost');
  String get gameyaSeatGain => t('gameyaSeatGain');
  String get gameyaSeatLabel => t('gameyaSeatLabel');
  String get periodEmptyTitle => t('periodEmptyTitle');
  String get periodEmptyBody => t('periodEmptyBody');
  String get netWorthHint => t('netWorthHint');
  String get hidden => t('hidden');
  String get income => t('income');
  String get expenses => t('expenses');
  String get wealthOverview => t('wealthOverview');
  String get upcomingObligations => t('upcomingObligations');
  String get journeyProgress => t('journeyProgress');
  String get journeyProgressHint => t('journeyProgressHint');
  String get recentActivity => t('recentActivity');
  String get viewAll => t('viewAll');
  String get demoData => t('demoData');
  String get demoHint => t('demoHint');
  String get emptyTitle => t('emptyTitle');
  String get emptyBody => t('emptyBody');
  String get nothingRecordedYet => t('nothingRecordedYet');
  String get balanceVisible => t('balanceVisible');
  String get balanceHidden => t('balanceHidden');
  String get language => t('language');

  // -- Front door ------------------------------------------------------------
  String get authAppName => t('authAppName');
  String get authSignInTitle => t('authSignInTitle');
  String get authSignInSubtitle => t('authSignInSubtitle');
  String get authCreateTitle => t('authCreateTitle');
  String get authCreateSubtitle => t('authCreateSubtitle');
  String get authIdentifierLabel => t('authIdentifierLabel');
  String get authIdentifierHint => t('authIdentifierHint');
  String get authPasswordLabel => t('authPasswordLabel');
  String get authPasswordHint => t('authPasswordHint');
  String get authForgotPassword => t('authForgotPassword');
  String get authSignIn => t('authSignIn');
  String get authCreate => t('authCreate');
  String get authOr => t('authOr');
  String get authSignInWithCode => t('authSignInWithCode');
  String get authNoAccount => t('authNoAccount');
  String get authCreateOne => t('authCreateOne');
  String get authHaveAccount => t('authHaveAccount');
  String get authSignInInstead => t('authSignInInstead');
  String get authLegal => t('authLegal');
  String get authShowPassword => t('authShowPassword');
  String get authHidePassword => t('authHidePassword');
  String get authIdentifierInvalid => t('authIdentifierInvalid');
  String get authPasswordRequired => t('authPasswordRequired');
  String get authPasswordTooShort => t('authPasswordTooShort');
  String get authAccountExists => t('authAccountExists');
  String get authUnknownAccount => t('authUnknownAccount');
  String get authWrongPassword => t('authWrongPassword');
  String get authForgotTitle => t('authForgotTitle');
  String get authForgotBody => t('authForgotBody');
  String get authResetLock => t('authResetLock');
  String get authCancel => t('authCancel');
  String get authLockApp => t('authLockApp');
  String get authLockBody => t('authLockBody');
  String get authPasscodeScope => t('authPasscodeScope');
  String get otpTitle => t('otpTitle');
  String get otpSentTo => t('otpSentTo');
  String get otpEnterCode => t('otpEnterCode');
  String get otpResendIn => t('otpResendIn');
  String get otpSecondsSuffix => t('otpSecondsSuffix');
  String get otpResend => t('otpResend');
  String get otpChangeNumber => t('otpChangeNumber');
  String get otpUsePassword => t('otpUsePassword');
  String get otpConfirm => t('otpConfirm');
  String get otpYourCode => t('otpYourCode');
  String get otpDeviceDelivery => t('otpDeviceDelivery');
  String get otpWrongCode => t('otpWrongCode');
  String get otpExpired => t('otpExpired');
  String get otpBack => t('otpBack');
  String get otpCodeField => t('otpCodeField');
  String get theme => t('theme');
  String get system => t('system');
  String get light => t('light');
  String get dark => t('dark');
  String get data => t('data');
  String get useDemoData => t('useDemoData');
  String get demoDataSubtitle => t('demoDataSubtitle');
  String get about => t('about');
  String get version => t('version');
  String get buildCommit => t('buildCommit');
  String get addTitle => t('addTitle');
  String get addSubtitle => t('addSubtitle');
  String get addExpense => t('addExpense');
  String get addIncome => t('addIncome');
  String get addGoal => t('addGoal');
  String get scanQr => t('scanQr');
  String get previewOnly => t('previewOnly');
  String get close => t('close');
  String get add => t('add');
  String get amount => t('amount');
  String get notes => t('notes');
  String get category => t('category');
  String get counterpart => t('counterpart');
  String get noCategories => t('noCategories');
  String get noLiabilityAccounts => t('noLiabilityAccounts');
  String get borrowing => t('borrowing');
  String get repayment => t('repayment');
  String get installmentFee => t('installmentFee');
  String get invalidAmount => t('invalidAmount');
  String get saving => t('saving');
  String get operationFailed => t('operationFailed');
  String get account => t('account');
  String get paidFrom => t('paidFrom');
  String get receivedInto => t('receivedInto');
  String get moneyTitle => t('moneyTitle');
  String get moneySubtitle => t('moneySubtitle');
  String get totalBalance => t('totalBalance');
  String get availableBalance => t('availableBalance');
  String get accounts => t('accounts');
  String get latestTransactions => t('latestTransactions');
  String get search => t('search');
  String get all => t('all');
  String get save => t('save');
  String get delete => t('delete');

  /// What the keypad's backspace key is called for a screen reader.
  String get deleteDigit => t('deleteDigit');
  String get deleteConfirmation => t('deleteConfirmation');
  String get deletePairedConfirmation => t('deletePairedConfirmation');
  String get date => t('date');
  String get edit => t('edit');
  String get wealthTitle => t('wealthTitle');
  String get wealthSubtitle => t('wealthSubtitle');
  String get assets => t('assets');
  String get totalAssets => t('totalAssets');
  String get assetHoldings => t('assetHoldings');
  String get liabilities => t('liabilities');
  String get commitments => t('commitments');
  String get availableAfterCommitments => t('availableAfterCommitments');
  String get trend => t('trend');
  String get periodThisMonth => t('periodThisMonth');
  String get periodLastMonth => t('periodLastMonth');
  String get periodThreeMonths => t('periodThreeMonths');
  String get periodThisYear => t('periodThisYear');
  String get netFlow => t('netFlow');
  String get owedNow => t('owedNow');
  String get commitmentsComing => t('commitmentsComing');
  String get creditAvailable => t('creditAvailable');
  String get creditUsed => t('creditUsed');
  String get creditLimit => t('creditLimit');
  String get creditNotDebt => t('creditNotDebt');
  String get creditUsedHint => t('creditUsedHint');
  String get installmentTitle => t('installmentTitle');
  String get installmentSubtitle => t('installmentSubtitle');
  String get installmentOfferA => t('installmentOfferA');
  String get installmentOfferB => t('installmentOfferB');
  String get principal => t('principal');
  String get termMonths => t('termMonths');
  String get annualRate => t('annualRate');
  String get fee => t('fee');
  String get flatRate => t('flatRate');
  String get decliningRate => t('decliningRate');
  String get installmentAmount => t('installmentAmount');
  String get totalPaid => t('totalPaid');
  String get costAbovePrincipal => t('costAbovePrincipal');
  String get effectiveAnnualRate => t('effectiveAnnualRate');
  String get installmentDisclaimer => t('installmentDisclaimer');
  String get cheaperOffer => t('cheaperOffer');
  String get sameCost => t('sameCost');
  String get gameyaTitle => t('gameyaTitle');
  String get gameyaSubtitle => t('gameyaSubtitle');
  String get gameyaContribution => t('gameyaContribution');
  String get gameyaMembers => t('gameyaMembers');
  String get gameyaFee => t('gameyaFee');
  String get gameyaPosition => t('gameyaPosition');
  String get gameyaBorrowerLender => t('gameyaBorrowerLender');
  String get gameyaNoRate => t('gameyaNoRate');
  String get gameyaDisclaimer => t('gameyaDisclaimer');

  /// "The next instalment: 1,200.00 EGP · 12 January" - the figure the row
  /// needs, in the language the screen is in.
  String nextInstallment(String amount, String date) =>
      isArabic ? 'القسط الجاي: $amount · $date' : 'Next: $amount · $date';

  /// Used of limit, stated as borrowing capacity rather than as a balance.
  String creditUsedOf(String used, String limit) =>
      isArabic ? 'المستخدم $used من $limit' : '$used used of $limit';

  /// "7 of 10 days this month", the stage card's deciding number.
  /// "Last backup: 2026-12-16 · 11,103,599 B".
  String backupLastLine(String when, String size) =>
      isArabic ? 'آخر نسخة: $when · $size' : 'Last backup: $when · $size';

  String daysOfTarget(int done, int target) =>
      isArabic ? '$done من $target' : '$done of $target';

  /// "from 98,000 on 13 November to 103,430 today".
  String journeyFromToAmount(String from, String fromDate, String to) =>
      isArabic
      ? 'من $from في $fromDate إلى $to اليوم'
      : 'from $from on $fromDate to $to today';

  /// "from 47 days recorded".
  String journeyCoverageLine(int days) =>
      isArabic ? 'من $days يوماً مسجّلاً' : 'from $days recorded days';

  /// "Stage 2 of 5".
  String stagePosition(int position, int total) =>
      isArabic ? 'المرحلة $position من $total' : 'Stage $position of $total';

  /// "Next: Financial stability, two months of positive net flow".
  String journeyNextLine(String stage, String criterion) =>
      isArabic ? 'التالي: $stage، $criterion' : 'Next: $stage, $criterion';

  /// "Fill in 12 December".
  String journeyRepairLine(String date) =>
      isArabic ? 'أكمل سجل $date' : 'Fill in $date';

  /// "42 days in a row".
  String journeyStreakLine(int days) =>
      isArabic ? '$days يوماً متصلاً' : '$days days in a row';

  /// "Longest streak 58 days".
  String journeyLongestLine(int days) =>
      isArabic ? 'أطول سلسلة $days يوماً' : 'Longest streak $days days';

  /// "19 days recorded of 31".
  String journeyMonthLine(int done, int total) => isArabic
      ? '$done يوماً مسجّلاً من $total'
      : '$done days recorded of $total';

  /// "Completed stage 1 on 3 December".
  String journeyStageCompletedLine(int stage, String date) => isArabic
      ? 'اكتملت المرحلة $stage في $date'
      : 'Stage $stage completed on $date';

  /// "First account, 1,000.00 EGP on 3 December".
  String milestoneLine(String name, String detail, String date) =>
      isArabic ? '$name، $detail في $date' : '$name, $detail on $date';

  String verdictCheaper(String offer, String points, String saving) => isArabic
      ? '$offer أرخص بـ $points نقطة في الفايدة الفعلية، وتوفر $saving على المدى.'
      : '$offer is $points points cheaper on the effective rate, saving $saving over the term.';
  String get periodCaption => t('periodCaption');
  String get trendRange30 => t('trendRange30');
  String get trendRange90 => t('trendRange90');
  String get trendRangeYear => t('trendRangeYear');
  String get trendRangeAll => t('trendRangeAll');
  String get trendNoReadings => t('trendNoReadings');
  String get trendOneReading => t('trendOneReading');
  String trendCaption(int readings, int days) => isArabic
      ? 'الخط مبني على $readings قراءات على مدى $days يوماً'
      : 'Built from $readings readings across $days days';
  String trendSince(String change, String date) =>
      isArabic ? '$change من $date' : '$change since $date';
  String get trendNeedsHistory => t('trendNeedsHistory');
  String get commitmentsHint => t('commitmentsHint');
  String get addCommitment => t('addCommitment');
  String get commitmentLabel => t('commitmentLabel');
  String get commitmentAmount => t('commitmentAmount');
  String get commitmentDue => t('commitmentDue');
  String get commitmentNoDate => t('commitmentNoDate');
  String get commitmentRecurring => t('commitmentRecurring');
  String get commitmentDelete => t('commitmentDelete');
  String get noLiabilities => t('noLiabilities');
  String get noLiabilitiesBody => t('noLiabilitiesBody');
  String get goals => t('goals');
  String get addAsset => t('addAsset');
  String get editAsset => t('editAsset');
  String get archiveAsset => t('archiveAsset');
  String get unarchiveAsset => t('unarchiveAsset');
  String get deleteAsset => t('deleteAsset');
  String get assetName => t('assetName');
  String get assetType => t('assetType');
  String get assetQuantity => t('assetQuantity');
  String get assetUnit => t('assetUnit');
  String get purchaseCost => t('purchaseCost');
  String get purchaseDate => t('purchaseDate');
  String get currentValue => t('currentValue');
  String get lastUpdated => t('lastUpdated');
  String get thisWeek => t('thisWeek');
  String get xpThisWeek => t('xpThisWeek');
  String get movementsThisWeek => t('movementsThisWeek');
  String get recordValuation => t('recordValuation');
  String get growthTitle => t('growthTitle');
  String get growthPutIn => t('growthPutIn');
  String get growthWorthNow => t('growthWorthNow');
  String get growthGrowing => t('growthGrowing');
  String get growthDown => t('growthDown');
  String get growthFlat => t('growthFlat');
  String get growthNoBasis => t('growthNoBasis');
  String get changeThisMonth => t('changeThisMonth');
  String get noMonthHistory => t('noMonthHistory');
  String get recordContribution => t('recordContribution');
  String get contributionSaved => t('contributionSaved');
  String get valuationDate => t('valuationDate');
  String get valuationValue => t('valuationValue');
  String get assetValuations => t('assetValuations');
  String get latestValuation => t('latestValuation');
  String get noAssets => t('noAssets');
  String get noValuations => t('noValuations');
  String get assetNameRequired => t('assetNameRequired');
  String get assetUnitRequired => t('assetUnitRequired');
  String get invalidAssetQuantity => t('invalidAssetQuantity');
  String get invalidPurchaseCost => t('invalidPurchaseCost');
  String get invalidValuationValue => t('invalidValuationValue');
  String get assetCreated => t('assetCreated');
  String get assetUpdated => t('assetUpdated');
  String get valuationSaved => t('valuationSaved');
  String get assetArchived => t('assetArchived');
  String get assetUnarchived => t('assetUnarchived');
  String get assetDeleted => t('assetDeleted');
  String get deleteAssetConfirmation => t('deleteAssetConfirmation');
  String get assetDeleteWarning => t('assetDeleteWarning');
  String get archivedAssets => t('archivedAssets');
  String get assetTypeGold => t('assetTypeGold');
  String get assetTypeProperty => t('assetTypeProperty');
  String get assetTypeVehicle => t('assetTypeVehicle');
  String get assetTypeInvestment => t('assetTypeInvestment');
  String get assetTypeOther => t('assetTypeOther');
  String get journeyTitle => t('journeyTitle');
  String get journeySubtitle => t('journeySubtitle');
  String get level => t('level');
  String get totalXp => t('totalXp');
  String get achievements => t('achievements');
  String get unlocked => t('unlocked');
  String get locked => t('locked');
  String get journeyEmpty => t('journeyEmpty');
  String get xpHistory => t('xpHistory');
  String get maxLevel => t('maxLevel');

  /// Localized "Level N" label.
  String levelLabel(int level) => isArabic ? 'المستوى $level' : 'Level $level';

  /// Localized XP progress label, e.g. "40 / 100 XP".
  String xpProgress(int intoLevel, int span) => '$intoLevel / $span XP';

  /// Localized remaining-XP label.
  String xpRemaining(int remaining) => isArabic
      ? 'متبقٍ $remaining نقطة للمستوى التالي'
      : '$remaining XP to next level';

  /// Localized achievement title.
  String achievementTitle(String id) => switch (id) {
    'account_opened' => isArabic ? 'أول حساب' : 'First account',
    'income_started' => isArabic ? 'أول دخل' : 'First income',
    'expense_tracked' => isArabic ? 'أول مصروف' : 'First expense',
    'transfer_made' => isArabic ? 'أول تحويل' : 'First transfer',
    'borrowing_tracked' => isArabic ? 'أول اقتراض' : 'First borrowing',
    'repayment_made' => isArabic ? 'أول سداد' : 'First repayment',
    'asset_added' => isArabic ? 'أول أصل' : 'First asset',
    'asset_valued' => isArabic ? 'أول تقييم' : 'First valuation',
    _ => id,
  };

  /// Localized XP event source label.
  String xpSourceLabel(String eventKey) => switch (eventKey) {
    'first_account' => isArabic ? 'إنشاء أول حساب' : 'First account created',
    'first_income' => isArabic ? 'تسجيل أول دخل' : 'First income recorded',
    'first_expense' => isArabic ? 'تسجيل أول مصروف' : 'First expense recorded',
    'first_transfer' => isArabic ? 'أول تحويل' : 'First transfer',
    'first_borrowing' => isArabic ? 'أول اقتراض' : 'First borrowing',
    'first_repayment' => isArabic ? 'أول سداد' : 'First repayment',
    'first_asset' => isArabic ? 'إضافة أول أصل' : 'First asset added',
    'first_asset_valuation' =>
      isArabic ? 'أول تقييم أصل' : 'First asset valuation',
    _ => eventKey,
  };

  String get journeySinceFirst => t('journeySinceFirst');
  String get journeyFirstNotRecorded => t('journeyFirstNotRecorded');
  String get journeyFirstOnly => t('journeyFirstOnly');
  String get journeyRecordFirstAccount => t('journeyRecordFirstAccount');
  String get journeyRose => t('journeyRose');
  String get journeyFell => t('journeyFell');
  String get journeyFromTo => t('journeyFromTo');
  String get journeyCoverage => t('journeyCoverage');
  String get journeyStageOf => t('journeyStageOf');
  String get journeyNext => t('journeyNext');
  String get journeyStageDone => t('journeyStageDone');
  String get journeyStageCurrent => t('journeyStageCurrent');
  String get journeyStageNext => t('journeyStageNext');
  String get journeyStreak => t('journeyStreak');
  String get journeyStreakNone => t('journeyStreakNone');
  String get journeyStreakNoneHint => t('journeyStreakNoneHint');
  String get journeyLongest => t('journeyLongest');
  String get journeyThisWeek => t('journeyThisWeek');
  String get journeyRepair => t('journeyRepair');
  String get journeyStreakRestarted => t('journeyStreakRestarted');
  String get journeyMonthView => t('journeyMonthView');
  String get journeyMilestones => t('journeyMilestones');
  String get journeyNextMilestone => t('journeyNextMilestone');
  String get journeyNoMilestones => t('journeyNoMilestones');
  String get journeyDaysRecorded => t('journeyDaysRecorded');
  String get stage1Criterion => t('stage1Criterion');
  String get stage2Criterion => t('stage2Criterion');
  String get stage3Criterion => t('stage3Criterion');
  String get stage4Criterion => t('stage4Criterion');
  String get stage5Criterion => t('stage5Criterion');
  String get milestoneFirstAccount => t('milestoneFirstAccount');
  String get milestoneFirstIncome => t('milestoneFirstIncome');
  String get milestoneFirstExpense => t('milestoneFirstExpense');
  String get milestoneFirstTransfer => t('milestoneFirstTransfer');
  String get milestoneFirstBorrowing => t('milestoneFirstBorrowing');
  String get milestoneFirstRepayment => t('milestoneFirstRepayment');
  String get milestoneFirstAsset => t('milestoneFirstAsset');
  String get milestoneFirstValuation => t('milestoneFirstValuation');
  String get stage1 => t('stage1');
  String get stage2 => t('stage2');
  String get stage3 => t('stage3');
  String get stage4 => t('stage4');
  String get stage5 => t('stage5');
  String get currentStage => t('currentStage');
  String get profileTitle => t('profileTitle');
  String get profileSubtitle => t('profileSubtitle');
  String get memberSince => t('memberSince');
  String get settingsTitle => t('settingsTitle');
  String get settingsSubtitle => t('settingsSubtitle');
  String get appearance => t('appearance');
  String get languageAndRegion => t('languageAndRegion');
  String get previewMode => t('previewMode');
  String get noObligations => t('noObligations');
  String get noActivity => t('noActivity');
  String get noAccounts => t('noAccounts');
  String get cash => t('cash');
  String get savings => t('savings');
  String get investments => t('investments');
  String get rent => t('rent');
  String get internet => t('internet');
  String get salary => t('salary');
  String get groceries => t('groceries');
  String get transferToSavings => t('transferToSavings');
  String get everydayAccount => t('everydayAccount');
  String get savingsVault => t('savingsVault');
  String get liquidAssets => t('liquidAssets');
  String get longTermAssets => t('longTermAssets');
  String get shortTermCommitments => t('shortTermCommitments');
  String get emergencyFund => t('emergencyFund');
  String get newLaptop => t('newLaptop');
  String get previewGoal => t('previewGoal');
  String get transfer => t('transfer');
  String get date01Dec => t('date01Dec');
  String get date05Dec => t('date05Dec');
  String get date24Nov => t('date24Nov');
  String get date23Nov => t('date23Nov');
  String get date22Nov => t('date22Nov');
  String get currency => t('currency');
  String get english => t('english');
  String get arabic => t('arabic');
  String get createAccount => t('createAccount');
  String get accountName => t('accountName');
  String get accountType => t('accountType');
  String get openingBalance => t('openingBalance');
  String get accountNameRequired => t('accountNameRequired');
  String get invalidOpeningBalance => t('invalidOpeningBalance');
  String get accountTypeBank => t('accountTypeBank');
  String get accountTypeWallet => t('accountTypeWallet');
  String get accountTypeLiability => t('accountTypeLiability');
  String get accountTypeCustom => t('accountTypeCustom');
  String get accountCreated => t('accountCreated');
  String get editAccount => t('editAccount');
  String get archiveAccount => t('archiveAccount');
  String get unarchiveAccount => t('unarchiveAccount');
  String get deleteAccount => t('deleteAccount');
  String get archivedAccounts => t('archivedAccounts');
  String get accountUpdated => t('accountUpdated');
  String get accountArchived => t('accountArchived');
  String get accountUnarchived => t('accountUnarchived');
  String get accountDeleted => t('accountDeleted');
  String get accountDeleteBlockedTitle => t('accountDeleteBlockedTitle');
  String get archiveInstead => t('archiveInstead');
  String get deleteAccountConfirmation => t('deleteAccountConfirmation');

  /// Explanation shown when permanent deletion is unsafe because ledger rows
  /// reference the account.
  String accountDeleteBlockedBody(int count) => isArabic
      ? 'هذا الحساب مرتبط بـ $count معاملة. لا يمكن حذفه نهائياً حفاظاً على '
            'السجل المالي. هل تريد أرشفته بدلاً من ذلك؟'
      : 'This account is referenced by $count transaction(s). It cannot be '
            'permanently deleted without losing financial history. Archive it '
            'instead?';
  String get selectAccountRequired => t('selectAccountRequired');
  String get selectCategoryRequired => t('selectCategoryRequired');
  String get noCategoriesToRecord => t('noCategoriesToRecord');
  String get accountNoLongerExists => t('accountNoLongerExists');
  String get selectCounterpartRequired => t('selectCounterpartRequired');
  String get differentCounterpartRequired => t('differentCounterpartRequired');
  String get catIncome => t('catIncome');
  String get catExpense => t('catExpense');
  String get catTransfer => t('catTransfer');
  String get catFee => t('catFee');

  /// Localizes seeded category identifiers while preserving custom names.
  String localizedCategoryName(String id, String rawName) => switch (id) {
    'cat-income' => catIncome,
    'cat-expense' => catExpense,
    'cat-transfer' => catTransfer,
    'cat-fee' => catFee,
    _ => rawName,
  };

  /// Localizes a [TransactionType] label for display.
  String transactionTypeLabel(TransactionType type) => switch (type) {
    TransactionType.income => income,
    TransactionType.expense => expenses,
    TransactionType.transfer => transfer,
    TransactionType.borrowing => borrowing,
    TransactionType.repayment => repayment,
    TransactionType.fee => fee,
  };

  /// Localizes an [AccountType] label for account creation and display.
  String accountTypeLabel(AccountType type) => switch (type) {
    AccountType.cash => cash,
    AccountType.bank => accountTypeBank,
    AccountType.wallet => accountTypeWallet,
    AccountType.savings => savings,
    AccountType.custom => accountTypeCustom,
    AccountType.liability => accountTypeLiability,
  };

  /// Localizes an [AssetType] label for asset management.
  String assetTypeLabel(AssetType type) => switch (type) {
    AssetType.gold => assetTypeGold,
    AssetType.property => assetTypeProperty,
    AssetType.vehicle => assetTypeVehicle,
    AssetType.investment => assetTypeInvestment,
    AssetType.other => assetTypeOther,
  };

  /// Resolves the localized currency symbol for [value].
  String currencySymbol(Currency value) =>
      value == Currency.egp ? currency : value.code;
}

const Map<String, String> _en = {
  'authAppName': 'Qrsh',
  'authSignInTitle': 'Welcome back',
  'authSignInSubtitle': 'Sign in to pick up where you left off.',
  'authCreateTitle': 'Create your account',
  'authCreateSubtitle': 'It stays on this phone. Nothing is sent anywhere.',
  'authIdentifierLabel': 'Email or phone number',
  'authIdentifierHint': 'you@example.com',
  'authPasswordLabel': 'Password',
  'authPasswordHint': 'At least 8 characters',
  'authForgotPassword': 'Forgot your password?',
  'authSignIn': 'Sign in',
  'authCreate': 'Create account',
  'authOr': 'or',
  'authSignInWithCode': 'Sign in with a code on your phone',
  'authNoAccount': 'No account yet?',
  'authCreateOne': 'Create one',
  'authHaveAccount': 'Already have an account?',
  'authSignInInstead': 'Sign in',
  'authLegal': 'By continuing you agree to the terms and the privacy policy.',
  'authShowPassword': 'Show password',
  'authHidePassword': 'Hide password',
  'authIdentifierInvalid': 'Enter an email address or a phone number.',
  'authPasswordRequired': 'Enter your password.',
  'authPasswordTooShort': 'Use at least 8 characters.',
  'authAccountExists': 'This device already has an account.',
  'authUnknownAccount':
      'No account on this device for that email or phone number.',
  'authWrongPassword': 'That password does not match the one on this device.',
  'authForgotTitle': 'There is no server to reset it',
  'authForgotBody':
      'The password is checked on this phone only, so nothing can send you a '
      'reset link. You can remove the lock from this phone; your records stay.',
  'authResetLock': 'Remove the lock',
  'authCancel': 'Cancel',
  'authLockApp': 'Lock the app',
  'authLockBody':
      'The passcode is checked on this phone. Your records stay on it.',
  'authPasscodeScope':
      'The passcode locks the app. It does not encrypt the file on this phone.',
  'otpTitle': 'Sign in with a code',
  'otpSentTo': 'Sent to',
  'otpEnterCode': 'Enter the 4-digit code',
  'otpResendIn': 'Resend in',
  'otpSecondsSuffix': 's',
  'otpResend': 'Resend the code',
  'otpChangeNumber': 'Change number',
  'otpUsePassword': 'Sign in with your password instead',
  'otpConfirm': 'Confirm',
  'otpYourCode': 'Your code',
  'otpDeviceDelivery':
      'This build has no SMS service. The code is made on this phone and shown '
      'here, so the screen works today and turns into a real texted code when '
      'the account service is connected.',
  'otpWrongCode': 'That code is not right.',
  'otpExpired': 'That code has expired. Request a new one.',
  'otpBack': 'Back',
  'otpCodeField': 'Sign-in code',
  'appName': 'QRSH',
  'getStarted': 'Get started',
  'onboardingTitle': 'Your money, made clear',
  'onboardingBody': 'A calm place to understand your finances, track progress and act with confidence.',
  'onboardingPreview': 'Preview experience · no account required',
  'skip': 'Skip',
  'next': 'Next',
  'onboarding1Title': 'One number you can trust',
  'onboarding1Body':
      'Net worth is what you own minus what you owe. Rent and bills are not '
      'debts, so they never quietly shrink it.',
  'onboarding2Title': 'Everything in one place',
  'onboarding2Body':
      'Cash, savings and what you own sit together, and every figure says '
      'which part of the picture it belongs to.',
  'onboarding3Title': 'Start with what you have',
  'onboarding3Body':
      'Add one account and the picture starts. Nothing is sent anywhere, and '
      'no account or phone number is needed.',
  'addFirstAccount': 'Add my first account',
  'home': 'Home',
  'money': 'Money',
  'quickAdd': 'Quick Add',
  'wealth': 'Wealth',
  'journey': 'Journey',
  'journeyTab': 'Journey',
  'addTab': 'Add',
  'addMoney': 'Add money',
  'profile': 'Profile',
  'settings': 'Settings',
  'greeting': 'Good morning',
  'netWorth': 'Net worth',
  'viewWealth': 'View wealth',
  'toolsSection': 'Tools',
  'toolInstallments': 'Instalments',
  'toolGameya': "Gam'eya",
  'toolCredit': 'Credit limit',
  'toolInstallmentsHint':
      'Work out what an instalment really costs before you take it.',
  'toolGameyaHint': "See what your seat in a gam'eya costs.",
  'toolCreditHint': 'Set your card limit to see what is used and available.',
  'periodNoMovements': 'No movements in this period. Record income or an expense and it shows up here.',
  'creditTitle': 'Credit limit',
  'backupTitle': 'Backup',
  'backupIntro':
      'Your ledger is kept in your own Google account, so a new phone signed in '
      'to the same account gets it back.',
  'backupAccount': 'Account',
  'backupSignInBody':
      'Sign in with Google and the copy goes into a folder only this app can '
      'open. It does not appear in your Drive and no other app can read it.',
  'backupSignIn': 'Sign in with Google',
  'backupSignedIn': 'Signed in as',
  'backupSignOut': 'Sign out on this phone',
  'backupCopyTitle': 'The copy',
  'backupCopyNever': 'No copy in your account yet',
  'backupCopyNeverBody':
      'The ledger is on this phone only. One copy in your account and it stops '
      'being the only one.',
  'backupLast': 'Last copy',
  'backupNow': 'Back up now',
  'backupRestore': 'Restore from my account',
  'backupRestoreBody':
      'This replaces everything on this phone with the copy in your account.',
  'backupRestoreConfirm': 'Replace and restore',
  'backupCancel': 'Cancel',
  'backupRestored': 'Restored. Reopen the app to see it.',
  'backupEncryption':
      'The copy is encrypted, and its key is kept with it in your account. So '
      'whoever can get into your Google account can open it: your account is '
      'what protects it, not a password you have to remember.',
  'backupWhatIsIn':
      'In the copy: accounts, movements, assets, commitments, readings and '
      'milestone events.',
  'backupWhatIsOut': 'Not in it: demonstration data and app settings.',
  'backupDone': 'Copy written to your account',
  'backupFailNotSignedIn': 'Sign in first and the copy has somewhere to go.',
  'backupFailNeedsSignIn': 'Your account needs you to sign in again.',
  'backupFailUnreachable':
      'Your account could not be reached. Check the connection and try again.',
  'backupFailUnreadable': 'That copy will not open.',
  'backupFailNoCopy': 'There is no copy in your account yet.',
  'backupRetry': 'Try again',
  'backupDetails': 'Details',
  'soundSection': 'Sound',
  'soundTitle': 'Sounds for what happened',
  'soundSubtitle':
      'A short tone when a transaction is recorded, a transfer completes, a '
      'goal is reached or a stage is completed. Nothing else makes a sound, and '
      'the phone\'s silent mode silences these too.',
  'backupFailNotConfigured':
      'This build is missing its Google sign-in configuration, so signing in '
      'cannot work. That is a build problem, not something you did.',
  'backupFailedAt': 'Failed while:',
  'backupStepLoad': 'loading the status',
  'backupStepSignIn': 'signing in',
  'backupStepWrite': 'writing the copy',
  'backupStepRestore': 'restoring',
  'backupFailSignInNetwork':
      'No connection to Google. Check the network and sign in again.',
  'backupFailSignInNotAllowed':
      'Google refused this account: it is not on the app\'s test list yet. Add '
      'it as a test user, then sign in again.',
  'backupFailSignInRefused':
      'Google did not sign you in. Try again, and pick the same account.',
  'backupFailUnknown': 'Something unexpected went wrong. Try again.',
  'backupOpen': 'Backup',

  'creditIntro':
      'A limit is not money. It is the most you could borrow, and what is '
      'already used is what you owe.',
  'creditEmptyTitle': 'No limit set on any card',
  'creditEmptyBody':
      'Set a limit on your card and this screen shows what is used, what is '
      'left, and what it would cost you.',
  'creditSetLimit': 'Set limit',
  'creditEditLimit': 'Edit limit',
  'creditAddCard': 'Add a card',
  'journeySinceFirst': 'Since the first record',
  'journeyFirstNotRecorded': 'Your first reading is not recorded yet',
  'journeyFirstOnly': 'This is your first reading',
  'journeyRecordFirstAccount': 'Record your first account',
  'journeyRose': 'up',
  'journeyFell': 'down',
  'journeyFromTo': 'From',
  'journeyCoverage': 'Coverage',
  'journeyStageOf': 'Stage',
  'journeyNext': 'Next',
  'journeyStageDone': 'Completed',
  'journeyStageCurrent': 'Current',
  'journeyStageNext': 'Next',
  'journeyStreak': 'Days in a row',
  'journeyStreakNone': 'The run has not started',
  'journeyStreakNoneHint': 'The first day you record starts it.',
  'journeyLongest': 'Longest run',
  'journeyThisWeek': 'This week',
  'journeyRepair': 'Fill in',
  'journeyStreakRestarted': 'A new run started today',
  'journeyMonthView': 'This month',
  'journeyMilestones': 'Milestones',
  'journeyNextMilestone': 'Next',
  'journeyNoMilestones': 'Nothing recorded yet',
  'journeyDaysRecorded': 'days recorded',
  'stage1Criterion': 'one account and one transaction',
  'stage2Criterion': '10 days with an entry in one month',
  'stage3Criterion': 'two months in a row with no negative net flow',
  'stage4Criterion': 'two months in a row where net worth rose',
  'stage5Criterion': 'six months of your expenses',
  'milestoneFirstAccount': 'First account',
  'milestoneFirstIncome': 'First income',
  'milestoneFirstExpense': 'First expense',
  'milestoneFirstTransfer': 'First transfer',
  'milestoneFirstBorrowing': 'First borrowing',
  'milestoneFirstRepayment': 'First repayment',
  'milestoneFirstAsset': 'First asset',
  'milestoneFirstValuation': 'First valuation',

  'creditCardName': 'Card name',
  'creditNameRequired': 'Give the card a name.',
  'creditLimitField': 'Limit',
  'creditLimitInvalid': 'Enter a limit above zero, or leave it empty.',
  'creditNoLimitSet': 'No limit set',
  'clearLimitAction': 'Clear limit',
  'gameyaYourSeat': 'Your seat',
  'gameyaPot': 'Pot total',
  'gameyaInstallment': 'Monthly instalment',
  'gameyaSeatCost': 'What that seat costs you a year.',
  'gameyaSeatGain': 'What that seat earns you a year.',
  'gameyaSeatLabel': 'Seat',

  'periodEmptyTitle': 'No movements in this period',
  'periodEmptyBody': 'Record any income or expense and it shows up here, with the net counted from what you recorded.',
  'netWorthHint': 'Your net worth updates as you add accounts and assets.',
  'hidden': '••••••',
  'income': 'Income',
  'expenses': 'Expenses',
  'wealthOverview': 'Wealth overview',
  'upcomingObligations': 'Upcoming obligations',
  'journeyProgress': 'Financial journey',
  'journeyProgressHint': 'Keep recording activity to advance your journey.',
  'recentActivity': 'Recent activity',
  'viewAll': 'View all',
  'demoData': 'Demonstration data',
  'demoHint': 'Sample values for UI preview only',
  'emptyTitle': 'Nothing here yet',
  'emptyBody': 'Add your first record and it will appear here.',
  'nothingRecordedYet': 'Nothing recorded yet',
  'balanceVisible': 'Hide balances',
  'balanceHidden': 'Show balances',
  'language': 'Language',
  'theme': 'Theme',
  'system': 'System',
  'light': 'Light',
  'dark': 'Dark',
  'data': 'Data',
  'useDemoData': 'Use demonstration data',
  'demoDataSubtitle': 'Shows sample values instead of an empty state',
  'about': 'About',
  'version': 'Version',
  'buildCommit': 'Build commit',
  'addTitle': 'Quick Add',
  'addSubtitle': 'Choose an action to preview',
  'addExpense': 'Add expense',
  'addIncome': 'Add income',
  'addGoal': 'Add goal',
  'scanQr': 'Scan QR',
  'previewOnly': 'UI preview only — no financial action was performed.',
  'close': 'Close',
  'add': 'Add',
  'amount': 'Amount',
  'notes': 'Notes',
  'category': 'Category',
  'counterpart': 'Counterpart account',
  'noCategories': 'No categories yet',
  'noLiabilityAccounts': 'No liability accounts yet. Add one to record a debt.',
  'borrowing': 'Borrowing',
  'repayment': 'Repayment',
  'fee': 'Fee',
  'invalidAmount': 'Enter a valid positive amount',
  'saving': 'Saving…',
  'operationFailed': 'Operation failed, please try again',
  'account': 'Account',
  'paidFrom': 'Paid from',
  'receivedInto': 'Received into',
  'moneyTitle': 'Money',
  'moneySubtitle': 'Cash flow at a glance',
  'totalBalance': 'Total balance',
  'availableBalance': 'Available balance',
  'accounts': 'Accounts',
  'latestTransactions': 'Latest activity',
  'search': 'Search',
  'all': 'All',
  'save': 'Save',
  'delete': 'Delete',
  'deleteDigit': 'Delete digit',
  'deleteConfirmation': 'Delete this transaction?',
  'deletePairedConfirmation':
      'This transaction is one side of a paired operation. Deleting it will '
      'remove the complete operation (both sides). Continue?',
  'date': 'Date',
  'edit': 'Edit',
  'wealthTitle': 'Wealth',
  'wealthSubtitle': 'Assets and commitments',
  'assets': 'Assets',
  'totalAssets': 'Total assets',
  'assetHoldings': 'Asset holdings',
  'liabilities': 'Liabilities',
  'commitments': 'Commitments',
  'availableAfterCommitments': 'Available after commitments',
  'trend': 'Trend',
  'periodThisMonth': 'This month',
  'periodLastMonth': 'Last month',
  'periodThreeMonths': '3 months',
  'periodThisYear': 'This year',
  'netFlow': 'Net',
  'owedNow': 'Owed now',
  'commitmentsComing': 'Commitments coming',
  'creditAvailable': 'Available credit',
  'creditUsed': 'Used',
  'creditLimit': 'Limit',
  'creditNotDebt': 'Not a debt until you use it.',
  'creditUsedHint': 'What you owe on this account.',
  'installmentTitle': 'Compare installments',
  'installmentSubtitle': 'Two offers, compared on what they really cost.',
  'installmentOfferA': 'Offer A',
  'installmentOfferB': 'Offer B',
  'principal': 'Amount',
  'termMonths': 'Months',
  'annualRate': 'Rate %',
  'installmentFee': 'Fees',
  'flatRate': 'Flat',
  'decliningRate': 'Declining',
  'installmentAmount': 'Installment',
  'totalPaid': 'Total paid',
  'costAbovePrincipal': 'Cost above the amount',
  'effectiveAnnualRate': 'Effective annual rate',
  'installmentDisclaimer': 'Calculated from what you entered. Not a quote, and it cannot include fees you have not entered.',
  'cheaperOffer': 'cheaper on the effective rate',
  'sameCost': 'Both cost about the same a year.',
  'gameyaTitle': "Gam'eya",
  'gameyaSubtitle': 'What each seat in the cycle actually costs.',
  'gameyaContribution': 'Contribution per round',
  'gameyaMembers': 'Members',
  'gameyaFee': 'Administrative fee',
  'gameyaPosition': 'Seat',
  'gameyaBorrowerLender': 'An early seat borrows from the members after it; a late seat lends to the members before it. The numbers decide which is dearer.',
  'gameyaNoRate': 'No single annual rate describes this seat.',
  'gameyaDisclaimer': 'Calculated from what you entered, including when the fee is collected. Not a quote.',

  'periodCaption': 'Counted from the movements recorded in this span.',
  'trendRange30': '30 days',
  'trendRange90': '90 days',
  'trendRangeYear': 'A year',
  'trendRangeAll': 'All',
  'trendNoReadings': 'Nothing was recorded in this span.',
  'trendOneReading': 'One reading so far. A line needs two.',
  'trendNeedsHistory':
      'Your line starts once there are a few days to draw. Nothing here is '
      'estimated.',
  'commitmentsHint': 'Upcoming bills. Never subtracted from net worth.',
  'addCommitment': 'Add a commitment',
  'commitmentLabel': 'What is it?',
  'commitmentAmount': 'Amount',
  'commitmentDue': 'Due date',
  'commitmentNoDate': 'No date set',
  'commitmentRecurring': 'Repeats monthly',
  'commitmentDelete': 'Delete commitment',

  'noLiabilities': 'Nothing owed',
  'noLiabilitiesBody':
      'No debts recorded. Rent and bills are commitments, not liabilities, '
      'so they never reduce what you own.',
  'goals': 'Goals',
  'addAsset': 'Add asset',
  'editAsset': 'Edit asset',
  'archiveAsset': 'Archive asset',
  'unarchiveAsset': 'Restore asset',
  'deleteAsset': 'Delete asset',
  'assetName': 'Asset name',
  'assetType': 'Asset type',
  'assetQuantity': 'Quantity',
  'assetUnit': 'Unit',
  'purchaseCost': 'Purchase cost',
  'purchaseDate': 'Purchase date',
  'currentValue': 'Current value',
  'lastUpdated': 'Last updated',
  'thisWeek': 'This week',
  'xpThisWeek': 'XP earned',
  'movementsThisWeek': 'Movements recorded',
  'recordValuation': 'Record valuation',
  'growthTitle': 'Growth',
  'growthPutIn': 'You put in',
  'growthWorthNow': 'Worth now',
  'growthGrowing': 'Growing',
  'growthDown': 'Down',
  'growthFlat': 'No change',
  'changeThisMonth': 'Change this month',
  'noMonthHistory': 'Not enough history yet to show a month\'s change. This appears once a reading from about a month ago exists.',
  'growthNoBasis': 'No valuation recorded yet, so there is nothing to compare. Record what it is worth now and this will show which way it has gone.',
  'recordContribution': 'Record contribution',
  'contributionSaved': 'Contribution recorded',
  'valuationDate': 'Valuation date',
  'valuationValue': 'Market value',
  'assetValuations': 'Valuation history',
  'latestValuation': 'Latest valuation',
  'noAssets': 'No assets yet',
  'noValuations': 'No valuations recorded yet',
  'assetNameRequired': 'Enter an asset name',
  'assetUnitRequired': 'Enter a unit',
  'invalidAssetQuantity': 'Enter a valid positive quantity (up to 4 decimals)',
  'invalidPurchaseCost': 'Enter zero or a valid positive purchase cost',
  'invalidValuationValue': 'Enter zero or a valid positive market value',
  'assetCreated': 'Asset added',
  'assetUpdated': 'Asset updated',
  'valuationSaved': 'Valuation saved',
  'assetArchived': 'Asset archived',
  'assetUnarchived': 'Asset restored',
  'assetDeleted': 'Asset deleted',
  'deleteAssetConfirmation': 'Delete this asset?',
  'assetDeleteWarning':
      'This removes the asset and its valuation history. Financial '
      'transactions and accounts are not affected.',
  'archivedAssets': 'Archived assets',
  'assetTypeGold': 'Gold',
  'assetTypeProperty': 'Property',
  'assetTypeVehicle': 'Vehicle',
  'assetTypeInvestment': 'Investment',
  'assetTypeOther': 'Other',
  'journeyTitle': 'Financial journey',
  'journeySubtitle': 'Five stages, one path',
  'level': 'Level',
  'totalXp': 'Total XP',
  'achievements': 'Achievements',
  'unlocked': 'Unlocked',
  'locked': 'Locked',
  'journeyEmpty':
      'Record your first account, income, expense, transfer or asset to '
      'start earning XP. Progress is awarded once per milestone.',
  'xpHistory': 'XP activity',
  'maxLevel': 'Maximum level reached',
  'stage1': 'Financial Awareness',
  'stage2': 'Financial Control',
  'stage3': 'Financial Stability',
  'stage4': 'Wealth Growth',
  'stage5': 'Financial Independence',
  'currentStage': 'Preview stage',
  'profileTitle': 'Profile',
  'profileSubtitle': 'Your QRSH identity',
  'memberSince': 'Preview member since 2026',
  'settingsTitle': 'Settings',
  'settingsSubtitle': 'Make QRSH yours',
  'appearance': 'Appearance',
  'languageAndRegion': 'Language and region',
  'previewMode': 'Preview mode',
  'noObligations': 'No upcoming obligations',
  'noActivity': 'No recent activity',
  'noAccounts': 'No accounts yet',
  'cash': 'Cash',
  'savings': 'Savings',
  'investments': 'Investments',
  'rent': 'Rent',
  'internet': 'Internet',
  'salary': 'Salary',
  'groceries': 'Groceries',
  'transferToSavings': 'Transfer to savings',
  'everydayAccount': 'Everyday account',
  'savingsVault': 'Savings vault',
  'liquidAssets': 'Liquid assets',
  'longTermAssets': 'Long-term assets',
  'shortTermCommitments': 'Short-term commitments',
  'emergencyFund': 'Emergency fund',
  'newLaptop': 'New laptop',
  'previewGoal': 'Preview goal',
  'transfer': 'Transfer',
  'date01Dec': '01 Dec',
  'date05Dec': '05 Dec',
  'date24Nov': '24 Nov',
  'date23Nov': '23 Nov',
  'date22Nov': '22 Nov',
  'currency': 'EGP',
  'english': 'English',
  'arabic': 'العربية',
  'createAccount': 'Create account',
  'accountName': 'Account name',
  'accountType': 'Account type',
  'openingBalance': 'Opening balance',
  'accountNameRequired': 'Enter an account name',
  'invalidOpeningBalance': 'Enter zero or a valid positive balance',
  'accountTypeBank': 'Bank',
  'accountTypeWallet': 'Wallet',
  'accountTypeLiability': 'Liability / Debt',
  'accountTypeCustom': 'Other',
  'accountCreated': 'Account created',
  'editAccount': 'Edit account',
  'archiveAccount': 'Archive account',
  'unarchiveAccount': 'Unarchive account',
  'deleteAccount': 'Delete account',
  'archivedAccounts': 'Archived accounts',
  'accountUpdated': 'Account updated',
  'accountArchived': 'Account archived',
  'accountUnarchived': 'Account restored',
  'accountDeleted': 'Account deleted',
  'accountDeleteBlockedTitle': 'Archive required',
  'archiveInstead': 'Archive instead',
  'deleteAccountConfirmation': 'Delete this account permanently?',
  'selectAccountRequired': 'Create or select an account first',
  'selectCategoryRequired': 'Select a category',
  'noCategoriesToRecord': 'Create a category before recording',
  'accountNoLongerExists': 'That account no longer exists',
  'selectCounterpartRequired': 'Select a counterpart account first',
  'differentCounterpartRequired': 'Source and counterpart accounts must differ',
  'catIncome': 'Income',
  'catExpense': 'Expense',
  'catTransfer': 'Transfer',
  'catFee': 'Fee',
};

const Map<String, String> _ar = {
  'periodThisMonth': 'الشهر ده',
  'periodLastMonth': 'الشهر اللي فات',
  'periodThreeMonths': '3 شهور',
  'periodThisYear': 'السنة دي',
  'netFlow': 'الصافي',
  'periodCaption': 'محسوبة من الحركات المسجّلة في الفترة دي.',
  'owedNow': 'مستحق الآن',
  'commitmentsComing': 'التزامات جاية',
  'creditAvailable': 'ائتمان متاح',
  'creditUsed': 'المستخدم',
  'creditLimit': 'الحد',
  'creditNotDebt': 'مش دين إلا لما تستخدمه.',
  'creditUsedHint': 'اللي عليك في الحساب ده.',
  'installmentTitle': 'قارن التقسيط',
  'installmentSubtitle': 'عرضين، مقارنة بالتكلفة الحقيقية.',
  'installmentOfferA': 'العرض الأول',
  'installmentOfferB': 'العرض التاني',
  'principal': 'المبلغ',
  'termMonths': 'الشهور',
  'annualRate': 'الفايدة %',
  'installmentFee': 'المصاريف',
  'flatRate': 'ثابتة',
  'decliningRate': 'متناقصة',
  'installmentAmount': 'القسط',
  'totalPaid': 'الإجمالي المدفوع',
  'costAbovePrincipal': 'التكلفة فوق المبلغ',
  'effectiveAnnualRate': 'الفايدة السنوية الفعلية',
  'installmentDisclaimer':
      'محسوبة من اللي كتبته. مش عرض رسمي، ومش بتشمل مصاريف ماكتبتهاش.',
  'cheaperOffer': 'أرخص بالفايدة الفعلية',
  'sameCost': 'الاتنين تقريباً نفس التكلفة في السنة.',
  'gameyaTitle': 'الجمعية',
  'gameyaSubtitle': 'تكلفة كل دور في الجمعية.',
  'gameyaContribution': 'المساهمة في الدور',
  'gameyaMembers': 'الأعضاء',
  'gameyaFee': 'مصاريف إدارية',
  'gameyaPosition': 'الدور',
  'gameyaBorrowerLender': 'الدور الأول بيستلف من اللي بعده، والدور الأخير بيقرّض اللي قبله. الأرقام هي اللي تحدد الأغلى.',
  'gameyaNoRate': 'مفيش فايدة سنوية واحدة توصف الدور ده.',
  'gameyaDisclaimer':
      'محسوبة من اللي كتبته، بما في ذلك وقت تحصيل المصاريف. مش عرض رسمي.',
  'trendRange30': '30 يوماً',
  'trendRange90': '90 يوماً',
  'trendRangeYear': 'سنة',
  'trendRangeAll': 'الكل',
  'trendNoReadings': 'لا يوجد شيء مسجّل في هذه الفترة.',
  'trendOneReading': 'قراءة واحدة حتى الآن. الخط يحتاج قراءتين.',
  'authAppName': 'قرش',
  'authSignInTitle': 'أهلًا برجوعك',
  'authSignInSubtitle': 'سجّل دخولك وكمّل من حيث وقفت.',
  'authCreateTitle': 'اعمل حسابك',
  'authCreateSubtitle': 'الحساب يفضل على الجهاز، ومفيش حاجة بتتبعت لأي مكان.',
  'authIdentifierLabel': 'البريد الإلكتروني أو رقم الهاتف',
  'authIdentifierHint': 'name@example.com',
  'authPasswordLabel': 'كلمة السر',
  'authPasswordHint': '8 حروف على الأقل',
  'authForgotPassword': 'نسيت كلمة السر؟',
  'authSignIn': 'دخول',
  'authCreate': 'اعمل حساب',
  'authOr': 'أو',
  'authSignInWithCode': 'الدخول بكود على الهاتف',
  'authNoAccount': 'مفيش حساب؟',
  'authCreateOne': 'اعمل حساب جديد',
  'authHaveAccount': 'عندك حساب؟',
  'authSignInInstead': 'دخول',
  'authLegal': 'بالمتابعة أنت موافق على الشروط وسياسة الخصوصية.',
  'authShowPassword': 'إظهار كلمة السر',
  'authHidePassword': 'إخفاء كلمة السر',
  'authIdentifierInvalid': 'اكتب بريد إلكتروني أو رقم هاتف.',
  'authPasswordRequired': 'اكتب كلمة السر.',
  'authPasswordTooShort': 'استخدم 8 حروف على الأقل.',
  'authAccountExists': 'الجهاز عليه حساب بالفعل.',
  'authUnknownAccount': 'مفيش حساب على الجهاز بالبريد أو الرقم ده.',
  'authWrongPassword': 'كلمة السر مش مطابقة للي على الجهاز.',
  'authForgotTitle': 'مفيش سيرفر يعمل إعادة تعيين',
  'authForgotBody':
      'كلمة السر بتتأكد على الجهاز بس، فمفيش حاجة تبعتلك رابط إعادة تعيين. '
      'تقدر تشيل القفل من الجهاز، وبياناتك بتفضل زي ما هي.',
  'authResetLock': 'شيل القفل',
  'authCancel': 'إلغاء',
  'authLockApp': 'اقفل التطبيق',
  'authLockBody': 'كلمة السر بتتأكد على الجهاز، وبياناتك بتفضل عليه.',
  'authPasscodeScope': 'كلمة السر بتقفل التطبيق. مش بتشفّر الملف على الجهاز.',
  'otpTitle': 'الدخول بكود',
  'otpSentTo': 'أرسلناه على',
  'otpEnterCode': 'اكتب الكود المكوّن من 4 أرقام',
  'otpResendIn': 'إعادة الإرسال بعد',
  'otpSecondsSuffix': ' ثانية',
  'otpResend': 'إعادة إرسال الكود',
  'otpChangeNumber': 'تغيير الرقم',
  'otpUsePassword': 'الدخول بكلمة السر بدلًا من الكود',
  'otpConfirm': 'تأكيد',
  'otpYourCode': 'الكود بتاعك',
  'otpDeviceDelivery':
      'النسخة دي مش بتبعت رسالة نصية. الكود بيتولد على الجهاز وبيظهر هنا، '
      'فالشاشة شغالة دلوقتي وتبقى كود حقيقي على الرسائل لما خدمة الحساب تتوصل.',
  'otpWrongCode': 'الكود مش صح.',
  'otpExpired': 'الكود انتهت صلاحيته. اطلب كود جديد.',
  'otpBack': 'رجوع',
  'otpCodeField': 'كود الدخول',
  'appName': 'قرش',
  'getStarted': 'ابدأ الآن',
  'onboardingTitle': 'أموالك، بوضوح',
  'onboardingBody': 'مكان هادئ لفهم أموالك ومتابعة تقدّمك واتخاذ القرار بثقة.',
  'onboardingPreview': 'تجربة عرض تجريبية · لا تحتاج حساباً',
  'skip': 'تخطٍ',
  'next': 'التالي',
  'onboarding1Title': 'رقم واحد تثق به',
  'onboarding1Body':
      'صافي الثروة هو ما تملكه ناقص ما عليك. الإيجار والفواتير ليست ديوناً، '
      'لذلك لا تُخفّض ثروتك بصمت.',
  'onboarding2Title': 'كل شيء في مكان واحد',
  'onboarding2Body':
      'النقد والمدخرات وما تملكه معاً، وكل رقم يوضّح الجزء الذي ينتمي إليه.',
  'onboarding3Title': 'ابدأ بما لديك',
  'onboarding3Body':
      'أضف حساباً واحداً وتبدأ الصورة. لا يُرسل شيء إلى أي مكان، ولا حاجة '
      'لحساب أو رقم هاتف.',
  'addFirstAccount': 'أضف أول حساب',
  'home': 'الرئيسية',
  'money': 'الأموال',
  'quickAdd': 'إضافة سريعة',
  'wealth': 'الثروة',
  'journey': 'الرحلة',
  'journeyTab': 'رحلة',
  'addTab': 'إضافة',
  'addMoney': 'إضافة أموال',
  'profile': 'الملف',
  'settings': 'الإعدادات',
  'greeting': 'صباح الخير',
  'netWorth': 'صافي الثروة',
  'viewWealth': 'عرض الثروة',
  'toolsSection': 'الأدوات',
  'toolInstallments': 'الأقساط',
  'toolGameya': 'الجمعية',
  'toolCredit': 'حد الائتمان',
  'toolInstallmentsHint': 'احسب التكلفة الحقيقية لأي تقسيط قبل ما تاخده.',
  'toolGameyaHint': 'شوف دورك في الجمعية وتكلفته.',
  'toolCreditHint': 'حدّد حد بطاقتك عشان تشوف المستخدم والمتاح.',
  'periodNoMovements': 'مفيش حركات في الفترة دي. سجّل دخل أو مصروف وهيبان هنا.',
  'creditTitle': 'حد الائتمان',
  'backupTitle': 'النسخ الاحتياطي',
  'backupIntro':
      'دفترك محفوظ في حسابك على Google، فأي تليفون تدخل بيه بنفس الحساب بترجع '
      'بياناتك عليه.',
  'backupAccount': 'الحساب',
  'backupSignInBody':
      'سجّل دخول بحساب Google، والنسخة بتتحفظ في فولدر مفيش تطبيق تاني يقدر '
      'يفتحه. مش بتظهر في Drive ومحدش يقدر يقراها.',
  'backupSignIn': 'تسجيل الدخول بحساب Google',
  'backupSignedIn': 'متصل بحساب',
  'backupSignOut': 'تسجيل الخروج من التليفون ده',
  'backupCopyTitle': 'النسخة',
  'backupCopyNever': 'مفيش نسخة في حسابك لسه',
  'backupCopyNeverBody':
      'الدفتر موجود على التليفون ده بس. نسخة واحدة في حسابك وبيبقى مش النسخة '
      'الوحيدة.',
  'backupLast': 'آخر نسخة',
  'backupNow': 'نسخ احتياطي الآن',
  'backupRestore': 'استرجاع من حسابي',
  'backupRestoreBody':
      'ده بيستبدل كل حاجة على التليفون ده بالنسخة اللي في حسابك.',
  'backupRestoreConfirm': 'استبدل واسترجع',
  'backupCancel': 'إلغاء',
  'backupRestored': 'تم الاسترجاع. اقفل التطبيق وافتحه تاني تشوفه.',
  'backupEncryption':
      'النسخة مشفّرة، ومفتاحها محفوظ معاها في حسابك. يعني اللي يقدر يدخل حسابك '
      'على Google يقدر يفتحها: حسابك هو اللي بيحميها، مش كلمة سر المفروض تفتكرها.',
  'backupWhatIsIn':
      'في النسخة: الحسابات، الحركات، الأصول، الالتزامات، القراءات وأحداث '
      'المحطات.',
  'backupWhatIsOut': 'مش فيها: بيانات العرض التجريبي وإعدادات التطبيق.',
  'backupDone': 'النسخة اتحفظت في حسابك',
  'backupFailNotSignedIn':
      'سجّل دخول الأول وبعدها النسخة بتلاقي مكان تتحفظ فيه.',
  'backupFailNeedsSignIn': 'حسابك محتاج تسجيل دخول تاني.',
  'backupFailUnreachable': 'مش قادر أوصل لحسابك. اتأكد من النت وجرّب تاني.',
  'backupFailUnreadable': 'النسخة دي مش بتتفتح.',
  'backupFailNoCopy': 'مفيش نسخة في حسابك لسه.',
  'backupRetry': 'جرّب تاني',
  'backupDetails': 'تفاصيل',
  'soundSection': 'الصوت',
  'soundTitle': 'أصوات للأحداث',
  'soundSubtitle':
      'نغمة قصيرة لما تتسجل حركة، أو تخلص تحويلة، أو توصل لهدف، أو تخلص محطة. '
      'مفيش صوت غير كده، والوضع الصامت في التليفون بيسكّتها برضه.',
  'backupFailNotConfigured':
      'النسخة دي من التطبيق ناقصها إعداد تسجيل الدخول، فتسجيل الدخول مش هينفع. '
      'دي مشكلة في البناء، مش حاجة عملتها.',
  'backupFailedAt': 'فشل في:',
  'backupStepLoad': 'تحميل الحالة',
  'backupStepSignIn': 'تسجيل الدخول',
  'backupStepWrite': 'كتابة النسخة',
  'backupStepRestore': 'الاسترجاع',
  'backupFailSignInNetwork':
      'مفيش اتصال بـ Google. اتأكد من النت وسجّل الدخول تاني.',
  'backupFailSignInNotAllowed': 'Google رفضت الحساب ده: لسه مش مضاف في قائمة المختبرين. ضيفه وبيحاول تاني.',
  'backupFailSignInRefused':
      'Google ما سجّلتش الدخول. جرّب تاني واختار نفس الحساب.',
  'backupFailUnknown': 'حصلت مشكلة مش متوقعة. جرّب تاني.',
  'backupOpen': 'النسخ الاحتياطي',

  'creditIntro':
      'الحد مش فلوس. هو أقصى اللي تقدر تستلفه، واللي اتستخدم منه هو اللي عليك.',
  'creditEmptyTitle': 'مفيش حد متسجل على أي بطاقة',
  'creditEmptyBody':
      'حدّد حد بطاقتك، والشاشة دي هتوريك المستخدم والمتاح وتكلفة اللي عليك.',
  'creditSetLimit': 'حدّد الحد',
  'creditEditLimit': 'عدّل الحد',
  'creditAddCard': 'ضيف بطاقة',
  'journeySinceFirst': 'منذ أول قراءة',
  'journeyFirstNotRecorded': 'أول قراءة ليك لسه متسجلتش',
  'journeyFirstOnly': 'دي أول قراءة ليك',
  'journeyRecordFirstAccount': 'سجّل حسابك الأول',
  'journeyRose': 'ارتفعت',
  'journeyFell': 'انخفضت',
  'journeyFromTo': 'من',
  'journeyCoverage': 'التغطية',
  'journeyStageOf': 'المرحلة',
  'journeyNext': 'التالي',
  'journeyStageDone': 'مكتملة',
  'journeyStageCurrent': 'الحالية',
  'journeyStageNext': 'التالية',
  'journeyStreak': 'أيام متصلة',
  'journeyStreakNone': 'السلسلة لسه مبدأتش',
  'journeyStreakNoneHint': 'أول يوم تسجّله هو اللي يبدأها.',
  'journeyLongest': 'أطول سلسلة',
  'journeyThisWeek': 'الأسبوع ده',
  'journeyRepair': 'أكمل سجل',
  'journeyStreakRestarted': 'بدأت سلسلة جديدة النهاردة',
  'journeyMonthView': 'الشهر ده',
  'journeyMilestones': 'المحطات',
  'journeyNextMilestone': 'التالي',
  'journeyNoMilestones': 'لسه مفيش حاجة متسجلة',
  'journeyDaysRecorded': 'يوم مسجّل',
  'stage1Criterion': 'حساب واحد وحركة واحدة',
  'stage2Criterion': '١٠ أيام فيها تسجيل في شهر واحد',
  'stage3Criterion': 'شهرين ورا بعض من غير صافي سلبي',
  'stage4Criterion': 'شهرين ورا بعض صافي الثروة زاد فيهم',
  'stage5Criterion': 'ستة شهور من مصاريفك',
  'milestoneFirstAccount': 'أول حساب',
  'milestoneFirstIncome': 'أول دخل',
  'milestoneFirstExpense': 'أول مصروف',
  'milestoneFirstTransfer': 'أول تحويل',
  'milestoneFirstBorrowing': 'أول اقتراض',
  'milestoneFirstRepayment': 'أول سداد',
  'milestoneFirstAsset': 'أول أصل',
  'milestoneFirstValuation': 'أول تقييم',

  'creditCardName': 'اسم البطاقة',
  'creditNameRequired': 'اكتب اسم للبطاقة.',
  'creditLimitField': 'الحد',
  'creditLimitInvalid': 'اكتب حد أكبر من صفر، أو سيبها فاضية.',
  'creditNoLimitSet': 'مفيش حد متسجل',
  'clearLimitAction': 'امسح الحد',
  'gameyaYourSeat': 'دورك',
  'gameyaPot': 'إجمالي المبلغ',
  'gameyaInstallment': 'القسط الشهري',
  'gameyaSeatCost': 'ده اللي الدور ده بيكلفك في السنة.',
  'gameyaSeatGain': 'ده اللي الدور ده بيكسبك في السنة.',
  'gameyaSeatLabel': 'الدور',

  'periodEmptyTitle': 'مفيش حركات في الفترة دي',
  'periodEmptyBody':
      'سجّل أي دخل أو مصروف وهيبان هنا، والصافي بيتحسب من اللي سجلته.',
  'netWorthHint': 'يُحدَّث صافي ثروتك عند إضافة الحسابات والأصول.',
  'hidden': '••••••',
  'income': 'الدخل',
  'expenses': 'المصروفات',
  'wealthOverview': 'نظرة على الثروة',
  'upcomingObligations': 'التزامات قادمة',
  'journeyProgress': 'الرحلة المالية',
  'journeyProgressHint': 'واصل تسجيل نشاطك للتقدّم في رحلتك.',
  'recentActivity': 'آخر النشاطات',
  'viewAll': 'عرض الكل',
  'demoData': 'بيانات تجريبية',
  'demoHint': 'قيم تجريبية لمعاينة الواجهة فقط',
  'emptyTitle': 'لا يوجد شيء بعد',
  'emptyBody': 'أضف أول سجل وسيظهر هنا.',
  'nothingRecordedYet': 'لا يوجد شيء مسجل بعد',
  'balanceVisible': 'إخفاء الأرصدة',
  'balanceHidden': 'إظهار الأرصدة',
  'language': 'اللغة',
  'theme': 'المظهر',
  'system': 'النظام',
  'light': 'فاتح',
  'dark': 'داكن',
  'data': 'البيانات',
  'useDemoData': 'استخدام بيانات تجريبية',
  'demoDataSubtitle': 'يعرض قيماً تجريبية بدلاً من الحالة الفارغة',
  'about': 'حول',
  'version': 'الإصدار',
  'buildCommit': 'رقم البناء',
  'addTitle': 'إضافة سريعة',
  'addSubtitle': 'اختر إجراءً للمعاينة',
  'addExpense': 'إضافة مصروف',
  'addIncome': 'إضافة دخل',
  'addGoal': 'إضافة هدف',
  'scanQr': 'مسح رمز QR',
  'previewOnly': 'معاينة واجهة فقط — لم يتم تنفيذ أي إجراء مالي.',
  'close': 'إغلاق',
  'add': 'إضافة',
  'amount': 'المبلغ',
  'notes': 'ملاحظات',
  'category': 'الفئة',
  'counterpart': 'الحساب المقابل',
  'noCategories': 'لا توجد فئات بعد',
  'noLiabilityAccounts': 'لا توجد حسابات التزامات بعد. أضف حساباً لتسجيل دين.',
  'borrowing': 'اقتراض',
  'repayment': 'سداد',
  'fee': 'رسوم',
  'invalidAmount': 'يرجى إدخال مبلغ موجب صحيح',
  'saving': 'جارٍ الحفظ…',
  'operationFailed': 'فشلت العملية، حاول مرة أخرى',
  'account': 'الحساب',
  'paidFrom': 'مدفوع من',
  'receivedInto': 'مستلم في',
  'moneyTitle': 'الأموال',
  'moneySubtitle': 'نظرة سريعة على التدفقات',
  'totalBalance': 'الرصيد الإجمالي',
  'availableBalance': 'الرصيد المتاح',
  'accounts': 'الحسابات',
  'latestTransactions': 'آخر النشاطات',
  'search': 'بحث',
  'all': 'الكل',
  'save': 'حفظ',
  'delete': 'حذف',
  'deleteDigit': 'مسح رقم',
  'deleteConfirmation': 'هل تريد حذف هذه المعاملة؟',
  'deletePairedConfirmation':
      'هذه المعاملة طرف في عملية مزدوجة. حذفها سيحذف العملية كاملة '
      '(الطرفين). هل تريد المتابعة؟',
  'date': 'التاريخ',
  'edit': 'تعديل',
  'wealthTitle': 'الثروة',
  'wealthSubtitle': 'الأصول والالتزامات',
  'assets': 'الأصول',
  'totalAssets': 'إجمالي الأصول',
  'assetHoldings': 'الأصول المسجّلة',
  'liabilities': 'الالتزامات',
  'commitments': 'الالتزامات القادمة',
  'availableAfterCommitments': 'متاح بعد الالتزامات',
  'trend': 'الاتجاه',
  'trendNeedsHistory': 'يبدأ الخط بعد بضعة أيام. لا شيء هنا مُقدَّر.',
  'commitmentsHint': 'فواتير قادمة. لا تُخصم من صافي الثروة.',
  'addCommitment': 'أضف التزام',
  'commitmentLabel': 'إيه هو؟',
  'commitmentAmount': 'المبلغ',
  'commitmentDue': 'تاريخ الاستحقاق',
  'commitmentNoDate': 'من غير تاريخ',
  'commitmentRecurring': 'يتكرر شهرياً',
  'commitmentDelete': 'احذف الالتزام',

  'noLiabilities': 'لا توجد ديون',
  'noLiabilitiesBody':
      'لا توجد ديون مسجلة. الإيجار والفواتير التزامات وليست ديوناً، '
      'لذلك لا تقلّل ما تملكه.',
  'goals': 'الأهداف',
  'addAsset': 'إضافة أصل',
  'editAsset': 'تعديل الأصل',
  'archiveAsset': 'أرشفة الأصل',
  'unarchiveAsset': 'استعادة الأصل',
  'deleteAsset': 'حذف الأصل',
  'assetName': 'اسم الأصل',
  'assetType': 'نوع الأصل',
  'assetQuantity': 'الكمية',
  'assetUnit': 'الوحدة',
  'purchaseCost': 'تكلفة الشراء',
  'purchaseDate': 'تاريخ الشراء',
  'currentValue': 'القيمة الحالية',
  'lastUpdated': 'آخر تحديث',
  'thisWeek': 'الأسبوع ده',
  'xpThisWeek': 'XP مكتسبة',
  'movementsThisWeek': 'حركات مسجّلة',
  'recordValuation': 'تسجيل تقييم',
  'growthTitle': 'النمو',
  'growthPutIn': 'ما أودعته',
  'growthWorthNow': 'القيمة الآن',
  'growthGrowing': 'يزيد',
  'growthDown': 'ينخفض',
  'growthFlat': 'بلا تغيير',
  'growthNoBasis': 'لم يتم تسجيل تقييم بعد، لذا لا يوجد ما يُقارن. سجّل قيمته الآن وسيظهر هنا اتجاه التغير.',
  'changeThisMonth': 'التغير هذا الشهر',
  'noMonthHistory': 'لا يوجد سجل كافٍ بعد لإظهار تغير الشهر. سيظهر عندما يتوفر قيد من نحو شهر مضى.',
  'recordContribution': 'تسجيل إيداع',
  'contributionSaved': 'تم تسجيل الإيداع',
  'valuationDate': 'تاريخ التقييم',
  'valuationValue': 'القيمة السوقية',
  'assetValuations': 'سجل التقييمات',
  'latestValuation': 'آخر تقييم',
  'noAssets': 'لا توجد أصول بعد',
  'noValuations': 'لا توجد تقييمات مسجلة بعد',
  'assetNameRequired': 'يرجى إدخال اسم الأصل',
  'assetUnitRequired': 'يرجى إدخال الوحدة',
  'invalidAssetQuantity': 'يرجى إدخال كمية موجبة صحيحة (حتى ٤ منازل عشرية)',
  'invalidPurchaseCost': 'يرجى إدخال تكلفة شراء صحيحة (صفر أو أكبر)',
  'invalidValuationValue': 'يرجى إدخال قيمة سوقية صحيحة (صفر أو أكبر)',
  'assetCreated': 'تمت إضافة الأصل',
  'assetUpdated': 'تم تحديث الأصل',
  'valuationSaved': 'تم حفظ التقييم',
  'assetArchived': 'تمت أرشفة الأصل',
  'assetUnarchived': 'تمت استعادة الأصل',
  'assetDeleted': 'تم حذف الأصل',
  'deleteAssetConfirmation': 'هل تريد حذف هذا الأصل؟',
  'assetDeleteWarning':
      'سيؤدي هذا إلى حذف الأصل وسجل تقييماته. لن تتأثر المعاملات '
      'المالية أو الحسابات.',
  'archivedAssets': 'الأصول المؤرشفة',
  'assetTypeGold': 'ذهب',
  'assetTypeProperty': 'عقار',
  'assetTypeVehicle': 'مركبة',
  'assetTypeInvestment': 'استثمار',
  'assetTypeOther': 'أخرى',
  'journeyTitle': 'الرحلة المالية',
  'journeySubtitle': 'خمس مراحل، طريق واحد',
  'level': 'المستوى',
  'totalXp': 'إجمالي النقاط',
  'achievements': 'الإنجازات',
  'unlocked': 'مفتوح',
  'locked': 'مغلق',
  'journeyEmpty':
      'سجّل أول حساب أو دخل أو مصروف أو تحويل أو أصل لبدء جمع النقاط. '
      'تُمنح النقاط مرة واحدة لكل إنجاز.',
  'xpHistory': 'سجل النقاط',
  'maxLevel': 'تم الوصول لأعلى مستوى',
  'stage1': 'الوعي المالي',
  'stage2': 'السيطرة المالية',
  'stage3': 'الاستقرار المالي',
  'stage4': 'نمو الثروة',
  'stage5': 'الاستقلال المالي',
  'currentStage': 'مرحلة المعاينة',
  'profileTitle': 'الملف الشخصي',
  'profileSubtitle': 'هويتك في قرش',
  'memberSince': 'عضو معاينة منذ ٢٠٢٦',
  'settingsTitle': 'الإعدادات',
  'settingsSubtitle': 'اجعل قرش يناسبك',
  'appearance': 'المظهر',
  'languageAndRegion': 'اللغة والمنطقة',
  'previewMode': 'وضع المعاينة',
  'noObligations': 'لا توجد التزامات قادمة',
  'noActivity': 'لا توجد نشاطات حديثة',
  'noAccounts': 'لا توجد حسابات بعد',
  'cash': 'نقد',
  'savings': 'مدخرات',
  'investments': 'استثمارات',
  'rent': 'إيجار',
  'internet': 'إنترنت',
  'salary': 'راتب',
  'groceries': 'مشتريات',
  'transferToSavings': 'تحويل إلى المدخرات',
  'everydayAccount': 'الحساب اليومي',
  'savingsVault': 'حساب المدخرات',
  'liquidAssets': 'أصول سائلة',
  'longTermAssets': 'أصول طويلة الأجل',
  'shortTermCommitments': 'التزامات قصيرة الأجل',
  'emergencyFund': 'صندوق الطوارئ',
  'newLaptop': 'حاسب محمول جديد',
  'previewGoal': 'هدف تجريبي',
  'transfer': 'تحويل',
  'date01Dec': '١ ديسمبر',
  'date05Dec': '٥ ديسمبر',
  'date24Nov': '٢٤ نوفمبر',
  'date23Nov': '٢٣ نوفمبر',
  'date22Nov': '٢٢ نوفمبر',
  'currency': 'ج.م.',
  'english': 'الإنجليزية',
  'arabic': 'العربية',
  'createAccount': 'إنشاء حساب',
  'accountName': 'اسم الحساب',
  'accountType': 'نوع الحساب',
  'openingBalance': 'الرصيد الافتتاحي',
  'accountNameRequired': 'يرجى إدخال اسم الحساب',
  'invalidOpeningBalance': 'يرجى إدخال رصيد صحيح (صفر أو أكبر)',
  'accountTypeBank': 'بنكي',
  'accountTypeWallet': 'محفظة',
  'accountTypeLiability': 'التزام / دين',
  'accountTypeCustom': 'أخرى',
  'accountCreated': 'تم إنشاء الحساب',
  'editAccount': 'تعديل الحساب',
  'archiveAccount': 'أرشفة الحساب',
  'unarchiveAccount': 'استعادة الحساب',
  'deleteAccount': 'حذف الحساب',
  'archivedAccounts': 'الحسابات المؤرشفة',
  'accountUpdated': 'تم تحديث الحساب',
  'accountArchived': 'تم أرشفة الحساب',
  'accountUnarchived': 'تمت استعادة الحساب',
  'accountDeleted': 'تم حذف الحساب',
  'accountDeleteBlockedTitle': 'الأرشفة مطلوبة',
  'archiveInstead': 'أرشفة بدلاً من ذلك',
  'deleteAccountConfirmation': 'هل تريد حذف هذا الحساب نهائياً؟',
  'selectAccountRequired': 'أنشئ حساباً أو اختر حساباً أولاً',
  'selectCategoryRequired': 'اختر فئة',
  'noCategoriesToRecord': 'أنشئ فئة قبل التسجيل',
  'accountNoLongerExists': 'هذا الحساب لم يعد موجوداً',
  'selectCounterpartRequired': 'اختر الحساب المقابل أولاً',
  'differentCounterpartRequired': 'يجب أن يختلف الحساب عن الحساب المقابل',
  'catIncome': 'الدخل',
  'catExpense': 'المصروف',
  'catTransfer': 'تحويل',
  'catFee': 'رسوم',
};
