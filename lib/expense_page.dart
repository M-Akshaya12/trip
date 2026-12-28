import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ExpensePage extends StatefulWidget {
  const ExpensePage({super.key});

  @override
  State<ExpensePage> createState() => _ExpensePageState();
}

class _ExpensePageState extends State<ExpensePage> {
  final budgetController = TextEditingController();
  final nameController = TextEditingController();
  final amountController = TextEditingController();

  String category = 'Transportation';
  double budget = 0;

  List<Map<String, dynamic>> expenses = [];

  final categories = [
    'Transportation',
    'Accommodation',
    'Food',
    'Shopping',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      budget = prefs.getDouble('expenseBudget') ?? 0;
      budgetController.text = budget.toStringAsFixed(0);

      final saved = prefs.getString('expenses');

      if (saved != null) {
        expenses = List<Map<String, dynamic>>.from(
          jsonDecode(saved).map(
            (item) => Map<String, dynamic>.from(item),
          ),
        );
      }
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble('expenseBudget', budget);
    await prefs.setString(
      'expenses',
      jsonEncode(expenses),
    );
  }

  double get totalExpenses {
    return expenses.fold(
      0,
      (sum, item) => sum + (item['amount'] as num).toDouble(),
    );
  }

  void setBudget() {
    final value = double.tryParse(budgetController.text);

    if (value == null || value < 0) return;

    setState(() {
      budget = value;
    });

    saveData();
  }

  void addExpense() {
    final name = nameController.text.trim();
    final amount = double.tryParse(amountController.text);

    if (name.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid expense details'),
        ),
      );
      return;
    }

    setState(() {
      expenses.add({
        'name': name,
        'amount': amount,
        'category': category,
      });

      nameController.clear();
      amountController.clear();
    });

    saveData();
  }

  void deleteExpense(int index) {
    setState(() {
      expenses.removeAt(index);
    });

    saveData();
  }

  Widget summaryCard(
    String title,
    double amount,
    Color color,
  ) {
    return Expanded(
      child: Card(
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(title),
              const SizedBox(height: 10),
              Text(
                '₹${amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        title: const Text('Travel Expense Tracker'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                summaryCard(
                  'Budget',
                  budget,
                  Colors.blue.shade100,
                ),
                summaryCard(
                  'Expenses',
                  totalExpenses,
                  Colors.orange.shade100,
                ),
                summaryCard(
                  'Remaining',
                  budget - totalExpenses,
                  Colors.green.shade100,
                ),
              ],
            ),

            const SizedBox(height: 20),

            TextField(
              controller: budgetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total Trip Budget',
                prefixText: '₹ ',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: setBudget,
              child: const Text('Set Budget'),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Expense Name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Expense Amount',
                prefixText: '₹ ',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: categories.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    category = value;
                  });
                }
              },
            ),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: addExpense,
              icon: const Icon(Icons.add),
              label: const Text('Add Expense'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Expense History',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            if (expenses.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('No expenses added yet'),
              ),

            ...expenses.asMap().entries.map((entry) {
              final index = entry.key;
              final expense = entry.value;

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.currency_rupee),
                  ),
                  title: Text(expense['name']),
                  subtitle: Text(expense['category']),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('₹${expense['amount']}'),
                      IconButton(
                        onPressed: () => deleteExpense(index),
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    budgetController.dispose();
    nameController.dispose();
    amountController.dispose();
    super.dispose();
  }
}