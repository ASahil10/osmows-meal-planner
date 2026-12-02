import 'package:flutter/material.dart';
import 'osmows_db.dart';
import 'saved_osmows_plans.dart';
import 'osmows_menu.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Osmow's Meal Planner",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> menu = [];
  List<Map<String, dynamic>> selectedItems = [];

  final budgetController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  double total = 0;

  @override
  void initState() {
    super.initState();
    loadMenu();
  }

  @override
  void dispose() {
    budgetController.dispose();
    super.dispose();
  }

  // Loads the menu from SQLite.
  Future<void> loadMenu() async {
    final items = await OsmowsDB.getMenu();

    if (!mounted) return;

    setState(() {
      menu = items;
    });
  }

  // Opens the calendar to select an order date.
  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // Checks the budget before adding a food item.
  void selectItem(Map<String, dynamic> item, bool selected) {
    double budget = double.tryParse(budgetController.text) ?? 0;
    double price = (item['price'] as num).toDouble();

    if (selected) {
      if (!budget.isFinite || budget <= 0 || total + price > budget + 0.000001) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Selection exceeds your daily budget."),
          ),
        );
        return;
      }

      setState(() {
        selectedItems.add(item);
        total += price;
      });
    } else {
      setState(() {
        selectedItems.removeWhere((food) => food['id'] == item['id']);
        total -= price;

        if (selectedItems.isEmpty) total = 0;
      });
    }
  }

  // Saves the current meal plan.
  Future<void> saveOrder() async {
    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select some food first.')),
      );
      return;
    }

    await OsmowsDB.savePlan(
      selectedDate.toString().split(' ')[0],
      double.parse(budgetController.text),
      total,
      List.of(selectedItems),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Meal plan saved!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Osmow's Meal Planner"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SavedPlans(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.restaurant_menu),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const OsmowsMenu(),
                ),
              );

              if (!mounted) return;

              setState(() {
                selectedItems.clear();
                total = 0;
              });

              loadMenu();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: budgetController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Daily Budget',
                prefixText: '\$',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  selectedItems.clear();
                  total = 0;
                });
              },
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Date: ${selectedDate.toString().split(' ')[0]}',
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: pickDate,
                child: const Text('Pick Date'),
              ),
            ],
          ),

          const Divider(),

          Expanded(
            child: ListView.builder(
              itemCount: menu.length,
              itemBuilder: (context, index) {
                final item = menu[index];

                return CheckboxListTile(
                  title: Text(item['name']),
                  subtitle: Text(
                    '\$${item['price'].toStringAsFixed(2)}',
                  ),
                  value: selectedItems.any((food) => food['id'] == item['id']),
                  onChanged: (value) {
                    selectItem(item, value == true);
                  },
                );
              },
            ),
          ),

          const Divider(),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Total: \$${total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          ElevatedButton(
            onPressed: saveOrder,
            child: const Text('Save Meal Plan'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}