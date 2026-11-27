
import 'package:sembast/sembast.dart';

import '../../models/transaction_model.dart';
import 'app_database.dart';

class TransactionLocalDataSource {
  final AppDatabase _appDatabase;

  TransactionLocalDataSource(this._appDatabase);

  final StoreRef<String, Map<String, dynamic>> _store =
      stringMapStoreFactory.store('transactions');

  Future<void> insert(TransactionModel transaction) async {
    final db = await _appDatabase.database;

    await _store.record(transaction.id).put(
      db,
      transaction.toMap(),
    );
  }

  Future<List<TransactionModel>> getAll() async {
    final db = await _appDatabase.database;

    final records = await _store.find(db);

    return records
        .map((record) => TransactionModel.fromMap(record.value))
        .toList();
  }

  Future<TransactionModel?> getById(String id) async {
    final db = await _appDatabase.database;

    final record = await _store.record(id).get(db);

    if (record == null) return null;

    return TransactionModel.fromMap(record);
  }

  Future<void> update(TransactionModel transaction) async {
    final db = await _appDatabase.database;

    await _store.record(transaction.id).put(
      db,
      transaction.toMap(),
    );
  }

  Future<void> delete(String id) async {
    final db = await _appDatabase.database;

    await _store.record(id).delete(db);
  }
}
