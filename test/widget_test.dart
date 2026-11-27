import 'package:flutter_test/flutter_test.dart';
import 'package:saku/data/models/transaction_model.dart';

void main() {
  test('transaction model serializes and restores correctly', () {
    final now = DateTime(2026, 11, 26);
    final transaction = TransactionModel(
      id: 'test-1',
      title: 'Gaji',
      amount: 2500000,
      type: TransactionType.income,
      categoryId: 'Gaji',
      date: now,
      createdAt: now,
      updatedAt: now,
    );
    final restored = TransactionModel.fromMap(transaction.toMap());
    expect(restored.id, 'test-1');
    expect(restored.amount, 2500000);
    expect(restored.type, TransactionType.income);
  });
}
