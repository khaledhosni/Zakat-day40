
import 'package:material_ui/material_ui.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() =>
      _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final repository = ProductRepository();

  final nameController = TextEditingController();
  final priceController = TextEditingController();

  List<Product> products = [];

  int? selectedId;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    final data = await repository.getAll();

    if (!mounted) return;

    setState(() {
      products = data;
    });
  }

  Future<void> saveProduct() async {
    final name = nameController.text.trim();
    final price = double.tryParse(priceController.text);

    if (name.isEmpty ||
        price == null ||
        !price.isFinite ||
        price < 0) {
      return;
    }

    final product = Product(
      id: selectedId,
      name: name,
      price: price,
    );

    if (selectedId == null) {
      await repository.insert(product);
    } else {
      await repository.update(product);
    }

    if (!mounted) return;

    clearInputs();
    await loadProducts();
  }

  void editProduct(Product product) {
    setState(() {
      selectedId = product.id;
      nameController.text = product.name;
      priceController.text = product.price.toString();
    });
  }

  Future<void> deleteProduct(int id) async {
    try {
      await repository.delete(id);

      if (!mounted) return;

      if (selectedId == id) clearInputs();

      await loadProducts();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Cannot delete product. It may have orders.",
          ),
        ),
      );
    }
  }

  void clearInputs() {
    setState(() {
      selectedId = null;
      nameController.clear();
      priceController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    selectedId == null
                        ? "Add Product"
                        : "Update Product",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Product Name",
                      prefixIcon: Icon(Icons.shopping_bag),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceController,
                    keyboardType:
                    const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: "Price",
                      prefixIcon: Icon(Icons.payments),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: saveProduct,
                      icon: const Icon(Icons.save),
                      label: Text(
                        selectedId == null
                            ? "Add Product"
                            : "Save Changes",
                      ),
                    ),
                  ),
                  if (selectedId != null)
                    TextButton(
                      onPressed: clearInputs,
                      child: const Text("Cancel"),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text("Products (${products.length})"),
          const SizedBox(height: 8),
          ...products.map(
                (product) => Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.shopping_bag),
                ),
                title: Text(product.name),
                subtitle: Text(
                  "EGP ${product.price.toStringAsFixed(2)}",
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => editProduct(product),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () =>
                          deleteProduct(product.id!),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    super.dispose();
  }
}
