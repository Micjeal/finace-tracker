import 'package:hive/hive.dart';

part 'expense_model.g.dart';

@HiveType(typeId: 2)
class Expense extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String description;

  @HiveField(3)
  double amount;

  @HiveField(4)
  String currency;

  @HiveField(5)
  DateTime date;

  @HiveField(6)
  String category;

  @HiveField(7)
  String? receiptPath;

  @HiveField(8)
  String? notes;

  @HiveField(9)
  bool isRecurring;

  Expense({
    required this.id,
    required this.userId,
    required this.description,
    required this.amount,
    required this.currency,
    required this.date,
    required this.category,
    this.receiptPath,
    this.notes,
    this.isRecurring = false,
  });
}