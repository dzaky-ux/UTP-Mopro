import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/transaction_model.dart';
import '../../../features/home/screens/home_screen.dart';
import '../../../providers/transaction_provider.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});
  @override Widget build(BuildContext context) {
    final tx = context.watch<TransactionProvider>().transactions;
    final now = DateTime.now();
    final month = tx.where((t) => t.type == TransactionType.expense && t.date.year == now.year && t.date.month == now.month).toList();
    final total = month.fold<int>(0, (s, t) => s + t.amount);
    final groups = <String, int>{};
    for (final t in month) { groups[t.categoryId] = (groups[t.categoryId] ?? 0) + t.amount; }
    final sorted = groups.entries.toList()..sort((a,b) => b.value.compareTo(a.value));
    return Scaffold(backgroundColor: Colors.transparent, body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: ListView(padding: const EdgeInsets.all(22), children: [
      Text('BUDGET PLANNER', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.primary, letterSpacing: 1.6)), const SizedBox(height: 6), Text('Spending overview', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('TOTAL SPENT THIS MONTH', style: Theme.of(context).textTheme.labelSmall), const SizedBox(height: 10), Text(rupiah(total), style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 5), Text('${month.length} expense transactions recorded') ])),
      const SizedBox(height: 24), Text('Spending by category', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 12),
      if (sorted.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('Belum ada pengeluaran bulan ini. Catat transaksi untuk melihat ringkasan kategori.')))
      else ...sorted.map((e) { final ratio = total == 0 ? 0.0 : e.value / total; return Card(margin: const EdgeInsets.only(bottom: 10), child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [Row(children: [Expanded(child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600))), Text(rupiah(e.value), style: const TextStyle(fontWeight: FontWeight.bold))]), const SizedBox(height: 10), ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: ratio, minHeight: 8)), const SizedBox(height: 6), Align(alignment: Alignment.centerRight, child: Text('${(ratio*100).toStringAsFixed(1)}%', style: Theme.of(context).textTheme.bodySmall))]))); }),
    ])))));
  }
}
