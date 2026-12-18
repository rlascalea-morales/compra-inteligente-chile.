import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'shopping_item.dart';

class DataStore {
  DataStore._();
  static final DataStore instance = DataStore._();
  Database? _db;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      join(dbPath, 'compra_inteligente.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE shopping_items(
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            quantity REAL NOT NULL,
            price REAL NOT NULL,
            category TEXT NOT NULL,
            supermarket TEXT NOT NULL,
            purchased INTEGER NOT NULL DEFAULT 0,
            imagePath TEXT,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Database get db {
    final database = _db;
    if (database == null) throw StateError('DataStore no inicializado');
    return database;
  }

  Future<List<ShoppingItem>> getItems() async {
    final rows = await db.query('shopping_items', orderBy: 'createdAt DESC');
    return rows.map(ShoppingItem.fromMap).toList();
  }

  Future<void> addItem(ShoppingItem item) async {
    await db.insert('shopping_items', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateItem(ShoppingItem item) async {
    await db.update('shopping_items', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<void> deleteItem(String id) async {
    await db.delete('shopping_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deletePurchased() async {
    await db.delete('shopping_items', where: 'purchased = ?', whereArgs: [1]);
  }
}
