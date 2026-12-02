import 'package:flutter/material.dart';
import 'osmows_db.dart';

class SavedPlans extends StatefulWidget {
  const SavedPlans({super.key});

  @override
  State<SavedPlans> createState() => _SavedPlansState();
}

class _SavedPlansState extends State<SavedPlans> {
  List<Map<String, dynamic>> plans = [];

  @override
  void initState() {
    super.initState();
    loadPlans();
  }

  // Loads all saved meal plans.
  Future<void> loadPlans() async {
    final results = await OsmowsDB.getPlans();

    if (!mounted) return;

    setState(() {
      plans = results;
    });
  }

  // Searches for plans using a selected date.
  Future<void> searchByDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date == null) return;

    final results = await OsmowsDB.searchPlans(
      date.toString().split(' ')[0],
    );

    if (!mounted) return;

    setState(() {
      plans = results;
    });
  }

  // Shows the food items saved in a plan.
  Future<void> viewPlan(int id) async {
    final items = await OsmowsDB.getPlanItems(id);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Meal Plan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: items.map((item) {
              return ListTile(
                title: Text(item['name']),
                trailing: Text(
                  '\$${item['price'].toStringAsFixed(2)}',
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // Changes the date and budget of a saved plan.
  Future<void> editPlan(Map<String, dynamic> plan) async {
    String budget = plan['budget'].toString();
    DateTime date = DateTime.parse(plan['date']);

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Meal Plan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: budget,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Budget'),
                onChanged: (value) => budget = value,
              ),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );

                  if (picked != null && context.mounted) {
                    setDialogState(() {
                      date = picked;
                    });
                  }
                },
                child: Text(date.toString().split(' ')[0]),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final amount = double.tryParse(budget);

                if (amount == null ||
                    !amount.isFinite ||
                    amount < plan['total']) {
                  return;
                }

                Navigator.pop(context, true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved != true || !mounted) return;

    await OsmowsDB.updatePlan(
      plan['id'],
      date.toString().split(' ')[0],
      double.parse(budget),
      (plan['total'] as num).toDouble(),
    );

    loadPlans();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Plans'),
        backgroundColor: Colors.orange,
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: searchByDate,
                child: const Text('Search Date'),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: loadPlans,
                child: const Text('Show All'),
              ),
            ],
          ),
          Expanded(
            child: plans.isEmpty
                ? const Center(child: Text('No meal plans found.'))
                : ListView.builder(
              itemCount: plans.length,
              itemBuilder: (context, index) {
                final plan = plans[index];

                return ListTile(
                  title: Text(plan['date']),
                  subtitle: Text(
                    'Budget: \$${plan['budget'].toStringAsFixed(2)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('\$${plan['total'].toStringAsFixed(2)}'),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => editPlan(plan),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await OsmowsDB.deletePlan(plan['id']);
                          loadPlans();
                        },
                      ),
                    ],
                  ),
                  onTap: () => viewPlan(plan['id']),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}