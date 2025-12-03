import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/hive_service.dart';

class BudgetsPage extends StatelessWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Budgets & Goals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddBudgetDialog(context),
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Budgets'),
                Tab(text: 'Goals'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildBudgetsTab(context),
                  _buildGoalsTab(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetsTab(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final currentUser = HiveService.getCurrentUser();
        final expenses = currentUser != null ? HiveService.getUserExpenses(currentUser.id) : <dynamic>[];
        final categoryTotals = <String, double>{};
        for (final expense in expenses) {
          if (expense.date.month == DateTime.now().month) {
            categoryTotals[expense.category] = (categoryTotals[expense.category] ?? 0) + expense.amount;
          }
        }
        final budgets = {
          'Food & Dining': 800.0,
          'Transportation': 300.0,
          'Entertainment': 200.0,
          'Shopping': 500.0,
        };
        
        if (categoryTotals.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_balance_wallet, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No spending data yet', style: TextStyle(color: Colors.grey)),
                SizedBox(height: 8),
                Text('Add some transactions to see your budgets', 
                     style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          );
        }
        
        return ListView(
          padding: const EdgeInsets.all(16),
          children: budgets.entries.map((entry) {
            final category = entry.key;
            final budget = entry.value;
            final spent = categoryTotals[category] ?? 0.0;
            final isNearLimit = spent / budget > 0.9;
            
            return _buildBudgetCard(
              context,
              category,
              budget,
              spent,
              _getCategoryIcon(category),
              _getCategoryColor(category),
              isNearLimit: isNearLimit,
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildGoalsTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildGoalCard(
          context,
          'Emergency Fund',
          5000.0,
          3200.0,
          DateTime(2024, 12, 31),
          Icons.security,
          Colors.green,
        ),
        _buildGoalCard(
          context,
          'Vacation',
          2000.0,
          800.0,
          DateTime(2024, 8, 15),
          Icons.flight,
          Colors.blue,
        ),
        _buildGoalCard(
          context,
          'New Car',
          15000.0,
          4500.0,
          DateTime(2025, 6, 1),
          Icons.directions_car,
          Colors.red,
        ),
      ],
    );
  }

  Widget _buildBudgetCard(
    BuildContext context,
    String category,
    double budget,
    double spent,
    IconData icon,
    Color color, {
    bool isNearLimit = false,
  }) {
    final progress = spent / budget;
    final remaining = budget - spent;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.1),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${spent.toStringAsFixed(0)} of \$${budget.toStringAsFixed(0)}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                if (isNearLimit)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Near Limit',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                isNearLimit ? Colors.orange : color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Remaining: \$${remaining.toStringAsFixed(2)}',
              style: TextStyle(
                color: remaining < 50 ? Colors.red : Colors.grey[600],
                fontWeight: remaining < 50 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(
    BuildContext context,
    String goalName,
    double targetAmount,
    double currentAmount,
    DateTime deadline,
    IconData icon,
    Color color,
  ) {
    final progress = currentAmount / targetAmount;
    final remaining = targetAmount - currentAmount;
    final daysLeft = deadline.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.1),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goalName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${currentAmount.toStringAsFixed(0)} of \$${targetAmount.toStringAsFixed(0)}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$daysLeft days left',
                      style: TextStyle(
                        color: daysLeft < 30 ? Colors.orange : Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Remaining: \$${remaining.toStringAsFixed(2)}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  'Save \$${(remaining / daysLeft).toStringAsFixed(2)}/day',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBudgetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Monthly Budget'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.flag),
              title: const Text('Savings Goal'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food & Dining':
        return Icons.restaurant;
      case 'Transportation':
        return Icons.directions_car;
      case 'Entertainment':
        return Icons.movie;
      case 'Shopping':
        return Icons.shopping_bag;
      default:
        return Icons.category;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food & Dining':
        return Colors.orange;
      case 'Transportation':
        return Colors.blue;
      case 'Entertainment':
        return Colors.purple;
      case 'Shopping':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}