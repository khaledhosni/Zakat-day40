import '../database/app_database.dart';
import '../models/product.dart';

class ProductRepository {
  final database = AppDatabase.instance;

  // CREATE
  Future<int> insert(Product product) async {
    final db = await database.database;

    return db.insert(
      'products',
      product.toMap(),
    );
  }

  // READ ALL
  Future<List<Product>> getAll() async {
    final db = await database.database;

    final rows = await db.query('products');

    return rows.map(Product.fromMap).toList();
  }

  // READ BY ID
  Future<Product?> getById(int id) async {
    final db = await database.database;

    final rows = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );

    return rows.isEmpty
        ? null
        : Product.fromMap(rows.first);
  }

  // UPDATE
  Future<int> update(Product product) async {
    final db = await database.database;

    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // DELETE
  Future<int> delete(int id) async {
    final db = await database.database;

    return db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}