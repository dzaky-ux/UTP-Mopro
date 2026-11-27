import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'core/theme/theme_provider.dart';
import 'data/datasources/local/app_database.dart';
import 'data/datasources/local/transaction_local_datasource.dart';
import 'data/repositories/transaction_repository.dart';
import 'providers/transaction_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();
  final dataSource = TransactionLocalDataSource(AppDatabase.instance);
  final repository = TransactionRepository(dataSource);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider(
          create: (_) => TransactionProvider(repository)..loadTransactions(),
        ),
      ],
      child: const SakuApp(),
    ),
  );
}
