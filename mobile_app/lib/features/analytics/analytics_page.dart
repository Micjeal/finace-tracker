import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/hive_service.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Insights'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildInsightsCard(context),
          const SizedBox(height: 16),
          _buildForecastCard(context),
          const SizedBox(height: 16),
          _buildSpendingTrendsCard(context),
          const SizedBox(height: 16),
          _buildCategoryBreakdownCard(context),
        ],
      ),
    );
  }

  Widget _buildInsightsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                const Text(
                  'AI Insights',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInsightItem(
              '📈 You spent 18% more on food this month vs last month.',
              'Consider meal planning to reduce dining out expenses.',
            ),
            const Divider(),
            _buildInsightItem(
              '💡 Your transportation costs are 25% below average.',
              'Great job on keeping commute expenses low!',
            ),
            const Divider(),
            _buildInsightItem(
              '⚠️ You\'re approaching your entertainment budget limit.',
              'You have \$15 left for the rest of the month.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightItem(String insight, String suggestion) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            insight,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            suggestion,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForecastCard(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final currentUser = HiveService.getCurrentUser();
        final monthlyIncome = currentUser != null 
            ? HiveService.getUserIncomes(currentUser.id)
                .where((i) => i.date.month == DateTime.now().month)
                .fold(0.0, (sum, i) => sum + i.amount)
            : 0.0;
        final monthlyExpenses = currentUser != null
            ? HiveService.getUserExpenses(currentUser.id)
                .where((e) => e.date.month == DateTime.now().month)
                .fold(0.0, (sum, e) => sum + e.amount)
            : 0.0;
        final currentBalance = monthlyIncome - monthlyExpenses;
        final savingsRate = monthlyIncome > 0 ? ((monthlyIncome - monthlyExpenses) / monthlyIncome * 100) : 0.0;
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.trending_up,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Monthly Overview',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildForecastItem(
                        'Net Balance',
                        '\$${currentBalance.toStringAsFixed(0)}',
                        currentBalance >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                    Expanded(
                      child: _buildForecastItem(
                        'Monthly Income',
                        'UGX ${_formatAmount(monthlyIncome)}',
                        Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildForecastItem(
                        'Monthly Expenses',
                        'UGX ${_formatAmount(monthlyExpenses)}',
                        Colors.orange,
                      ),
                    ),
                    Expanded(
                      child: _buildForecastItem(
                        'Savings Rate',
                        '${savingsRate.toStringAsFixed(1)}%',
                        savingsRate >= 20 ? Colors.green : savingsRate >= 10 ? Colors.orange : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildForecastItem(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingTrendsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Spending Trends (Last 6 Months)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                          if (value.toInt() < months.length) {
                            return Text(months[value.toInt()]);
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        const FlSpot(0, 3200),
                        const FlSpot(1, 2800),
                        const FlSpot(2, 3500),
                        const FlSpot(3, 3100),
                        const FlSpot(4, 3800),
                        const FlSpot(5, 3600),
                      ],
                      isCurved: true,
                      color: Theme.of(context).colorScheme.primary,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdownCard(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final currentUser = HiveService.getCurrentUser();
        final expenses = currentUser != null ? HiveService.getUserExpenses(currentUser.id) : <dynamic>[];
        final categoryTotals = <String, double>{};
        for (final expense in expenses) {
          categoryTotals[expense.category] = (categoryTotals[expense.category] ?? 0) + expense.amount;
        }
        final totalExpenses = categoryTotals.values.fold<double>(0.0, (sum, amount) => sum + amount);
        
        if (categoryTotals.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Category Breakdown',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 32),
                  Icon(Icons.pie_chart, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No expense data available',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          );
        }
        
        final colors = [Colors.blue, Colors.orange, Colors.green, Colors.purple, Colors.red, Colors.teal];
        final entries = categoryTotals.entries.toList();
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Category Breakdown',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 150,
                        child: PieChart(
                          PieChartData(
                            sections: entries.asMap().entries.map((entry) {
                              final index = entry.key;
                              final categoryEntry = entry.value;
                              final percentage = (categoryEntry.value / totalExpenses * 100);
                              
                              return PieChartSectionData(
                                value: categoryEntry.value,
                                color: colors[index % colors.length],
                                title: '${percentage.toStringAsFixed(0)}%',
                                radius: 50,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: entries.asMap().entries.map((entry) {
                          final index = entry.key;
                          final categoryEntry = entry.value;
                          
                          return _buildLegendItem(
                            categoryEntry.key,
                            colors[index % colors.length],
                            'UGX ${_formatAmount(categoryEntry.value)}',
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toStringAsFixed(0);
  }

  Widget _buildLegendItem(String label, Color color, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  amount,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}