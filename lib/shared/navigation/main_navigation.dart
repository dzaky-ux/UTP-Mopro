
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/transaction_model.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/activity/screens/activity_screen.dart';
import '../../features/budget/screens/budget_screen.dart';
import '../../features/insights/screens/insights_screen.dart';
import '../../features/transactions/widgets/transaction_form.dart';
import '../../providers/transaction_provider.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    ActivityScreen(),
    BudgetScreen(),
    InsightsScreen(),
  ];

  void _selectPage(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Membuka pilihan Income dan Expense
  Future<void> _showAddTransactionSheet() async {
    final colors = Theme.of(context).colorScheme;

    final selectedType = await showModalBottomSheet<TransactionType>(
      context: context,
      backgroundColor: colors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Transaction',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose the type of transaction you want to add.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                _TransactionOption(
                  icon: Icons.arrow_downward_rounded,
                  title: 'Income',
                  subtitle: 'Record money you receive',
                  color: const Color(0xFF70B99A),
                  onTap: () {
                    Navigator.pop(
                      sheetContext,
                      TransactionType.income,
                    );
                  },
                ),
                const SizedBox(height: 12),
                _TransactionOption(
                  icon: Icons.arrow_upward_rounded,
                  title: 'Expense',
                  subtitle: 'Record money you spend',
                  color: const Color(0xFFE47D7D),
                  onTap: () {
                    Navigator.pop(
                      sheetContext,
                      TransactionType.expense,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selectedType == null) return;

    _openTransactionForm(selectedType);
  }

  // Membuka form transaksi
  void _openTransactionForm(TransactionType type) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return TransactionForm(
          initialType: type,
          onSubmit: (transaction) async {
            await context
                .read<TransactionProvider>()
                .addTransaction(transaction);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFF101A14),
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/saku_finance_background.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xD9081712)
                  : const Color(0xBFFFFFFF),
            ),
          ),
          IndexedStack(
            index: _selectedIndex,
            children: _pages,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: SizedBox(
          height: 72,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Container(
                height: 72,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colors.outlineVariant),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavigationItem(
                      icon: Icons.home_rounded,
                      label: 'Home',
                      selected: _selectedIndex == 0,
                      onTap: () => _selectPage(0),
                    ),
                    _NavigationItem(
                      icon: Icons.receipt_long_rounded,
                      label: 'Activity',
                      selected: _selectedIndex == 1,
                      onTap: () => _selectPage(1),
                    ),
                    _AddNavigationButton(onTap: _showAddTransactionSheet),
                    _NavigationItem(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Budget',
                      selected: _selectedIndex == 2,
                      onTap: () => _selectPage(2),
                    ),
                    _NavigationItem(
                      icon: Icons.insights_rounded,
                      label: 'Insights',
                      selected: _selectedIndex == 3,
                      onTap: () => _selectPage(3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Navigation item
class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? colors.primary.withValues(alpha: 0.10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: selected
                    ? colors.primary
                    : colors.onSurfaceVariant,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: selected
                      ? colors.primary
                      : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Central Add Button
class _AddNavigationButton extends StatelessWidget {
  const _AddNavigationButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: Center(
        child: Material(
          color: colors.primary,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                Icons.add_rounded,
                color: colors.onPrimary,
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Transaction option
class _TransactionOption extends StatelessWidget {
  const _TransactionOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.14),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}
