import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/hive_service.dart';

class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddAccountDialog(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Consumer<TransactionProvider>(
            builder: (context, provider, child) {
              final currentUser = HiveService.getCurrentUser();
              final totalIncome = currentUser != null 
                  ? HiveService.getUserIncomes(currentUser.id).fold(0.0, (sum, i) => sum + i.amount)
                  : 0.0;
              final totalExpenses = currentUser != null
                  ? HiveService.getUserExpenses(currentUser.id).fold(0.0, (sum, e) => sum + e.amount)
                  : 0.0;
              final totalBalance = totalIncome - totalExpenses;
              
              return Column(
                children: [
                  _buildAccountCard(
                    context,
                    'Main Account',
                    'Primary Account',
                    totalBalance,
                    Icons.account_balance,
                    totalBalance >= 0 ? Colors.blue : Colors.red,
                    syncStatus: 'Live sync',
                  ),
                  _buildAccountCard(
                    context,
                    'Cash Wallet',
                    'Wallet',
                    150.00,
                    Icons.account_balance_wallet,
                    Colors.green,
                    syncStatus: 'Manual entry',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard(
    BuildContext context,
    String name,
    String type,
    double balance,
    IconData icon,
    Color color, {
    required String syncStatus,
    bool isCrypto = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(type),
            const SizedBox(height: 4),
            Text(
              syncStatus,
              style: TextStyle(
                fontSize: 12,
                color: syncStatus.contains('Pending') ? Colors.orange : Colors.grey,
              ),
            ),
          ],
        ),
        trailing: Text(
          isCrypto ? '${balance.toStringAsFixed(4)} BTC' : '\$${balance.abs().toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: balance < 0 ? Colors.red : Colors.green,
          ),
        ),
        onTap: () => _showAccountDetails(context, name),
      ),
    );
  }

  void _showAddAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.account_balance),
              title: const Text('Bank Account'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('Credit Card'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Cash Wallet'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.currency_bitcoin),
              title: const Text('Crypto Wallet'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showAccountDetails(BuildContext context, String accountName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AccountDetailsPage(accountName: accountName),
      ),
    );
  }
}

class AccountDetailsPage extends StatelessWidget {
  final String accountName;

  const AccountDetailsPage({super.key, required this.accountName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(accountName),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Current Balance',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Consumer<TransactionProvider>(
                  builder: (context, provider, child) {
                    final currentUser = HiveService.getCurrentUser();
                    final totalIncome = currentUser != null 
                        ? HiveService.getUserIncomes(currentUser.id).fold(0.0, (sum, i) => sum + i.amount)
                        : 0.0;
                    final totalExpenses = currentUser != null
                        ? HiveService.getUserExpenses(currentUser.id).fold(0.0, (sum, e) => sum + e.amount)
                        : 0.0;
                    final balance = totalIncome - totalExpenses;
                    
                    return Text(
                      '\$${balance.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Pending', style: TextStyle(color: Colors.white70)),
                        const Text('\$-125.50', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Available', style: TextStyle(color: Colors.white70)),
                        const Text('\$2,325.25', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Recent Transactions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Consumer<TransactionProvider>(
                  builder: (context, provider, child) {
                    final currentUser = HiveService.getCurrentUser();
                    final incomes = currentUser != null ? HiveService.getUserIncomes(currentUser.id) : <dynamic>[];
                    final expenses = currentUser != null ? HiveService.getUserExpenses(currentUser.id) : <dynamic>[];
                    
                    final allTransactions = <dynamic>[];
                    allTransactions.addAll(incomes.map((i) => {'type': 'income', 'data': i}));
                    allTransactions.addAll(expenses.map((e) => {'type': 'expense', 'data': e}));
                    allTransactions.sort((a, b) => b['data'].date.compareTo(a['data'].date));
                    final transactions = allTransactions.take(10).toList();
                    
                    if (transactions.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('No transactions yet', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                      );
                    }
                    
                    return Column(
                      children: transactions.map((transaction) {
                        final isExpense = transaction['type'] == 'expense';
                        final data = transaction['data'];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isExpense 
                                  ? Colors.red.withOpacity(0.1) 
                                  : Colors.green.withOpacity(0.1),
                              child: Icon(
                                isExpense ? Icons.remove : Icons.add,
                                color: isExpense ? Colors.red : Colors.green,
                              ),
                            ),
                            title: Text(isExpense ? data.description : data.source),
                            subtitle: Text(data.category),
                            trailing: Text(
                              '${isExpense ? '-' : '+'}\$${data.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: isExpense ? Colors.red : Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}