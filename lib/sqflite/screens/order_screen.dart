
import 'package:material_ui/material_ui.dart';
import '../models/product.dart';
import '../models/customer.dart';
import '../repositories/product_repository.dart';
import '../repositories/customer_repository.dart';
import '../repositories/order_repository.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() =>
      _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final orderRepository = OrderRepository();
  final productRepository = ProductRepository();
  final customerRepository = CustomerRepository();

  List<Product> products = [];
  List<Customer> customers = [];
  List<Map<String, dynamic>> orders = [];

  int? selectedProductId;
  int? selectedCustomerId;

  int quantity = 1;

  double get total {
    for (final product in products) {
      if (product.id == selectedProductId) {
        return product.price * quantity;
      }
    }

    return 0;
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final productData = await productRepository.getAll();
    final customerData = await customerRepository.getAll();
    final orderData = await orderRepository.getAll();

    if (!mounted) return;

    setState(() {
      products = productData;
      customers = customerData;
      orders = orderData;

      if (!products.any((p) => p.id == selectedProductId)) {
        selectedProductId =
        products.isEmpty ? null : products.first.id;
      }

      if (!customers.any((c) => c.id == selectedCustomerId)) {
        selectedCustomerId =
        customers.isEmpty ? null : customers.first.id;
      }
    });
  }

  Future<void> createOrder() async {
    if (selectedCustomerId == null ||
        selectedProductId == null) {
      return;
    }

    await orderRepository.createOrder(
      customerId: selectedCustomerId!,
      productId: selectedProductId!,
      quantity: quantity,
    );

    if (!mounted) return;

    setState(() {
      quantity = 1;
    });

    await loadData();
  }

  Future<void> deleteOrder(int id) async {
    await orderRepository.delete(id);
    await loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Orders"),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    "Create Order",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Customer Dropdown
                  DropdownButtonFormField<int>(
                    initialValue: selectedCustomerId,
                    decoration: const InputDecoration(
                      labelText: "Customer",
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                    items: customers.map((customer) {
                      return DropdownMenuItem<int>(
                        value: customer.id,
                        child: Text(customer.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCustomerId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // Product Dropdown
                  DropdownButtonFormField<int>(
                    initialValue: selectedProductId,
                    decoration: const InputDecoration(
                      labelText: "Product",
                      prefixIcon: Icon(Icons.shopping_bag),
                      border: OutlineInputBorder(),
                    ),
                    items: products.map((product) {
                      return DropdownMenuItem<int>(
                        value: product.id,
                        child: Text(product.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedProductId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // Quantity
                  Row(
                    children: [
                      const Text("Quantity"),
                      const Spacer(),
                      IconButton(
                        onPressed: quantity > 1
                            ? () {
                          setState(() {
                            quantity--;
                          });
                        }
                            : null,
                        icon: const Icon(Icons.remove_circle),
                      ),
                      Text(
                        "$quantity",
                        style: const TextStyle(fontSize: 22),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            quantity++;
                          });
                        },
                        icon: const Icon(Icons.add_circle),
                      ),
                    ],
                  ),

                  const Divider(),

                  Row(
                    children: [
                      const Text("Total"),
                      const Spacer(),
                      Text(
                        "EGP ${total.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: selectedProductId != null &&
                          selectedCustomerId != null
                          ? createOrder
                          : null,
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text("Create Order"),
                    ),
                  ),

                  if (products.isEmpty || customers.isEmpty)
                    const Text(
                      "Add products and customers first.",
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            "Orders (${orders.length})",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ...orders.map((order) {
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: const CircleAvatar(
                  child: Icon(Icons.receipt_long),
                ),
                title: Text(
                  "Order #${order['id']}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Customer: ${order['customer_name']}"),
                    Text("Product: ${order['product_name']}"),
                    Text("Quantity: ${order['quantity']}"),
                    Text(
                      "Total: EGP ${order['total']}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                  ],
                ),
                trailing: IconButton(
                  onPressed: () => deleteOrder(
                    order['id'] as int,
                  ),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
