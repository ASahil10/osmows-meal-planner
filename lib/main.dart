import 'package:flutter/material.dart';
import 'osmows_db.dart';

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

  @override
  void initState() {
    super.initState();
    loadMenu();
  }

  // Loads the food items from the database.
  Future<void> loadMenu() async {
    final items = await OsmowsDB.getMenu();

    if (!mounted) return;

    setState(() {
      menu = items;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Osmow's Meal Planner"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.black,
      ),
      body: ListView.builder(
        itemCount: menu.length,
        itemBuilder: (context, index) {
          final item = menu[index];

          return ListTile(
            title: Text(item['name']),
            trailing: Text(
              '\$${item['price'].toStringAsFixed(2)}',
            ),
          );
        },
      ),
    );
  }
}