import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Transaction {
  final String id;
  final String description;
  final double amount;
  final String category;
  final String currency;
  final DateTime date;
  final String type; // 'income' or 'expense'

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.currency,
    required this.date,
    required this.type,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'amount': amount,
    'category': category,
    'currency': currency,
    'date': date.toIso8601String(),
    'type': type,
  };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'],
    description: json['description'],
    amount: json['amount'].toDouble(),
    category: json['category'],
    currency: json['currency'],
    date: DateTime.parse(json['date']),
    type: json['type'],
  );
}

class DataService {
  static const String _transactionsKey = 'transactions';

  static Future<List<Transaction>> getTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getStringList(_transactionsKey) ?? [];
    
    return transactionsJson
        .map((json) => Transaction.fromJson(jsonDecode(json)))
        .toList();
  }

  static Future<void> saveTransaction(Transaction transaction) async {
    final transactions = await getTransactions();
    transactions.add(transaction);
    await _saveTransactions(transactions);
  }

  static Future<void> _saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = transactions
        .map((transaction) => jsonEncode(transaction.toJson()))
        .toList();
    
    await prefs.setStringList(_transactionsKey, transactionsJson);
  }

  static Future<void> deleteTransaction(String id) async {
    final transactions = await getTransactions();
    transactions.removeWhere((t) => t.id == id);
    await _saveTransactions(transactions);
  }

  static Future<void> updateTransaction(Transaction transaction) async {
    final transactions = await getTransactions();
    final index = transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      transactions[index] = transaction;
      await _saveTransactions(transactions);
    }
  }

  static Future<void> addSampleData() async {
    final existingTransactions = await getTransactions();
    if (existingTransactions.isNotEmpty) return;

    final sampleTransactions = [
      Transaction(
        id: '1',
        description: 'Coffee Shop',
        amount: -4.50,
        category: 'Food & Dining',
        currency: 'USD',
        date: DateTime.now().subtract(const Duration(days: 1)),
        type: 'expense',
      ),
      Transaction(
        id: '2',
        description: 'Salary',
        amount: 3000.00,
        category: 'Income',
        currency: 'USD',
        date: DateTime.now().subtract(const Duration(days: 2)),
        type: 'income',
      ),
      Transaction(
        id: '3',
        description: 'Gas Station',
        amount: -45.00,
        category: 'Transportation',
        currency: 'USD',
        date: DateTime.now().subtract(const Duration(days: 3)),
        type: 'expense',
      ),
      Transaction(
        id: '4',
        description: 'Grocery Store',
        amount: -85.30,
        category: 'Food & Dining',
        currency: 'USD',
        date: DateTime.now().subtract(const Duration(days: 4)),
        type: 'expense',
      ),
      Transaction(
        id: '5',
        description: 'Freelance Work',
        amount: 500.00,
        category: 'Income',
        currency: 'USD',
        date: DateTime.now().subtract(const Duration(days: 5)),
        type: 'income',
      ),
    ];

    await _saveTransactions(sampleTransactions);
  }

  static Future<double> getTotalBalance() async {
    final transactions = await getTransactions();
    return transactions.fold<double>(0.0, (sum, transaction) => sum + transaction.amount);
  }

  static Future<double> getMonthlyIncome() async {
    final transactions = await getTransactions();
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    
    return transactions
        .where((t) => t.type == 'income' && t.date.isAfter(startOfMonth))
        .fold<double>(0.0, (sum, transaction) => sum + transaction.amount);
  }

  static Future<double> getMonthlyExpenses() async {
    final transactions = await getTransactions();
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    
    return transactions
        .where((t) => t.type == 'expense' && t.date.isAfter(startOfMonth))
        .fold<double>(0.0, (sum, transaction) => sum + transaction.amount.abs());
  }
}