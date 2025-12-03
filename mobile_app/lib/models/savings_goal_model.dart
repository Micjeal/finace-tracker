import 'package:hive/hive.dart';

part 'savings_goal_model.g.dart';

@HiveType(typeId: 4)
class SavingsGoal extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String name;

  @HiveField(3)
  double targetAmount;

  @HiveField(4)
  double currentAmount;

  @HiveField(5)
  String currency;

  @HiveField(6)
  DateTime targetDate;

  @HiveField(7)
  String? description;

  @HiveField(8)
  String category;

  @HiveField(9)
  DateTime createdAt;

  SavingsGoal({
    required this.id,
    required this.userId,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0.0,
    required this.currency,
    required this.targetDate,
    this.description,
    required this.category,
    required this.createdAt,
  });

  double get progressPercentage => targetAmount > 0 ? (currentAmount / targetAmount * 100).clamp(0, 100) : 0;
  bool get isCompleted => currentAmount >= targetAmount;
  double get remainingAmount => (targetAmount - currentAmount).clamp(0, double.infinity);
}