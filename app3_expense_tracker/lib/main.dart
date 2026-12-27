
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

// Stores each transaction.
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
  State<ExpenseHomePage> createState() =>
      _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  int selectedIndex = 0;

  // Add transaction form controllers.
  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController amountController =
      TextEditingController();

  bool isIncome = false;

  String selectedCategory = 'Food';

  DateTime selectedDate = DateTime.now();

  final List<String> incomeCategories = [
    'Salary',
    'Business',
    'Freelance',
    'Gift',
    'Other',
  ];

  final List<String> expenseCategories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Education',
    'Health',
    'Entertainment',
    'Other',
  ];

  // Sample transactions.
  final List<ExpenseTransaction> transactions = [
    ExpenseTransaction(
      title: 'Monthly Salary',
      category: 'Salary',
      amount: 120000,
      date: DateTime.now().subtract(
        const Duration(days: 1),
      ),
      isIncome: true,
    ),
    ExpenseTransaction(
      title: 'Freelance Project',
      category: 'Work',
      amount: 35000,
      date: DateTime.now().subtract(
        const Duration(days: 2),
      ),
      isIncome: true,
    ),
    ExpenseTransaction(
      title: 'Groceries',
      category: 'Food',
      amount: 18000,
      date: DateTime.now().subtract(
        const Duration(days: 3),
      ),
      isIncome: false,
    ),
    ExpenseTransaction(
      title: 'Transportation',
      category: 'Transport',
      amount: 5000,
      date: DateTime.now().subtract(
        const Duration(days: 4),
      ),
      isIncome: false,
    ),
    ExpenseTransaction(
      title: 'Internet Subscription',
      category: 'Bills',
      amount: 3500,
      date: DateTime.now().subtract(
        const Duration(days: 5),
      ),
      isIncome: false,
    ),
  ];

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  // Calculate total income.
  double get totalIncome {
    return transactions
        .where((transaction) => transaction.isIncome)
        .fold(
          0,
          (total, transaction) => total + transaction.amount,
        );
  }

  // Calculate total expenses.
  double get totalExpenses {
    return transactions
        .where((transaction) => !transaction.isIncome)
        .fold(
          0,
          (total, transaction) => total + transaction.amount,
        );
  }

  // Calculate available balance.
  double get balance => totalIncome - totalExpenses;

  String formatMoney(double amount) {
    return '₦${amount.toStringAsFixed(2)}';
  }

  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // Show a message.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Change between income and expense categories.
  void changeTransactionType(bool value) {
    setState(() {
      isIncome = value;
      selectedCategory = value
          ? incomeCategories.first
          : expenseCategories.first;
    });
  }

  // Open the date picker.
  Future<void> selectTransactionDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  // Save a new transaction.
  void saveTransaction() {
    final title = titleController.text.trim();
    final amount = double.tryParse(
      amountController.text.trim(),
    );

    if (title.isEmpty) {
      showMessage('Please enter a transaction title.');
      return;
    }

    if (amount == null ||
        !amount.isFinite ||
        amount <= 0) {
      showMessage('Please enter a valid amount.');
      return;
    }

    setState(() {
      transactions.insert(
        0,
        ExpenseTransaction(
          title: title,
          category: selectedCategory,
          amount: amount,
          date: selectedDate,
          isIncome: isIncome,
        ),
      );

      selectedIndex = 1;

      titleController.clear();
      amountController.clear();

      isIncome = false;
      selectedCategory = 'Food';
      selectedDate = DateTime.now();
    });

    showMessage('Transaction added successfully.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: selectedIndex == 2
            ? IconButton(
                onPressed: () {
                  setState(() {
                    selectedIndex = 1;
                  });
                },
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        title: Text(
          selectedIndex == 0
              ? 'Expense Tracker'
              : selectedIndex == 1
                  ? 'Transactions'
                  : 'Add Transaction',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: selectedIndex == 0
          ? buildDashboard()
          : selectedIndex == 1
              ? buildTransactionsPage()
              : buildAddTransactionPage(),

      bottomNavigationBar: selectedIndex == 2
          ? null
          : NavigationBar(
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

      floatingActionButton: selectedIndex == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                setState(() {
                  selectedIndex = 2;
                });
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Transaction'),
            ),
    );
  }

  // HOME DASHBOARD.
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
                style: TextStyle(color: Colors.grey[600]),
              ),

              const SizedBox(height: 24),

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

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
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

  // INCOME AND EXPENSE SUMMARY CARDS.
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
              Icon(icon, color: color, size: 27),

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

  // TRANSACTION LIST ITEM.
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

  // ALL TRANSACTIONS SCREEN.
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
                style: TextStyle(color: Colors.grey[600]),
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

  // ADD TRANSACTION SCREEN.
  Widget buildAddTransactionPage() {
    final categories = isIncome
        ? incomeCategories
        : expenseCategories;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'New Transaction',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Enter the details of your transaction.',
                style: TextStyle(color: Colors.grey[600]),
              ),

              const SizedBox(height: 25),

              const Text(
                'Transaction Type',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    label: Text('Income'),
                    icon: Icon(Icons.trending_up),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text('Expense'),
                    icon: Icon(Icons.trending_down),
                  ),
                ],
                selected: {isIncome},
                onSelectionChanged: (selection) {
                  changeTransactionType(selection.first);
                },
              ),

              const SizedBox(height: 22),

              const Text(
                'Transaction Title',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Groceries',
                  prefixIcon: Icon(Icons.edit),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Amount (₦)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  hintText: 'Enter amount',
                  prefixIcon: Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Category',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCategory = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 22),

              const Text(
                'Transaction Date',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: selectTransactionDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(formatDate(selectedDate)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),

              const SizedBox(height: 30),

              FilledButton.icon(
                onPressed: saveTransaction,
                icon: const Icon(Icons.save),
                label: const Text('Save Transaction'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(17),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
