import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class TripBudgetPage extends StatefulWidget {
  const TripBudgetPage({super.key});

  @override
  State<TripBudgetPage> createState() =>
      _TripBudgetPageState();
}

class _TripBudgetPageState
    extends State<TripBudgetPage> {
  final TextEditingController budgetController =
      TextEditingController();

  final TextEditingController transportController =
      TextEditingController();

  final TextEditingController hotelController =
      TextEditingController();

  final TextEditingController foodController =
      TextEditingController();

  final TextEditingController shoppingController =
      TextEditingController();

  final TextEditingController otherController =
      TextEditingController();

  double totalExpense = 0;
  double remainingBudget = 0;
  bool calculated = false;
  bool calculating = false;
  int requestId = 0;

  double getAmount(TextEditingController controller) {
    return double.tryParse(controller.text) ?? 0;
  }

  Future<void> calculateBudget() async {
    final id = ++requestId;
    final amounts = [
      getAmount(budgetController),
      getAmount(transportController),
      getAmount(hotelController),
      getAmount(foodController),
      getAmount(shoppingController),
      getAmount(otherController),
    ];
    setState(() => calculating = true);
    try {
      final result = await compute(calculateBudgetInBackground, amounts);
      if (!mounted || id != requestId) return;
      setState(() {
        totalExpense = result[0];
        remainingBudget = result[1];
        calculated = true;
      });
    } catch (e) {
      if (!mounted || id != requestId) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Calculation failed: $e')),
      );
    } finally {
      if (mounted && id == requestId) {
        setState(() => calculating = false);
      }
    }
  }

  void resetBudget() {
    requestId++;
    calculating = false;
    budgetController.clear();
    transportController.clear();
    hotelController.clear();
    foodController.clear();
    shoppingController.clear();
    otherController.clear();

    setState(() {
      totalExpense = 0;
      remainingBudget = 0;
      calculated = false;
    });
  }

  @override
  void dispose() {
    budgetController.dispose();
    transportController.dispose();
    hotelController.dispose();
    foodController.dispose();
    shoppingController.dispose();
    otherController.dispose();
    super.dispose();
  }

  Widget expenseField(
    String title,
    IconData icon,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
        ),
        decoration: InputDecoration(
          labelText: title,
          prefixIcon: Icon(
            icon,
            color: const Color(0xFF1565C0),
          ),
          prefixText: '₹ ',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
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
        title: const Text('Trip Budget Calculator'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 600,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0),
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.account_balance_wallet,
                        size: 50,
                        color: Colors.white,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Plan Your Travel Budget',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Travel smart, spend wisely!',
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                expenseField(
                  'Total Planned Budget',
                  Icons.wallet,
                  budgetController,
                ),

                expenseField(
                  'Transportation',
                  Icons.directions_bus,
                  transportController,
                ),

                expenseField(
                  'Accommodation',
                  Icons.hotel,
                  hotelController,
                ),

                expenseField(
                  'Food Expenses',
                  Icons.restaurant,
                  foodController,
                ),

                expenseField(
                  'Shopping',
                  Icons.shopping_bag,
                  shoppingController,
                ),

                expenseField(
                  'Other Expenses',
                  Icons.more_horiz,
                  otherController,
                ),

                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: calculating ? null : calculateBudget,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(
                      double.infinity,
                      55,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),
                  child: calculating
                      ? const CircularProgressIndicator()
                      : const Text(
                          'Calculate Budget',
                          style: TextStyle(fontSize: 18),
                        ),
                ),

                const SizedBox(height: 10),

                OutlinedButton(
                  onPressed: resetBudget,
                  child: const Text('Reset'),
                ),

                if (calculated) ...[
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [

                        const Text(
                          'Budget Summary',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const Divider(height: 30),

                        ListTile(
                          leading: const Icon(
                            Icons.money,
                            color: Colors.blue,
                          ),
                          title: const Text(
                            'Total Expenses',
                          ),
                          trailing: Text(
                            '₹${totalExpense.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),

                        ListTile(
                          leading: Icon(
                            Icons.savings,
                            color: remainingBudget >= 0
                                ? Colors.green
                                : Colors.red,
                          ),
                          title: const Text(
                            'Remaining Budget',
                          ),
                          trailing: Text(
                            '₹${remainingBudget.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: remainingBudget >= 0
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight:
                                  FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          remainingBudget >= 0
                              ? 'You are within your budget!'
                              : 'Warning: You exceeded your budget!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: remainingBudget >= 0
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// Pure calculation: no widgets or controllers are passed to compute.
List<double> calculateBudgetInBackground(List<double> amounts) {
  final total = amounts.skip(1).fold<double>(0, (sum, value) => sum + value);
  return [total, amounts.first - total];
}