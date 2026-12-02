import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class OsmowsDB {
  static Database? _db;

  // Opens the database or creates it on the first launch.
  static Future<Database> getDatabase() async {
    if (_db != null) {
      return _db!;
    }

    String dbPath = join(await getDatabasesPath(), 'osmows.db');

    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: createDatabase,
    );

    return _db!;
  }

  // Creates the tables and inserts the starting menu.
  static Future<void> createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        budget REAL NOT NULL,
        total REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        price REAL NOT NULL
      )
    ''');

    await seedMenu(db);
  }

  // Adds the default food items when the database is created.
  static Future<void> seedMenu(Database db) async {
    List<Map<String, dynamic>> menu = [
      {'name': 'Chicken on the Rocks', 'price': 12.99},
      {'name': 'Chicken on the Stix', 'price': 12.99},
      {'name': 'Beef on the Rocks', 'price': 14.49},
      {'name': 'Beef on the Stix', 'price': 14.49},
      {'name': 'Chicken Shawarma Wrap', 'price': 9.99},
      {'name': 'Beef Shawarma Wrap', 'price': 10.99},
      {'name': 'Falafel Wrap', 'price': 8.99},
      {'name': 'Chicken Shawarma Salad', 'price': 13.49},
      {'name': 'Falafel on the Rocks', 'price': 11.99},
      {'name': 'Falafel on the Stix', 'price': 11.99},
      {'name': 'Chicken Half and Half', 'price': 13.99},
      {'name': 'Beef Half and Half', 'price': 15.49},
      {'name': 'Greek Salad', 'price': 7.49},
      {'name': 'Fattoush Salad', 'price': 7.99},
      {'name': 'Fries', 'price': 4.49},
      {'name': 'Rice', 'price': 4.49},
      {'name': 'Hummus', 'price': 5.49},
      {'name': 'Pita Bread', 'price': 1.99},
      {'name': 'Soft Drink', 'price': 2.49},
      {'name': 'Bottled Water', 'price': 1.99},
    ];

    for (var item in menu) {
      await db.insert('food_items', item);
    }
  }

  // Gets all food items from the menu table.
  static Future<List<Map<String, dynamic>>> getMenu() async {
    final db = await getDatabase();
    return await db.query('food_items');
  }
  // Saves the plan and its selected food items.
  static Future<void> savePlan(
      String date, double budget, double total,
      List<Map<String, dynamic>> items) async {
    final db = await getDatabase();

    await db.transaction((txn) async {
      int orderId = await txn.insert('order_plans', {
        'date': date,
        'budget': budget,
        'total': total,
      });

      for (var item in items) {
        await txn.insert('order_items', {
          'order_id': orderId,
          'name': item['name'],
          'price': item['price'],
        });
      }
    });
  }
  // Gets all saved plans, newest date first.
  static Future<List<Map<String, dynamic>>> getPlans() async {
    final db = await getDatabase();
    return db.query('order_plans', orderBy: 'date DESC');
  }

// Finds plans for a selected date.
  static Future<List<Map<String, dynamic>>> searchPlans(String date) async {
    final db = await getDatabase();
    return db.query(
      'order_plans',
      where: 'date = ?',
      whereArgs: [date],
    );
  }

// Gets the food items in a saved plan.
  static Future<List<Map<String, dynamic>>> getPlanItems(int id) async {
    final db = await getDatabase();
    return db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [id],
    );
  }
  // Adds a new menu item.
  static Future<void> addFood(String name, double price) async {
    final db = await getDatabase();
    await db.insert('food_items', {
      'name': name,
      'price': price,
    });
  }

// Updates an existing menu item.
  static Future<void> updateFood(int id, String name, double price) async {
    final db = await getDatabase();
    await db.update(
      'food_items',
      {'name': name, 'price': price},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

// Removes a menu item.
  static Future<void> deleteFood(int id) async {
    final db = await getDatabase();
    await db.delete(
      'food_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  // Updates a saved meal plan.
  static Future<void> updatePlan(
      int id, String date, double budget, double total) async {
    final db = await getDatabase();

    await db.update(
      'order_plans',
      {'date': date, 'budget': budget, 'total': total},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

// Deletes a plan and its food items.
  static Future<void> deletePlan(int id) async {
    final db = await getDatabase();

    await db.transaction((txn) async {
      await txn.delete(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [id],
      );

      await txn.delete(
        'order_plans',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }
}