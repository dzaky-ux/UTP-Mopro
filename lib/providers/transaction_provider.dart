
import 'package:flutter/foundation.dart';
import '../data/models/transaction_model.dart';
import '../data/repositories/transaction_repository.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepository _repository;

  TransactionProvider(this._repository);

  List<TransactionModel> _transactions = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<TransactionModel> get transactions =>
      List.unmodifiable(_transactions);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Total pemasukan
  int get totalIncome {
    return _transactions
        .where((transaction) =>
            transaction.type == TransactionType.income)
        .fold(0, (total, transaction) => total + transaction.amount);
  }

  // Total pengeluaran
  int get totalExpense {
    return _transactions
        .where((transaction) =>
            transaction.type == TransactionType.expense)
        .fold(0, (total, transaction) => total + transaction.amount);
  }

  // Saldo dihitung dari seluruh transaksi
  int get balance => totalIncome - totalExpense;

  // Mengambil data transaksi
  Future<void> loadTransactions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions = await _repository.getAllTransactions();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menambahkan transaksi
  Future<void> addTransaction(TransactionModel transaction) async {
    await _repository.createTransaction(transaction);
    await loadTransactions();
  }

  // Memperbarui transaksi
  Future<void> updateTransaction(TransactionModel transaction) async {
    await _repository.updateTransaction(transaction);
    await loadTransactions();
  }

  // Menghapus transaksi
  Future<void> removeTransaction(String id) async {
    await _repository.deleteTransaction(id);
    await loadTransactions();
  }

  // Mengambil transaksi berdasarkan ID
  Future<TransactionModel?> getTransactionById(String id) {
    return _repository.getTransactionById(id);
  }

  // Mengambil transaksi berdasarkan jenis
  List<TransactionModel> getTransactionsByType(
    TransactionType type,
  ) {
    return _transactions
        .where((transaction) => transaction.type == type)
        .toList();
  }
}
