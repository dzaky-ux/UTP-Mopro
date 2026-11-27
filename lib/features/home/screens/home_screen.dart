import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../data/models/transaction_model.dart';
import '../../../providers/transaction_provider.dart';
import '../../insights/widgets/monthly_cashflow_chart.dart';

String rupiah(num value) =>
    'Rp ${NumberFormat('#,##0', 'en_US').format(value).replaceAll(',', '.')}';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final theme = Theme.of(context);
    final now = DateTime.now();
    final monthly = provider.transactions.where(
      (t) => t.date.year == now.year && t.date.month == now.month,
    ).toList();
    final income = monthly
        .where((t) => t.type == TransactionType.income)
        .fold<int>(0, (sum, t) => sum + t.amount);
    final expense = monthly
        .where((t) => t.type == TransactionType.expense)
        .fold<int>(0, (sum, t) => sum + t.amount);
    final recent = provider.transactions.take(4).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: RefreshIndicator(
              onRefresh: provider.loadTransactions,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: .13),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.account_balance_wallet_rounded,
                            color: theme.colorScheme.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SAKU',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.4,
                                )),
                            Text('PERSONAL FINANCE',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  letterSpacing: 1.3,
                                )),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => _showTheme(context),
                        icon: const Icon(Icons.tune_rounded),
                        tooltip: 'Appearance',
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text('Good ${_greeting()},',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      )),
                  const SizedBox(height: 4),
                  Text('Here is your overview',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 4),
                  Text(DateFormat('EEEE, d MMMM yyyy').format(now),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      )),
                  const SizedBox(height: 18),
                  const _FinanceHeroBanner(),
                  const SizedBox(height: 22),
                  _BalanceCard(balance: provider.balance),
                  const SizedBox(height: 14),
                  LayoutBuilder(builder: (context, constraints) {
                    final compact = constraints.maxWidth < 560;
                    final metrics = [
                      _Metric(
                        title: 'Income this month',
                        amount: rupiah(income),
                        icon: Icons.south_west_rounded,
                        color: AppColors.income,
                      ),
                      _Metric(
                        title: 'Expenses this month',
                        amount: rupiah(expense),
                        icon: Icons.north_east_rounded,
                        color: AppColors.expense,
                      ),
                    ];
                    return compact
                        ? Column(children: [
                            metrics[0],
                            const SizedBox(height: 12),
                            metrics[1],
                          ])
                        : Row(children: [
                            Expanded(child: metrics[0]),
                            const SizedBox(width: 12),
                            Expanded(child: metrics[1]),
                          ]);
                  }),
                  const SizedBox(height: 28),
                  _SectionHeading(
                    title: 'Cash flow',
                    subtitle: 'Income vs expenses over the last 6 months',
                  ),
                  const SizedBox(height: 12),
                  MonthlyCashflowChart(transactions: provider.transactions),
                  const SizedBox(height: 28),
                  _SectionHeading(
                    title: 'Recent transactions',
                    subtitle: '${provider.transactions.length} records in total',
                  ),
                  const SizedBox(height: 12),
                  if (provider.isLoading && provider.transactions.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (recent.isEmpty)
                    const _EmptyState()
                  else
                    ...recent.map((t) => _TransactionTile(transaction: t)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'morning';
    if (hour < 15) return 'afternoon';
    if (hour < 19) return 'evening';
    return 'there';
  }

  void _showTheme(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Appearance', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final item in [
              (ThemeMode.system, 'System default'),
              (ThemeMode.light, 'Light mode'),
              (ThemeMode.dark, 'Dark mode')
            ])
              ListTile(
                title: Text(item.$2),
                leading: Icon(item.$1 == ThemeMode.dark
                    ? Icons.dark_mode
                    : item.$1 == ThemeMode.light
                        ? Icons.light_mode
                        : Icons.settings_brightness),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<ThemeProvider>().setThemeMode(item.$1);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _FinanceHeroBanner extends StatelessWidget {
  const _FinanceHeroBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 178,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/saku_finance_hero.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF071A14).withValues(alpha: .96),
                    const Color(0xFF0B241B).withValues(alpha: .78),
                    const Color(0xFF0B241B).withValues(alpha: .08),
                  ],
                  stops: const [0, .48, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_graph_rounded,
                              color: Color(0xFF9BE3B7), size: 17),
                          const SizedBox(width: 7),
                          Text(
                            'YOUR FINANCIAL OVERVIEW',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: const Color(0xFFB6EBCB),
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Make your money\nwork smarter.',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          height: 1.08,
                          letterSpacing: -.5,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Track your cash flow. Build better habits.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: .82),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});
  final int balance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withValues(alpha: .72),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: .18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.account_balance_wallet_outlined,
                color: theme.colorScheme.onPrimary),
            const SizedBox(width: 9),
            Text('TOTAL BALANCE',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onPrimary.withValues(alpha: .82),
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                )),
          ]),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(rupiah(balance),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.2,
                )),
          ),
          const SizedBox(height: 8),
          Text('Your money, clearly in view.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onPrimary.withValues(alpha: .82),
              )),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });
  final String title;
  final String amount;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .13),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  )),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(amount,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    )),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            )),
        const SizedBox(height: 3),
        Text(subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            )),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction});
  final TransactionModel transaction;

  @override
  Widget build(BuildContext context) {
    final income = transaction.type == TransactionType.income;
    final color = income ? AppColors.income : AppColors.expense;
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: .13),
          child: Icon(
            income ? Icons.south_west_rounded : Icons.north_east_rounded,
            color: color,
          ),
        ),
        title: Text(transaction.title,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          '${transaction.categoryId}  ·  ${DateFormat('d MMM yyyy').format(transaction.date)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          '${income ? '+' : '−'}${rupiah(transaction.amount)}',
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(children: [
        Icon(Icons.receipt_long_outlined,
            size: 38, color: theme.colorScheme.primary),
        const SizedBox(height: 10),
        const Text('No transactions yet',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(
          'Tap the + button to record your first income or expense.',
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
      ]),
    );
  }
}
