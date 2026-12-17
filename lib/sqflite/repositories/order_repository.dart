import '../database/app_database.dart';

class OrderRepository {
  final database = AppDatabase.instance;

  // CREATE ORDER
  Future<int> createOrder({
    required int customerId,
    required int productId,
    required int quantity,
  }) async {
    final db = await database.database;

    return db.transaction((txn) async {
      final products = await txn.query(
        'products',
        where: 'id = ?',
        whereArgs: [productId],
      );

      if (products.isEmpty) {
        throw Exception('Product not found');
      }

      final price = products.first['price'];

      return txn.insert('orders', {
        'customer_id': customerId,
        'product_id': productId,
        'quantity': quantity,
        'unit_price': price,
      });
    });
  }

  // GET ORDERS WITH CUSTOMER AND PRODUCT DETAILS
  Future<List<Map<String, dynamic>>> getAll() async {
    final db = await database.database;

    return db.rawQuery('''
      SELECT
        o.id,
        c.name AS customer_name,
        p.name AS product_name,
        o.quantity,
        o.unit_price,
        o.quantity * o.unit_price AS total
      FROM orders o
      INNER JOIN customers c
        ON o.customer_id = c.id
      INNER JOIN products p
        ON o.product_id = p.id
      ORDER BY o.id DESC
    ''');
  }

  // UPDATE QUANTITY
  Future<int> updateQuantity(int id, int quantity) async {
    final db = await database.database;

    return db.update(
      'orders',
      {'quantity': quantity},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE ORDER
  Future<int> delete(int id) async {
    final db = await database.database;

    return db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}