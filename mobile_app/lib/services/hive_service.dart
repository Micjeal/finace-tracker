import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import '../models/income_model.dart';
import '../models/expense_model.dart';
import '../models/budget_model.dart';
import '../models/savings_goal_model.dart';

class HiveService {
  static const String userBoxName = 'users';
  static const String incomeBoxName = 'incomes';
  static const String authBoxName = 'auth';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register all adapters
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(IncomeAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(BudgetAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(SavingsGoalAdapter());
    
    // Open all boxes
    await Hive.openBox<User>(userBoxName);
    await Hive.openBox<Income>(incomeBoxName);
    await Hive.openBox<Expense>('expenses');
    await Hive.openBox<Budget>('budgets');
    await Hive.openBox<SavingsGoal>('savings_goals');
    await Hive.openBox(authBoxName);
  }

  static Box<User> get userBox => Hive.box<User>(userBoxName);
  static Box<Income> get incomeBox => Hive.box<Income>(incomeBoxName);
  static Box get authBox => Hive.box(authBoxName);

  static Future<void> saveUser(User user) async {
    await userBox.put(user.id, user);
  }

  static User? getUser(String id) {
    return userBox.get(id);
  }

  static User? getCurrentUser() {
    return userBox.values.where((user) => user.isLoggedIn).firstOrNull;
  }

  static Future<void> saveIncome(Income income) async {
    await incomeBox.put(income.id, income);
  }

  static List<Income> getUserIncomes(String userId) {
    return incomeBox.values.where((income) => income.userId == userId).toList();
  }

  static Future<void> deleteIncome(String id) async {
    await incomeBox.delete(id);
  }

  static Future<void> saveExpense(Expense expense) async {
    await Hive.box<Expense>('expenses').put(expense.id, expense);
  }

  static List<Expense> getUserExpenses(String userId) {
    return Hive.box<Expense>('expenses').values.where((expense) => expense.userId == userId).toList();
  }

  static Future<void> deleteExpense(String id) async {
    await Hive.box<Expense>('expenses').delete(id);
  }

  static Future<void> saveBudget(Budget budget) async {
    await Hive.box<Budget>('budgets').put(budget.id, budget);
  }

  static List<Budget> getUserBudgets(String userId) {
    return Hive.box<Budget>('budgets').values.where((budget) => budget.userId == userId).toList();
  }

  static Future<void> deleteBudget(String id) async {
    await Hive.box<Budget>('budgets').delete(id);
  }

  static Future<void> saveSavingsGoal(SavingsGoal goal) async {
    await Hive.box<SavingsGoal>('savings_goals').put(goal.id, goal);
  }

  static List<SavingsGoal> getUserSavingsGoals(String userId) {
    return Hive.box<SavingsGoal>('savings_goals').values.where((goal) => goal.userId == userId).toList();
  }

  static Future<void> deleteSavingsGoal(String id) async {
    await Hive.box<SavingsGoal>('savings_goals').delete(id);
  }

  static Future<void> updateSavingsGoal(SavingsGoal goal) async {
    await goal.save();
  }

  static Future<void> setPin(String pin) async {
    await authBox.put('pin', pin);
  }

  static String? getPin() {
    return authBox.get('pin');
  }

  static Future<void> setBiometric(bool enabled) async {
    await authBox.put('biometric', enabled);
  }

  static bool getBiometric() {
    return authBox.get('biometric', defaultValue: false);
  }

  static Future<void> logout() async {
    final currentUser = getCurrentUser();
    if (currentUser != null) {
      currentUser.isLoggedIn = false;
      await currentUser.save();
    }
  }
}