import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/transaction_model.dart';
import '../../../providers/transaction_provider.dart';
import '../../home/screens/home_screen.dart';
import '../widgets/monthly_cashflow_chart.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final theme = Theme.of(context);
    final now = DateTime.now();
    final month = provider.transactions
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .toList();
    final income = month
        .where((t) => t.type == TransactionType.income)
        .fold<int>(0, (sum, t) => sum + t.amount);
    final expense = month
        .where((t) => t.type == TransactionType.expense)
        .fold<int>(0, (sum, t) => sum + t.amount);
    final net = income - expense;
    final savingsRate = income == 0 ? 0.0 : net / income;
    final categories = <String, int>{};
    for (final transaction in month.where(
      (t) => t.type == TransactionType.expense,
    )) {
      categories[transaction.categoryId] =
          (categories[transaction.categoryId] ?? 0) + transaction.amount;
    }
    final topCategories = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              children: [
                Text('FINANCIAL REPORT',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w700,
                    )),
                const SizedBox(height: 6),
                Text('Your insights',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    )),
                const SizedBox(height: 4),
                Text('A clearer picture of your financial habits.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    )),
                const SizedBox(height: 22),
                LayoutBuilder(builder: (context, constraints) {
                  final cards = [
                    _InsightCard(
                      title: 'Income',
                      value: rupiah(income),
                      icon: Icons.south_west_rounded,
                      tint: AppColors.income,
                    ),
                    _InsightCard(
                      title: 'Expenses',
                      value: rupiah(expense),
                      icon: Icons.north_east_rounded,
                      tint: AppColors.expense,
                    ),
                    _InsightCard(
                      title: 'Net cash flow',
                      value: rupiah(net),
                      icon: Icons.swap_vert_rounded,
                      tint: theme.colorScheme.primary,
                    ),
                  ];
                  if (constraints.maxWidth < 650) {
                    return Column(children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        cards[i],
                        if (i != cards.length - 1) const SizedBox(height: 10),
                      ],
                    ]);
                  }
                  return Row(children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      Expanded(child: cards[i]),
                      if (i != cards.length - 1) const SizedBox(width: 12),
                    ],
                  ]);
                }),
                const SizedBox(height: 26),
                Text('Monthly cash flow',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    )),
                const SizedBox(height: 4),
                Text('Compare your income and expenses month by month.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    )),
                const SizedBox(height: 12),
                MonthlyCashflowChart(
                  transactions: provider.transactions,
                  height: 245,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Savings rate',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          )),
                      const SizedBox(height: 8),
                      Text('${(savingsRate * 100).toStringAsFixed(1)}%',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          )),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          minHeight: 9,
                          value: savingsRate.clamp(0.0, 1.0),
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        income == 0
                            ? 'Add an income transaction to calculate your savings rate.'
                            : net < 0
                                ? 'Your expenses are higher than your income this month.'
                                : 'The percentage of income remaining after expenses this month.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Top spending categories',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    )),
                const SizedBox(height: 12),
                if (topCategories.isEmpty)
                  const _InsightEmpty()
                else
                  ...topCategories.take(5).map((entry) {
                    final ratio = expense == 0 ? 0.0 : entry.value / expense;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: theme.colorScheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          Row(children: [
                            Expanded(
                              child: Text(entry.key,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                            ),
                            Text(rupiah(entry.value),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                          ]),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              minHeight: 7,
                              value: ratio,
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerHighest,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text('${(ratio * 100).toStringAsFixed(1)}%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                )),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.tint,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(children: [
        CircleAvatar(
          backgroundColor: tint.withValues(alpha: .13),
          child: Icon(icon, color: tint),
        ),
        const SizedBox(width: 11),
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
                child: Text(value,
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

class _InsightEmpty extends StatelessWidget {
  const _InsightEmpty();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: const Text('No expense data yet for this month.'),
      );
}
