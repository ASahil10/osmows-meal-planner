import 'package:flutter/material.dart';
import 'osmows_db.dart';

class OsmowsMenu extends StatefulWidget {
  const OsmowsMenu({super.key});

  @override
  State<OsmowsMenu> createState() => _OsmowsMenuState();
}

class _OsmowsMenuState extends State<OsmowsMenu> {
  List<Map<String, dynamic>> menu = [];

  @override
  void initState() {
    super.initState();
    loadMenu();
  }

  // Refreshes the menu after changes.
  Future<void> loadMenu() async {
    final items = await OsmowsDB.getMenu();
    if (!mounted) return;

    setState(() {
      menu = items;
    });
  }

  // Opens a form to add or edit food.
  Future<void> foodForm([Map<String, dynamic>? item]) async {
    String name = item?['name'] ?? '';
    String price = item?['price']?.toString() ?? '';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? 'Add Food' : 'Edit Food'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: name,
              decoration: const InputDecoration(labelText: 'Food Name'),
              onChanged: (value) => name = value,
            ),
            TextFormField(
              initialValue: price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Price'),
              onChanged: (value) => price = value,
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
              final cost = double.tryParse(price);

              if (name.trim().isEmpty ||
                  cost == null ||
                  !cost.isFinite ||
                  cost <= 0) {
                return;
              }

              Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved != true || !mounted) return;

    final cost = double.parse(price);

    if (item == null) {
      await OsmowsDB.addFood(name.trim(), cost);
    } else {
      await OsmowsDB.updateFood(item['id'], name.trim(), cost);
    }

    loadMenu();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Osmows Menu'),
        backgroundColor: Colors.orange,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => foodForm(),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 90),
        itemCount: menu.length,
        itemBuilder: (context, index) {
          final item = menu[index];

          return ListTile(
            title: Text(item['name']),
            subtitle: Text('\$${item['price'].toStringAsFixed(2)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => foodForm(item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    await OsmowsDB.deleteFood(item['id']);
                    loadMenu();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}