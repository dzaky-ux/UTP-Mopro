
import '../datasources/local/transaction_local_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  final TransactionLocalDataSource _localDataSource;

  TransactionRepository(this._localDataSource);

  // CREATE: Menambahkan transaksi
  Future<void> createTransaction(TransactionModel transaction) async {
    if (transaction.amount <= 0) {
      throw ArgumentError('Jumlah transaksi harus lebih dari 0.');
    }

    if (transaction.title.trim().isEmpty) {
      throw ArgumentError('Nama transaksi tidak boleh kosong.');
    }

    await _localDataSource.insert(transaction);
  }

  // READ: Mengambil semua transaksi
  Future<List<TransactionModel>> getAllTransactions() async {
    final transactions = await _localDataSource.getAll();

    transactions.sort((a, b) => b.date.compareTo(a.date));

    return transactions;
  }

  // READ: Mengambil transaksi berdasarkan ID
  Future<TransactionModel?> getTransactionById(String id) async {
    return _localDataSource.getById(id);
  }

  // UPDATE: Memperbarui transaksi
  Future<void> updateTransaction(TransactionModel transaction) async {
    if (transaction.amount <= 0) {
      throw ArgumentError('Jumlah transaksi harus lebih dari 0.');
    }

    if (transaction.title.trim().isEmpty) {
      throw ArgumentError('Nama transaksi tidak boleh kosong.');
    }

    await _localDataSource.update(transaction);
  }

  // DELETE: Menghapus transaksi
  Future<void> deleteTransaction(String id) async {
    await _localDataSource.delete(id);
  }
}
