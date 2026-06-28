import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart'; // 1. Imported Hive database

void main() async {
  // 2. Ensure Flutter layout bindings are ready before database starts
  WidgetsFlutterBinding.ensureInitialized();

  // 3. Initialize Hive local storage engine inside the phone
  await Hive.initFlutter();

  // 4. Open a virtual storage box container named 'transactions_box'
  await Hive.openBox('transactions_box');

  runApp(const ExpenseTrackerApp());
}

// ==========================================================================
// LANGUAGE TRANSLATION DICTIONARY
// ==========================================================================
final Map<String, Map<String, String>> localizedValues = {
  'en': {
    'app_title': 'Expense Tracker',
    'total_balance': 'Total Balance',
    'income': 'Income',
    'expense': 'Expense',
    'breakdown': 'Category Breakdown',
    'search_hint': 'Search transactions...',
    'history': 'Transactions History',
    'no_matching_results': 'No results match your requirements!',
    'add_tx_title': 'Add Transaction',
    'amount': 'Amount',
    'description': 'Description',
    'category': 'Category',
    'save_btn': 'Save Transaction',
    'form_error': 'Please complete all form fields before saving!',
    'all_pill': 'All',
    'delete_confirm_title': 'Delete Transaction',
    'delete_confirm_msg': 'Are you sure you want to permanently delete this transaction?',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'choose_date': 'Choose Date',
    'selected_date': 'Selected Date',
    'splash_subtitle': 'Smart Personal Finance Manager',
  },
  'am': {
    'app_title': 'የወጪ መከታተያ',
    'total_balance': 'ጠቅላላ ቀሪ ሂሳብ',
    'income': 'ገቢ',
    'expense': 'ወጪ',
    'breakdown': 'የወጪ ምድብ ዝርዝር',
    'search_hint': 'ግብይቶችን ይፈልጉ...',
    'history': 'የግብይት ታሪክ',
    'no_matching_results': 'እርስዎ የፈለጉትን የሚያሟላ ውጤት አልተገኘም!',
    'add_tx_title': 'ግብይት ያክሉ',
    'amount': 'የገንዘብ መጠን',
    'description': 'መግለጫ',
    'category': 'ምድብ',
    'save_btn': 'ግብይቱን አስቀምጥ',
    'form_error': 'እባክዎ ከማስቀመጥዎ በፊት ሁሉንም ቅጾች ያሟሉ!',
    'all_pill': 'ሁሉም',
    'delete_confirm_title': 'ግብይቱን ሰርዝ',
    'delete_confirm_msg': 'ይህንን ግይት በቋሚነት መሰረዝ እንደሚፈልጉ እርግጠኛ ነዎት?',
    'cancel': 'ሰርዝ',
    'delete': 'አጥፋ',
    'choose_date': 'ቀን ይምረጡ',
    'selected_date': 'የተመረጠው ቀን',
    'splash_subtitle': 'ብልህ የግል ገንዘብ አስተዳዳሪ',
  }
};

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      // NEW UI POLISH: App now starts directly on the Splash View
      home: const SplashScreen(),
    );
  }
}

