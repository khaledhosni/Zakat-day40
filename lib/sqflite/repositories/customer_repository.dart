import '../database/app_database.dart';
import '../models/customer.dart';

class CustomerRepository {
  final database = AppDatabase.instance;

  Future<int> insert(Customer customer) async {
    final db = await database.database;

    return db.insert(
      'customers',
      customer.toMap(),
    );
  }

  Future<List<Customer>> getAll() async {
    final db = await database.database;

    final rows = await db.query('customers');

    return rows.map(Customer.fromMap).toList();
  }

  Future<Customer?> getById(int id) async {
    final db = await database.database;

    final rows = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );

    return rows.isEmpty
        ? null
        : Customer.fromMap(rows.first);
  }

  Future<int> update(Customer customer) async {
    final db = await database.database;

    return db.update(
      'customers',
      customer.toMap(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database.database;

    return db.delete(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}