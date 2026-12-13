import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../finance/finance_service.dart';
import '../../home/presentation/home_page.dart';
import '../../journey/presentation/journey_page.dart';
import '../../money/presentation/money_page.dart';
import '../../profile/presentation/profile_page.dart';
import '../../settings/presentation/settings_page.dart';
import '../../transactions/presentation/transactions_page.dart';
import '../../wealth/presentation/wealth_page.dart';
import 'quick_add_sheet.dart';

/// Persistent navigation shell with four stateful destinations and a
/// visually distinct Quick Add action.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.settings,
    this.finance,
    this.initialIndex = 0,
    this.autoOpenQuickAdd = false,
  });

  final AppSettingsController settings;
  final FinanceService? finance;
  final int initialIndex;
  final bool autoOpenQuickAdd;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    if (widget.autoOpenQuickAdd) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openQuickAdd());
    }
  }

  void _openQuickAdd() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => QuickAddSheet(finance: widget.finance),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfilePage(settings: widget.settings),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsPage(settings: widget.settings),
      ),
    );
  }

  void _openTransactions() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionsPage(
          settings: widget.settings,
          finance: widget.finance!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final pages = [
      HomePage(
        settings: widget.settings,
        finance: widget.finance,
        onOpenProfile: _openProfile,
        onOpenSettings: _openSettings,
      ),
      MoneyPage(
        settings: widget.settings,
        finance: widget.finance,
        onOpenTransactions: widget.finance != null ? _openTransactions : null,
      ),
      WealthPage(settings: widget.settings, finance: widget.finance),
      JourneyPage(settings: widget.settings, finance: widget.finance),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: _BottomBar(
        index: _index,
        labels: [s.home, s.money, s.quickAdd, s.wealth, s.journey],
        onDestination: (i) => setState(() => _index = i),
        onQuickAdd: _openQuickAdd,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.index,
    required this.labels,
    required this.onDestination,
    required this.onQuickAdd,
  });

  final int index;
  final List<String> labels;
  final ValueChanged<int> onDestination;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppDimensions.navHeight,
          child: Row(
            children: [
              _NavButton(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: labels[0],
                selected: index == 0,
                onTap: () => onDestination(0),
              ),
              _NavButton(
                icon: Icons.account_balance_wallet_outlined,
                activeIcon: Icons.account_balance_wallet,
                label: labels[1],
                selected: index == 1,
                onTap: () => onDestination(1),
              ),
              Expanded(
                child: Semantics(
                  button: true,
                  label: labels[2],
                  child: GestureDetector(
                    onTap: onQuickAdd,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.lightPrimary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.add, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          labels[2],
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _NavButton(
                icon: Icons.show_chart_outlined,
                activeIcon: Icons.show_chart,
                label: labels[3],
                selected: index == 2,
                onTap: () => onDestination(2),
              ),
              _NavButton(
                icon: Icons.route_outlined,
                activeIcon: Icons.route,
                label: labels[4],
                selected: index == 3,
                onTap: () => onDestination(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? activeIcon : icon,
                color: color,
                size: AppDimensions.iconMd,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
