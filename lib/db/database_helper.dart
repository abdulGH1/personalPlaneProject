import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/customer.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'customer.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name TEXT,
        last_name TEXT,
        address TEXT,
        dob TEXT
      )
    ''');
  }

  Future<int> insertCustomer(Customer customer) async {
    final dbClient = await db;
    return await dbClient.insert('customers', customer.toMap());
  }

  Future<List<Customer>> getAllCustomers() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query('customers');
    return maps.map((e) => Customer.fromMap(e)).toList();
  }

  Future<int> updateCustomer(Customer customer) async {
    final dbClient = await db;
    return await dbClient.update('customers', customer.toMap(), where: 'id = ?', whereArgs: [customer.id]);
  }

  Future<int> deleteCustomer(int id) async {
    final dbClient = await db;
    return await dbClient.delete('customers', where: 'id = ?', whereArgs: [id]);
  }
}
