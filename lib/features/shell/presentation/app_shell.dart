import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backup/presentation/automatic_backup.dart';

import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/qrsh_page_route.dart';
import '../../home/presentation/home_page.dart';
import '../../journey/presentation/journey_page.dart';
import '../../money/presentation/money_page.dart';
import '../../profile/presentation/profile_page.dart';
import '../../settings/presentation/settings_page.dart';
import '../../transactions/presentation/transactions_page.dart';
import '../../wealth/presentation/wealth_page.dart';
import 'quick_add_sheet.dart';

/// Persistent navigation shell.
///
/// Five slots: Home, Money, Add, Learn, Wealth. Four are destinations and the
/// middle one is an action, not a destination: it opens the quick-add sheet and
/// never changes the selected page.
///
/// Pages are built once and kept in an [IndexedStack], so switching tabs keeps
/// each destination's scroll position and does not rebuild four widget trees on
/// every frame.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({
    super.key,
    this.initialIndex = 0,
    this.autoOpenQuickAdd = false,
  });

  /// Index into the destination list, not the slot list. Kept for the preview
  /// deep links in [QrshApp].
  final int initialIndex;

  final bool autoOpenQuickAdd;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  static const int _homeSlot = 0;
  static const int _moneySlot = 1;

  /// Journey sits at the far end of the bar, mirrored against Home at the
  /// other end: the two screens he thinks of as the ends of the product.
  static const int _journeySlot = 4;
  static const int _wealthSlot = 3;

  /// Slot index to position in [_pages]. The Add slot, index 2, has no page
  /// and is therefore absent from this map.
  static const Map<int, int> _slotToPage = {
    _homeSlot: 0,
    _moneySlot: 1,
    _wealthSlot: 2,
    _journeySlot: 3,
  };

  late int _slot;
  late final List<Widget> _pages;
  late final PageController _pageController = PageController(
    initialPage: _slotToPage[_slot] ?? 0,
  );

  @override
  void initState() {
    super.initState();
    _slot = _slotForPage(widget.initialIndex);
    _pages = _buildPages();
    if (widget.autoOpenQuickAdd) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openQuickAdd());
    }
  }

  static int _slotForPage(int pageIndex) {
    for (final entry in _slotToPage.entries) {
      if (entry.value == pageIndex) return entry.key;
    }
    return _homeSlot;
  }

  List<Widget> _buildPages() {
    return [
      HomePage(
        onOpenProfile: _openProfile,
        onOpenSettings: _openSettings,
        onOpenWealth: _goToWealth,
      ),
      MoneyPage(
        onOpenTransactions: _openTransactions,
        onOpenWealth: _goToWealth,
      ),
      const WealthPage(),
      JourneyPage(
        onOpenWealth: _goToWealth,
        onOpenMoney: () => setState(() => _slot = _moneySlot),
      ),
    ];
  }

  void _goToWealth() => setState(() => _slot = _wealthSlot);

  /// Moves to a destination, continuously.
  ///
  /// The pages sit in a PageView that cannot be swiped: the bottom bar is the
  /// only way across, and the movement between two destinations is the app's
  /// own rather than a cut. With motion reduced it jumps, which is the same
  /// state without the travel.
  void _select(int slot) {
    if (slot == _slot) return;
    setState(() => _slot = slot);
    final page = _slotToPage[slot];
    if (page == null) return;
    if (AppMotion.reduce(context)) {
      _pageController.jumpToPage(page);
    } else {
      _pageController.animateToPage(
        page,
        duration: AppMotion.base,
        curve: AppMotion.curve,
      );
    }
  }

  void _openQuickAdd() {
    final reduce = AppMotion.reduce(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      // It rises from the bottom edge and goes back down to it, on the app's
      // own curve rather than Material's default: a sheet that fades in the
      // middle of the screen has no origin.
      sheetAnimationStyle: AnimationStyle(
        duration: reduce ? Duration.zero : AppMotion.base,
        reverseDuration: reduce ? Duration.zero : AppMotion.fast,
        curve: AppMotion.curve,
        reverseCurve: AppMotion.curve,
      ),
      builder: (_) => const QuickAddSheet(),
    );
  }

  void _openProfile() {
    QrshPageRoute.push<void>(context, const ProfilePage());
  }

  void _openSettings() {
    QrshPageRoute.push<void>(context, const SettingsPage());
  }

  void _openTransactions() {
    QrshPageRoute.push<void>(context, const TransactionsPage());
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [for (final page in _pages) _KeepAlive(child: page)],
          ),
          // The copy nobody asked for: it decides whether one is due.
          const AutomaticBackup(),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        slot: _slot,
        homeLabel: s.home,
        moneyLabel: s.money,
        addLabel: s.addTab,
        journeyLabel: s.journeyTab,
        wealthLabel: s.wealth,
        onDestination: _select,
        onAdd: _openQuickAdd,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.slot,
    required this.homeLabel,
    required this.moneyLabel,
    required this.addLabel,
    required this.journeyLabel,
    required this.wealthLabel,
    required this.onDestination,
    required this.onAdd,
  });

  final int slot;
  final String homeLabel;
  final String moneyLabel;
  final String addLabel;
  final String journeyLabel;
  final String wealthLabel;
  final ValueChanged<int> onDestination;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        // The bar's height is a minimum, not a fixed size. The Add label needs
        // two lines in Arabic, and a fixed height clips it on a narrow screen;
        // the bar grows with the rendered label instead, and the Scaffold lays
        // the page out above whatever height the bar ends up with.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppDimensions.navHeight),
          child: Row(
            children: [
              _NavButton(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: homeLabel,
                selected: slot == _AppShellState._homeSlot,
                onTap: () => onDestination(_AppShellState._homeSlot),
              ),
              _NavButton(
                icon: Icons.account_balance_wallet_outlined,
                activeIcon: Icons.account_balance_wallet,
                label: moneyLabel,
                selected: slot == _AppShellState._moneySlot,
                onTap: () => onDestination(_AppShellState._moneySlot),
              ),
              _AddButton(label: addLabel, onTap: onAdd),
              _NavButton(
                icon: Icons.show_chart_outlined,
                activeIcon: Icons.show_chart,
                label: wealthLabel,
                selected: slot == _AppShellState._wealthSlot,
                onTap: () => onDestination(_AppShellState._wealthSlot),
              ),
              _NavButton(
                icon: Icons.route_outlined,
                activeIcon: Icons.route,
                label: journeyLabel,
                selected: slot == _AppShellState._journeySlot,
                onTap: () => onDestination(_AppShellState._journeySlot),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A destination. Selected state is colour plus a filled icon, never colour
/// alone, so it survives a greyscale display.
class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Column(
            // The bar is given loose height, so a cell that asks for the
            // maximum takes the whole screen and leaves the page nothing. The
            // cell's height is its icon and its label, no more.
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? activeIcon : icon, color: color, size: 24),
              const SizedBox(height: AppDimensions.spaceXs),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The action in the middle of the bar.
///
/// Lifted above the bar's top edge and given the brand glow, so it reads as an
/// interruption of the row rather than a fifth destination. It has no selected
/// state and never changes the current page.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                offset: const Offset(0, -AppDimensions.addButtonLift),
                child: Container(
                  width: AppDimensions.addButtonSize,
                  height: AppDimensions.addButtonSize,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.28,
                        ),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.add,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keeps a destination's state when it is off screen.
///
/// A tab that forgets where you were is a tab you stop trusting: the PageView
/// disposes what it cannot see unless a page asks to be kept.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
