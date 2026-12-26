
import 'package:flutter/material.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B5B),
        ),
      ),
      home: const ExpenseHomePage(),
    );
  }
}

// Stores each income or expense transaction.
class ExpenseTransaction {
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final bool isIncome;

  const ExpenseTransaction({
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.isIncome,
  });
}

class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({super.key});

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  int selectedIndex = 0;

  // Sample transactions for the dashboard.
  final List<ExpenseTransaction> transactions = [
    ExpenseTransaction(
      title: 'Monthly Salary',
      category: 'Salary',
      amount: 120000,
      date: DateTime.now().subtract(const Duration(days: 1)),
      isIncome: true,
    ),
    ExpenseTransaction(
      title: 'Freelance Project',
      category: 'Work',
      amount: 35000,
      date: DateTime.now().subtract(const Duration(days: 2)),
      isIncome: true,
    ),
    ExpenseTransaction(
      title: 'Groceries',
      category: 'Food',
      amount: 18000,
      date: DateTime.now().subtract(const Duration(days: 3)),
      isIncome: false,
    ),
    ExpenseTransaction(
      title: 'Transportation',
      category: 'Transport',
      amount: 5000,
      date: DateTime.now().subtract(const Duration(days: 4)),
      isIncome: false,
    ),
    ExpenseTransaction(
      title: 'Internet Subscription',
      category: 'Bills',
      amount: 3500,
      date: DateTime.now().subtract(const Duration(days: 5)),
      isIncome: false,
    ),
  ];

  // Calculates total income.
  double get totalIncome {
    return transactions
        .where((transaction) => transaction.isIncome)
        .fold(0, (total, transaction) => total + transaction.amount);
  }

  // Calculates total expenses.
  double get totalExpenses {
    return transactions
        .where((transaction) => !transaction.isIncome)
        .fold(0, (total, transaction) => total + transaction.amount);
  }

  // Calculates available balance.
  double get balance => totalIncome - totalExpenses;

  // Formats money in Naira.
  String formatMoney(double amount) {
    return '₦${amount.toStringAsFixed(2)}';
  }

  // Formats transaction dates.
  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          selectedIndex == 0
              ? 'Expense Tracker'
              : 'Transactions',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: selectedIndex == 0
          ? buildDashboard()
          : buildTransactionsPage(),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transactions',
          ),
        ],
      ),
    );
  }

  // HOME DASHBOARD
  Widget buildDashboard() {
    final recentTransactions = transactions.take(4).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Here is an overview of your finances.',
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(height: 24),

              // Balance card.
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF176B5B),
                      Color(0xFF104D42),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.account_balance_wallet,
                          color: Colors.white70,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Total Balance',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    Text(
                      formatMoney(balance),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Income minus expenses',
                      style: TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Income and expense summary cards.
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth =
                      (constraints.maxWidth - 12) / 2;

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      buildSummaryCard(
                        title: 'Total Income',
                        amount: totalIncome,
                        icon: Icons.trending_up,
                        color: Colors.green,
                        width: cardWidth,
                      ),
                      buildSummaryCard(
                        title: 'Total Expenses',
                        amount: totalExpenses,
                        icon: Icons.trending_down,
                        color: Colors.red,
                        width: cardWidth,
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 28),

              // Recent transactions heading.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  TextButton(
                    onPressed: () {
                      setState(() {
                        selectedIndex = 1;
                      });
                    },
                    child: const Text('View All'),
                  ),
                ],
              ),

              Text(
                'Sample transactions for demonstration.',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 10),

              ...recentTransactions.map(
                (transaction) =>
                    buildTransactionTile(transaction),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // INCOME AND EXPENSE CARDS
  Widget buildSummaryCard({
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
    required double width,
  }) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: color,
                size: 27,
              ),

              const SizedBox(height: 12),

              Text(
                title,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 5),

              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatMoney(amount),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TRANSACTION LIST ITEM
  Widget buildTransactionTile(
    ExpenseTransaction transaction,
  ) {
    final color = transaction.isIncome
        ? Colors.green
        : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(
            transaction.isIncome
                ? Icons.arrow_downward
                : Icons.arrow_upward,
            color: color,
          ),
        ),

        title: Text(
          transaction.title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),

        subtitle: Text(
          '${transaction.category} • ${formatDate(transaction.date)}',
        ),

        trailing: Text(
          '${transaction.isIncome ? '+' : '-'}${formatMoney(transaction.amount)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ALL TRANSACTIONS SCREEN
  Widget buildTransactionsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'All Transactions',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'View your recorded income and expenses.',
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(height: 20),

              ...transactions.map(
                (transaction) =>
                    buildTransactionTile(transaction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
