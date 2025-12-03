import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 3)
class Budget extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String category;

  @HiveField(3)
  double limit;

  @HiveField(4)
  String currency;

  @HiveField(5)
  DateTime startDate;

  @HiveField(6)
  DateTime endDate;

  @HiveField(7)
  bool alertEnabled;

  @HiveField(8)
  double alertThreshold;

  Budget({
    required this.id,
    required this.userId,
    required this.category,
    required this.limit,
    required this.currency,
    required this.startDate,
    required this.endDate,
    this.alertEnabled = true,
    this.alertThreshold = 0.8,
  });
}