import 'package:hive/hive.dart';

part 'income_model.g.dart';

@HiveType(typeId: 1)
class Income extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String source;

  @HiveField(3)
  double amount;

  @HiveField(4)
  String currency;

  @HiveField(5)
  DateTime date;

  @HiveField(6)
  String category;

  @HiveField(7)
  String? description;

  @HiveField(8)
  bool isRecurring;

  Income({
    required this.id,
    required this.userId,
    required this.source,
    required this.amount,
    required this.currency,
    required this.date,
    required this.category,
    this.description,
    this.isRecurring = false,
  });
}