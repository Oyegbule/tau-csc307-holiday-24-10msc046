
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
  String selectedFilter = 'All';

  // Monthly budget.
  double monthlyBudget = 0;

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

  // New users start with no transactions.
  final List<ExpenseTransaction> transactions = [];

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

  // Calculate current balance.
  double get balance => totalIncome - totalExpenses;

  // Calculate expenses for the current month.
  double get monthlyExpenses {
    final now = DateTime.now();

    return transactions
        .where((transaction) {
          return !transaction.isIncome &&
              transaction.date.month == now.month &&
              transaction.date.year == now.year;
        })
        .fold(
          0,
          (total, transaction) => total + transaction.amount,
        );
  }

  // Filter transactions.
  List<ExpenseTransaction> get filteredTransactions {
    if (selectedFilter == 'Income') {
      return transactions
          .where((transaction) => transaction.isIncome)
          .toList();
    }

    if (selectedFilter == 'Expenses') {
      return transactions
          .where((transaction) => !transaction.isIncome)
          .toList();
    }

    return List<ExpenseTransaction>.from(transactions);
  }

  // Format money.
  String formatMoney(double amount) {
    return '₦${amount.toStringAsFixed(2)}';
  }

  // Format dates.
  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // Display messages.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Set or update monthly budget.
  Future<void> editMonthlyBudget() async {
    final controller = TextEditingController(
      text: monthlyBudget > 0
          ? monthlyBudget.toStringAsFixed(0)
          : '',
    );

    final enteredAmount = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            monthlyBudget > 0
                ? 'Update Monthly Budget'
                : 'Set Monthly Budget',
          ),
          content: TextField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Budget Amount (₦)',
              hintText: 'Enter your monthly budget',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              child: const Text('Save Budget'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (enteredAmount == null || !mounted) {
      return;
    }

    final amount = double.tryParse(enteredAmount);

    if (amount == null ||
        !amount.isFinite ||
        amount <= 0) {
      showMessage('Please enter a valid budget amount.');
      return;
    }

    setState(() {
      monthlyBudget = amount;
    });

    showMessage('Monthly budget updated successfully.');
  }

  // Switch between income and expense.
  void changeTransactionType(bool value) {
    setState(() {
      isIncome = value;
      selectedCategory = value
          ? incomeCategories.first
          : expenseCategories.first;
    });
  }

  // Select transaction date.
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

      selectedFilter = 'All';
      selectedIndex = 1;

      titleController.clear();
      amountController.clear();

      isIncome = false;
      selectedCategory = 'Food';
      selectedDate = DateTime.now();
    });

    showMessage('Transaction added successfully.');
  }

  // Delete transaction and provide Undo.
  void deleteTransaction(ExpenseTransaction transaction) {
    final index = transactions.indexOf(transaction);

    if (index == -1) return;

    setState(() {
      transactions.removeAt(index);
    });

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text('${transaction.title} deleted.'),
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              final restoreIndex = index > transactions.length
                  ? transactions.length
                  : index;

              transactions.insert(
                restoreIndex,
                transaction,
              );
            });
          },
        ),
      ),
    );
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

              // Income and expense cards.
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

              const SizedBox(height: 20),

              // Monthly budget section.
              buildBudgetCard(),

              const SizedBox(height: 28),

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

              if (recentTransactions.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.receipt_long,
                          size: 45,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No transactions yet',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Add your first transaction to start '
                          'tracking your finances.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              selectedIndex = 2;
                            });
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Transaction'),
                        ),
                      ],
                    ),
                  ),
                )
              else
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

  // MONTHLY BUDGET CARD.
  Widget buildBudgetCard() {
    final hasBudget = monthlyBudget > 0;
    final remaining = monthlyBudget - monthlyExpenses;

    final progress = hasBudget
        ? (monthlyExpenses / monthlyBudget)
            .clamp(0.0, 1.0)
            .toDouble()
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Monthly Budget',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: editMonthlyBudget,
                  icon: const Icon(Icons.edit, size: 17),
                  label: Text(
                    hasBudget ? 'Edit' : 'Set Budget',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            if (!hasBudget)
              Text(
                'Set a monthly spending limit to monitor '
                'your expenses.',
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              )
            else ...[
              Text(
                formatMoney(monthlyExpenses),
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Spent out of ${formatMoney(monthlyBudget)}',
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(height: 16),

              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: Colors.grey.shade300,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                remaining >= 0
                    ? '${formatMoney(remaining)} remaining'
                    : 'Over budget by ${formatMoney(-remaining)}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: remaining >= 0
                      ? Colors.green
                      : Colors.red,
                ),
              ),
            ],
          ],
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),

        subtitle: Text(
          '${transaction.category} • ${formatDate(transaction.date)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        trailing: Text(
          '${transaction.isIncome ? '+' : '-'}'
          '${formatMoney(transaction.amount)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // SWIPE-TO-DELETE.
  Widget buildDismissibleTransactionTile(
    ExpenseTransaction transaction,
  ) {
    return Dismissible(
      key: ObjectKey(transaction),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        deleteTransaction(transaction);
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
          size: 28,
        ),
      ),
      child: buildTransactionTile(transaction),
    );
  }

  // ALL TRANSACTIONS SCREEN.
  Widget buildTransactionsPage() {
    final visibleTransactions = filteredTransactions;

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
                'View and manage your income and expenses.',
                style: TextStyle(color: Colors.grey[600]),
              ),

              const SizedBox(height: 20),

              const Text(
                'Filter Transactions',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 10,
                children: ['All', 'Income', 'Expenses'].map(
                  (filter) {
                    return ChoiceChip(
                      label: Text(filter),
                      selected: selectedFilter == filter,
                      onSelected: (_) {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                    );
                  },
                ).toList(),
              ),

              const SizedBox(height: 18),

              Text(
                '${visibleTransactions.length} transaction(s)',
                style: TextStyle(color: Colors.grey[600]),
              ),

              const SizedBox(height: 12),

              if (transactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 50,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text('No transactions yet.'),
                    ],
                  ),
                )
              else if (visibleTransactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Text(
                    'No transactions found in this category.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...visibleTransactions.map(
                  (transaction) =>
                      buildDismissibleTransactionTile(transaction),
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
