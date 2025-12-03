import 'package:decimal/decimal.dart';

class Transaction {
  final String id;
  final Decimal originalAmount;
  final String originalCurrency; // ISO 4217
  final Decimal convertedAmount;
  final String convertedCurrency; // User's base currency
  final Decimal exchangeRate;
  final DateTime date;
  final String category;
  final String? note;
  final String? merchant;

  Transaction({
    required this.id,
    required this.originalAmount,
    required this.originalCurrency,
    required this.convertedAmount,
    required this.convertedCurrency,
    required this.exchangeRate,
    required this.date,
    required this.category,
    this.note,
    this.merchant,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      originalAmount: Decimal.parse(json['originalAmount']),
      originalCurrency: json['originalCurrency'],
      convertedAmount: Decimal.parse(json['convertedAmount']),
      convertedCurrency: json['convertedCurrency'],
      exchangeRate: Decimal.parse(json['exchangeRate']),
      date: DateTime.parse(json['date']),
      category: json['category'],
      note: json['note'],
      merchant: json['merchant'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originalAmount': originalAmount.toString(),
      'originalCurrency': originalCurrency,
      'convertedAmount': convertedAmount.toString(),
      'convertedCurrency': convertedCurrency,
      'exchangeRate': exchangeRate.toString(),
      'date': date.toIso8601String(),
      'category': category,
      'note': note,
      'merchant': merchant,
    };
  }
}
