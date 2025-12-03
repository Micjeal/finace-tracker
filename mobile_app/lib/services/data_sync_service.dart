import 'package:flutter/foundation.dart';
import 'hive_service.dart';

class DataSyncService {
  static Future<void> syncAllData() async {
    try {
      final currentUser = HiveService.getCurrentUser();
      if (currentUser == null) return;

      // Get all user data
      final incomes = HiveService.getUserIncomes(currentUser.id);
      final expenses = HiveService.getUserExpenses(currentUser.id);
      final budgets = HiveService.getUserBudgets(currentUser.id);
      final goals = HiveService.getUserSavingsGoals(currentUser.id);

      debugPrint('Data sync completed:');
      debugPrint('- Incomes: ${incomes.length}');
      debugPrint('- Expenses: ${expenses.length}');
      debugPrint('- Budgets: ${budgets.length}');
      debugPrint('- Goals: ${goals.length}');

      // In a real app, this would sync with cloud storage
      // For now, we just ensure data integrity
      await _validateDataIntegrity();
      
    } catch (e) {
      debugPrint('Data sync error: $e');
    }
  }

  static Future<void> _validateDataIntegrity() async {
    try {
      // Ensure all boxes are properly initialized
      final userBox = HiveService.userBox;
      final incomeBox = HiveService.incomeBox;
      
      debugPrint('User box length: ${userBox.length}');
      debugPrint('Income box length: ${incomeBox.length}');
      
      // Clean up any corrupted data
      final users = userBox.values.toList();
      for (final user in users) {
        if (user.name.isEmpty || user.email.isEmpty) {
          debugPrint('Found corrupted user data, cleaning up...');
          await userBox.delete(user.id);
        }
      }
      
    } catch (e) {
      debugPrint('Data validation error: $e');
    }
  }

  static Future<Map<String, dynamic>> getDataSummary() async {
    try {
      final currentUser = HiveService.getCurrentUser();
      if (currentUser == null) {
        return {
          'user': null,
          'incomes': 0,
          'expenses': 0,
          'budgets': 0,
          'goals': 0,
          'totalIncome': 0.0,
          'totalExpenses': 0.0,
          'netBalance': 0.0,
        };
      }

      final incomes = HiveService.getUserIncomes(currentUser.id);
      final expenses = HiveService.getUserExpenses(currentUser.id);
      final budgets = HiveService.getUserBudgets(currentUser.id);
      final goals = HiveService.getUserSavingsGoals(currentUser.id);

      final totalIncome = incomes.fold(0.0, (sum, income) => sum + income.amount);
      final totalExpenses = expenses.fold(0.0, (sum, expense) => sum + expense.amount);

      return {
        'user': currentUser.name,
        'incomes': incomes.length,
        'expenses': expenses.length,
        'budgets': budgets.length,
        'goals': goals.length,
        'totalIncome': totalIncome,
        'totalExpenses': totalExpenses,
        'netBalance': totalIncome - totalExpenses,
      };
    } catch (e) {
      debugPrint('Error getting data summary: $e');
      return {};
    }
  }

  static Future<void> clearAllUserData() async {
    try {
      final currentUser = HiveService.getCurrentUser();
      if (currentUser == null) return;

      // Clear all user-related data
      final incomes = HiveService.getUserIncomes(currentUser.id);
      final expenses = HiveService.getUserExpenses(currentUser.id);
      final budgets = HiveService.getUserBudgets(currentUser.id);
      final goals = HiveService.getUserSavingsGoals(currentUser.id);

      // Delete all records
      for (final income in incomes) {
        await HiveService.deleteIncome(income.id);
      }
      
      for (final expense in expenses) {
        await HiveService.deleteExpense(expense.id);
      }
      
      for (final budget in budgets) {
        await HiveService.deleteBudget(budget.id);
      }
      
      for (final goal in goals) {
        await HiveService.deleteSavingsGoal(goal.id);
      }

      debugPrint('All user data cleared successfully');
    } catch (e) {
      debugPrint('Error clearing user data: $e');
    }
  }
}