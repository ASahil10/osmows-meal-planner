import 'package:flutter/material.dart';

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

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Osmow's Meal Planner"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.black,
      ),
      body: const Center(
        child: Text(
          "Welcome to Osmow's!",
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}