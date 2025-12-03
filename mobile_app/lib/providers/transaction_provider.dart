import 'package:flutter/foundation.dart';
import '../services/hive_service.dart';
import '../models/expense_model.dart';
import '../models/income_model.dart';

class Transaction {
  final String id;
  final String description;
  final double amount;
  final String category;
  final DateTime date;
  final String type;

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    required this.type,
  });
}

class TransactionProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  bool _isLoading = false;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;

  double get totalBalance => _transactions.fold<double>(0.0, (sum, t) => sum + t.amount);
  
  double get monthlyIncome {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return _transactions
        .where((t) => t.type == 'income' && t.date.isAfter(startOfMonth))
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  double get monthlyExpenses {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return _transactions
        .where((t) => t.type == 'expense' && t.date.isAfter(startOfMonth))
        .fold<double>(0.0, (sum, t) => sum + t.amount.abs());
  }

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final currentUser = HiveService.getCurrentUser();
      if (currentUser != null) {
        final expenses = HiveService.getUserExpenses(currentUser.id);
        final incomes = HiveService.getUserIncomes(currentUser.id);
        
        _transactions = [
          ...expenses.map((e) => Transaction(
            id: e.id,
            description: e.description,
            amount: -e.amount,
            category: e.category,
            date: e.date,
            type: 'expense',
          )),
          ...incomes.map((i) => Transaction(
            id: i.id,
            description: i.description ?? 'Income',
            amount: i.amount,
            category: i.source,
            date: i.date,
            type: 'income',
          )),
        ];
        
        _transactions.sort((a, b) => b.date.compareTo(a.date));
      }
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      final currentUser = HiveService.getCurrentUser();
      if (currentUser != null) {
        if (transaction.type == 'expense') {
          final expense = Expense(
            id: transaction.id,
            userId: currentUser.id,
            amount: transaction.amount.abs(),
            category: transaction.category,
            description: transaction.description,
            date: transaction.date,
            currency: 'UGX',
          );
          await HiveService.saveExpense(expense);
        } else {
          final income = Income(
            id: transaction.id,
            userId: currentUser.id,
            amount: transaction.amount,
            source: transaction.category,
            description: transaction.description,
            date: transaction.date,
            currency: 'UGX',
            category: 'Income',
          );
          await HiveService.saveIncome(income);
        }
        await loadTransactions();
      }
    } catch (e) {
      debugPrint('Error adding transaction: $e');
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      final currentUser = HiveService.getCurrentUser();
      if (currentUser != null) {
        HiveService.deleteExpense(id);
        HiveService.deleteIncome(id);
        await loadTransactions();
      }
    } catch (e) {
      debugPrint('Error deleting transaction: $e');
    }
  }

  List<Transaction> getRecentTransactions({int limit = 5}) {
    final sorted = List<Transaction>.from(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(limit).toList();
  }

  Map<String, double> getCategoryTotals() {
    final Map<String, double> categoryTotals = {};
    for (final transaction in _transactions) {
      if (transaction.type == 'expense') {
        categoryTotals[transaction.category] = 
            (categoryTotals[transaction.category] ?? 0) + transaction.amount.abs();
      }
    }
    return categoryTotals;
  }
}