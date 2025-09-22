import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:onmyway/features/chatbot/chatbot_page.dart';
import 'expense_service.dart';
import 'expense_model.dart';

class BudgetTrackerPage extends StatefulWidget {
  const BudgetTrackerPage({super.key});

  @override
  State<BudgetTrackerPage> createState() => _BudgetTrackerPageState();
}

class _BudgetTrackerPageState extends State<BudgetTrackerPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  String _selectedCategory = 'Food';
  final ExpenseService _expenseService = ExpenseService();
  double _budgetLimit = 500.0;
  AnimationController? _animationController;
  Animation<double>? _fadeAnimation;

  final List<String> _categories = ['Food', 'Transport', 'Accommodation', 'Other'];

  final Map<String, Color> _categoryColors = {
    'Food': Colors.blue,
    'Transport': Colors.green,
    'Accommodation': Colors.orange,
    'Other': Colors.purple,
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = CurvedAnimation(parent: _animationController!, curve: Curves.easeIn);
    _animationController?.forward();
    _loadBudgetLimit();
  }

  Future<void> _loadBudgetLimit() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _budgetLimit = prefs.getDouble('budget_limit') ?? 500.0;
    });
  }

  Future<void> _saveBudgetLimit(double limit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('budget_limit', limit);
    setState(() {
      _budgetLimit = limit;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Budget limit set to ₹${limit.toStringAsFixed(2)}")),
    );
  }

  void _showBudgetLimitDialog() {
    _budgetController.text = _budgetLimit.toStringAsFixed(0);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.account_balance_wallet, color: Colors.teal),
            SizedBox(width: 8),
            Text("Set Budget Limit"),
          ],
        ),
        content: TextField(
          controller: _budgetController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: "Budget Limit (₹)",
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              double? limit = double.tryParse(_budgetController.text);
              if (limit != null && limit > 0) {
                HapticFeedback.lightImpact();
                _saveBudgetLimit(limit);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Please enter a valid budget limit")),
                );
              }
            },
            child: Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> _addExpense() async {
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter an amount")),
      );
      return;
    }
    double amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter a valid amount")),
      );
      return;
    }

    HapticFeedback.lightImpact();
    await _expenseService.addExpense(_selectedCategory, amount);
    _amountController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Expense added successfully")),
    );
  }

  Future<void> _deleteExpense(String? id) async {
    if (id == null) return;
    HapticFeedback.lightImpact();
    await _expenseService.deleteExpense(id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Expense deleted")),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _budgetController.dispose();
    _animationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:
      false, // ✅ Prevents background shrinking when keyboard opens
      appBar: AppBar(
        backgroundColor: Colors.teal,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.account_balance_wallet, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Budget Tracker",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: Colors.white),
            onPressed: _showBudgetLimitDialog,
            tooltip: 'Set Budget Limit',
          ),
        ],
      ),
      body: Stack(
        children: [
          // ✅ Fixed background image
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.2),
                BlendMode.darken,
              ),
              child: Image.asset(
                'assets/images/bg2.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation!,
              child: StreamBuilder<List<Expense>>(
                stream: _expenseService.getExpenses(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator(color: Colors.teal));
                  }

                  final expenses = snapshot.data ?? [];
                  Map<String, double> dataMap = {};
                  double totalSpent = 0;
                  for (var e in expenses) {
                    totalSpent += e.amount;
                    dataMap[e.category] = (dataMap[e.category] ?? 0) + e.amount;
                  }

                  return SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Budget Tracker",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1C1C1C),
                          ),
                        ),
                        SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "Total Spent",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1C1C1C),
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "₹${totalSpent.toStringAsFixed(2)} / ₹${_budgetLimit.toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00A6FB),
                                ),
                              ),
                              SizedBox(height: 12),
                              LinearProgressIndicator(
                                value: _budgetLimit > 0 ? totalSpent / _budgetLimit : 0,
                                minHeight: 8,
                                backgroundColor: Colors.grey[300],
                                color: _budgetLimit > 0 && totalSpent / _budgetLimit > 0.8
                                    ? Color(0xFFFF6B6B)
                                    : Color(0xFF00A6FB),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              SizedBox(height: 8),
                              Text(
                                _budgetLimit > 0
                                    ? "${((totalSpent / _budgetLimit) * 100).toStringAsFixed(1)}% of budget used"
                                    : "Set a budget to track usage",
                                style: TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              DropdownButton<String>(
                                value: _selectedCategory,
                                items: _categories
                                    .map((e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e),
                                ))
                                    .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedCategory = value ?? 'Food';
                                  });
                                },
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _amountController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: "Amount (₹)",
                                    border: OutlineInputBorder(),
                                    filled: true,
                                    fillColor: Colors.white,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.add_circle, color: Colors.green),
                                onPressed: _addExpense,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        if (dataMap.isEmpty)
                          Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              "Start tracking your expenses! Add your first expense above.",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          )
                        else
                          PieChart(
                            dataMap: dataMap,
                            chartType: ChartType.ring,
                            chartRadius: MediaQuery.of(context).size.width / 2.5,
                            colorList: dataMap.keys
                                .map((cat) => _categoryColors[cat] ?? Colors.grey)
                                .toList(),
                            animationDuration: Duration(milliseconds: 800),
                            legendOptions: LegendOptions(
                              showLegends: true,
                              legendPosition: LegendPosition.bottom,
                            ),
                            chartValuesOptions: ChartValuesOptions(
                              showChartValuesInPercentage: true,
                              chartValueStyle: TextStyle(color: Colors.black87),
                            ),
                          ),
                        SizedBox(height: 16),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: expenses.length,
                          itemBuilder: (context, index) {
                            final e = expenses[index];
                            return Dismissible(
                              key: Key(e.id),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => _deleteExpense(e.id),
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: EdgeInsets.only(right: 16),
                                child: Icon(Icons.delete, color: Colors.white),
                              ),
                              child: Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                    _categoryColors[e.category] ?? Colors.grey,
                                    child: Text(e.category[0],
                                        style: TextStyle(color: Colors.white)),
                                  ),
                                  title: Text(e.category),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text("₹${e.amount.toStringAsFixed(2)}"),
                                      IconButton(
                                        icon: Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _deleteExpense(e.id),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => ChatbotPage())),
        backgroundColor: Colors.teal,
        child: Icon(Icons.chat, color: Colors.white),
        tooltip: 'Budget Tips',
      ),
    );
  }
}