// ==========================================================================
// NEW: IMMERSIVE APP SPLASH SCREEN COMPONENT
// ==========================================================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Delays the device threads for 2.5 seconds before popping and sliding into the dashboard
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal.shade400, Colors.teal.shade800],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Prominent Glowing App Icon Ring
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24, width: 2),
              ),
              child: const Icon(
                Icons.account_balance_wallet,
                size: 80,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Expense Tracker',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              localizedValues['en']!['splash_subtitle']!,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 48),
            // Clean dynamic loading indicator bar matching styling themes
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================================================
// DATA MODEL FOR TRANSACTIONS
// ==========================================================================
class Transaction {
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;

  Transaction({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.isIncome = false,
  });
}

// ==========================================================================
// MAIN HOME SCREEN
// ==========================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _myBox = Hive.box('transactions_box');
  List<Transaction> _userTransactions = [];

  String _searchQuery = '';
  String _selectedFilter = 'All';
  String _currentLanguage = 'en';

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  void _loadTransactions() {
    final dynamic savedData = _myBox.get('transactions_list');

    if (savedData != null) {
      setState(() {
        _userTransactions = (savedData as List).map((item) {
          return Transaction(
            title: item['title'] ?? 'Untitled',
            amount: (item['amount'] as num?)?.toDouble() ?? 0.0,
            category: item['category'] ?? 'General',
            date: item['date'] != null ? DateTime.parse(item['date']) : DateTime.now(),
            isIncome: item['isIncome'] ?? false,
          );
        }).toList();
      });
    }
  }

  void _addNewTransaction(String title, double amount, String category, bool isIncome, DateTime chosenDate) {
    final newTx = Transaction(
      title: title,
      amount: amount,
      category: category,
      date: chosenDate,
      isIncome: isIncome,
    );

    setState(() {
      _userTransactions.add(newTx);
    });

    final dataToSave = _userTransactions.map((tx) => {
      'title': tx.title,
      'amount': tx.amount,
      'category': tx.category,
      'date': tx.date.toIso8601String(),
      'isIncome': tx.isIncome,
    }).toList();

    _myBox.put('transactions_list', dataToSave);
  }

  void _deleteTransaction(Transaction targetTx) {
    final executionIndex = _userTransactions.indexOf(targetTx);
    if (executionIndex == -1) return;

    setState(() {
      _userTransactions.removeAt(executionIndex);
    });

    final dataToSave = _userTransactions.map((tx) => {
      'title': tx.title,
      'amount': tx.amount,
      'category': tx.category,
      'date': tx.date.toIso8601String(),
      'isIncome': tx.isIncome,
    }).toList();

    _myBox.put('transactions_list', dataToSave);
  }

  List<Transaction> get _filteredTransactions {
    return _userTransactions.where((tx) {
      final matchesSearch = tx.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final isAllFilter = _selectedFilter == 'All' || _selectedFilter == 'ሁሉም';
      final matchesCategory = isAllFilter || tx.category == _selectedFilter;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final currentListDisplay = _filteredTransactions;
    final strings = localizedValues[_currentLanguage]!;

    final allPossiblePills = [strings['all_pill']!, 'Food', 'Transport', 'Shopping', 'Salary', 'Investment', 'Freelance', 'Gift'];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(strings['app_title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Removes the default back arrow since splash screen exits fully
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: DropdownButton<String>(
              value: _currentLanguage,
              underline: const SizedBox(),
              icon: const Icon(Icons.language, color: Colors.teal),
              items: const [
                DropdownMenuItem(value: 'en', child: Text('EN', style: TextStyle(fontWeight: FontWeight.bold))),
                DropdownMenuItem(value: 'am', child: Text('አማ', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _currentLanguage = newValue;
                    _selectedFilter = localizedValues[_currentLanguage]!['all_pill']!;
                  });
                }
              },
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BalanceCard(transactions: _userTransactions, langCode: _currentLanguage),
              const SizedBox(height: 20),

              CategoryAnalytics(transactions: _userTransactions, langCode: _currentLanguage),
              const SizedBox(height: 24),

              TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: strings['search_hint']!,
                  prefixIcon: const Icon(Icons.search, color: Colors.teal),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: allPossiblePills.length,
                  itemBuilder: (context, index) {
                    final currentPillName = allPossiblePills[index];
                    final isPillSelected = _selectedFilter == currentPillName;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(currentPillName),
                        selected: isPillSelected,
                        selectedColor: Colors.teal,
                        labelStyle: TextStyle(
                          color: isPillSelected ? Colors.white : Colors.black87,
                          fontWeight: isPillSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = currentPillName;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              Text(
                strings['history']!,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              currentListDisplay.isEmpty
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Text(strings['no_matching_results']!, style: const TextStyle(color: Colors.grey)),
                ),
              )
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: currentListDisplay.length,
                itemBuilder: (context, index) {
                  final tx = currentListDisplay[index];

                  IconData categoryIcon = Icons.monetization_on;
                  Color categoryColor = Colors.grey;

                  switch (tx.category) {
                    case 'Food':
                      categoryIcon = Icons.fastfood;
                      categoryColor = Colors.orangeAccent;
                      break;
                    case 'Transport':
                      categoryIcon = Icons.directions_car;
                      categoryColor = Colors.blueAccent;
                      break;
                    case 'Shopping':
                      categoryIcon = Icons.shopping_bag;
                      categoryColor = Colors.purpleAccent;
                      break;
                    case 'Salary':
                      categoryIcon = Icons.work;
                      categoryColor = Colors.green;
                      break;
                    case 'Investment':
                      categoryIcon = Icons.trending_up;
                      categoryColor = Colors.teal;
                      break;
                    case 'Freelance':
                      categoryIcon = Icons.computer;
                      categoryColor = Colors.indigo;
                      break;
                    case 'Gift':
                      categoryIcon = Icons.card_giftcard;
                      categoryColor = Colors.pinkAccent;
                      break;
                  }

                  return Dismissible(
                    key: Key(tx.date.toIso8601String() + tx.title),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (direction) async {
                      return await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(strings['delete_confirm_title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                          content: Text(strings['delete_confirm_msg']!),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: Text(strings['cancel']!, style: const TextStyle(color: Colors.grey)),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                              child: Text(strings['delete']!),
                            ),
                          ],
                        ),
                      );
                    },
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20.0),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.delete, color: Colors.white, size: 28),
                    ),
                    onDismissed: (direction) {
                      _deleteTransaction(tx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('"${tx.title}" removed!')),
                      );
                    },
                    child: Card(
                      elevation: 0,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: categoryColor.withOpacity(0.15),
                          child: Icon(categoryIcon, color: categoryColor),
                        ),
                        title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${tx.category} • ${tx.date.day}/${tx.date.month}/${tx.date.year}'),
                        trailing: Text(
                          tx.isIncome
                              ? '+${tx.amount.toStringAsFixed(2)} ብር'
                              : '-${tx.amount.toStringAsFixed(2)} ብር',
                          style: TextStyle(
                            color: tx.isIncome ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddTransactionScreen(
                onAddTransaction: _addNewTransaction,
                langCode: _currentLanguage,
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ==========================================================================
// THE ANALYTICS WITH AN INTEGRATED CUSTOM BAR CHART GRAPH ENGINE
// ==========================================================================
class CategoryAnalytics extends StatelessWidget {
  final List<Transaction> transactions;
  final String langCode;

  const CategoryAnalytics({super.key, required this.transactions, required this.langCode});

  @override
  Widget build(BuildContext context) {
    final strings = localizedValues[langCode]!;
    Map<String, double> categoryTotals = {};
    double totalSpendSum = 0.0;

    for (var tx in transactions) {
      if (!tx.isIncome) {
        categoryTotals[tx.category] = (categoryTotals[tx.category] ?? 0.0) + tx.amount;
        totalSpendSum += tx.amount;
      }
    }

    if (categoryTotals.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings['breakdown']!,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 24,
                child: Row(
                  children: categoryTotals.entries.map((entry) {
                    final category = entry.key;
                    final amount = entry.value;
                    final percentageFactor = totalSpendSum > 0 ? (amount / totalSpendSum) : 0.0;

                    Color blockColor = Colors.grey;
                    switch (category) {
                      case 'Food': blockColor = Colors.orangeAccent; break;
                      case 'Transport': blockColor = Colors.blueAccent; break;
                      case 'Shopping': blockColor = Colors.purpleAccent; break;
                      case 'Salary': blockColor = Colors.green; break;
                      case 'Investment': blockColor = Colors.teal; break;
                      case 'Freelance': blockColor = Colors.indigo; break;
                      case 'Gift': blockColor = Colors.pinkAccent; break;
                    }

                    if (percentageFactor == 0) return const SizedBox.shrink();

                    return Expanded(
                      flex: (percentageFactor * 100).round(),
                      child: Container(
                        color: blockColor,
                        child: Center(
                          child: percentageFactor > 0.12
                              ? Text(
                            '${(percentageFactor * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 20),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categoryTotals.length,
              itemBuilder: (context, index) {
                String category = categoryTotals.keys.elementAt(index);
                double total = categoryTotals[category]!;
                double progressFactor = totalSpendSum > 0 ? total / totalSpendSum : 0.0;

                Color progressColor = Colors.grey;
                switch (category) {
                  case 'Food': progressColor = Colors.orangeAccent; break;
                  case 'Transport': progressColor = Colors.blueAccent; break;
                  case 'Shopping': progressColor = Colors.purpleAccent; break;
                  case 'Salary': progressColor = Colors.green; break;
                  case 'Investment': progressColor = Colors.teal; break;
                  case 'Freelance': progressColor = Colors.indigo; break;
                  case 'Gift': progressColor = Colors.pinkAccent; break;
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: progressColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          category,
                          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                        ),
                      ),
                      Text(
                        '${total.toStringAsFixed(2)} ብር (${(progressFactor * 100).toStringAsFixed(0)}%)',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================================================
// DYNAMIC UI CARD COMPONENTS
// ==========================================================================
class BalanceCard extends StatelessWidget {
  final List<Transaction> transactions;
  final String langCode;

  const BalanceCard({super.key, required this.transactions, required this.langCode});

  @override
  Widget build(BuildContext context) {
    final strings = localizedValues[langCode]!;
    double totalIncome = 0.0;
    double totalExpense = 0.0;

    for (var tx in transactions) {
      if (tx.isIncome) {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }

    double currentBalance = 5000.00 + totalIncome - totalExpense;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal, Colors.teal.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            strings['total_balance']!,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            '${currentBalance.toStringAsFixed(2)} ብር',
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IncomeExpenseSummary(
                icon: Icons.arrow_downward,
                color: Colors.green,
                title: strings['income']!,
                amount: totalIncome,
              ),
              IncomeExpenseSummary(
                icon: Icons.arrow_upward,
                color: Colors.red,
                title: strings['expense']!,
                amount: totalExpense,
              ),
            ],
          )
        ],
      ),
    );
  }
}

class IncomeExpenseSummary extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final double amount;

  const IncomeExpenseSummary({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: Colors.white24,
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(
              '${amount.toStringAsFixed(2)} ብር',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}

// ==========================================================================
// FIXED INPUT FORM SCREEN WITH DATE PICKER COMPONENT
// ==========================================================================
class AddTransactionScreen extends StatefulWidget {
  final Function(String, double, String, bool, DateTime) onAddTransaction;
  final String langCode;

  const AddTransactionScreen({super.key, required this.onAddTransaction, required this.langCode});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedCategory;
  bool _isIncome = false;

  DateTime _selectedDate = DateTime.now();

  final List<String> _expenseCategories = ['Food', 'Transport', 'Shopping'];
  final List<String> _incomeCategories = ['Salary', 'Investment', 'Freelance', 'Gift'];

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() {
        _selectedDate = pickedDate;
      });
    });
  }

  void _submitData() {
    final strings = localizedValues[widget.langCode]!;
    final enteredDescription = _descriptionController.text.trim();
    final enteredAmount = double.tryParse(_amountController.text) ?? 0.0;

    if (enteredDescription.isEmpty || enteredAmount <= 0 || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings['form_error']!),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    widget.onAddTransaction(
      enteredDescription,
      enteredAmount,
      _selectedCategory!,
      _isIncome,
      _selectedDate,
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = localizedValues[widget.langCode]!;
    List<String> currentCategoryList = _isIncome ? _incomeCategories : _expenseCategories;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings['add_tx_title']!),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text(strings['expense']!)),
                      selected: !_isIncome,
                      selectedColor: Colors.red.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: !_isIncome ? Colors.red : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _isIncome = false;
                            _selectedCategory = null;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text(strings['income']!)),
                      selected: _isIncome,
                      selectedColor: Colors.green.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: _isIncome ? Colors.green : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _isIncome = true;
                            _selectedCategory = null;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: strings['amount']!,
                  border: const OutlineInputBorder(),
                  prefixText: 'ብር ',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: strings['description']!,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                key: ValueKey(_isIncome),
                decoration: InputDecoration(
                  labelText: strings['category']!,
                  border: const OutlineInputBorder(),
                ),
                value: _selectedCategory,
                items: currentCategoryList.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${strings['selected_date']!}: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                    TextButton.icon(
                      onPressed: _presentDatePicker,
                      icon: const Icon(Icons.calendar_month, color: Colors.teal),
                      label: Text(
                        strings['choose_date']!,
                        style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(strings['save_btn']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}