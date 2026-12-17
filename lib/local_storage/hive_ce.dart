
import 'package:material_ui/material_ui.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class HiveScreen extends StatefulWidget {
  const HiveScreen({super.key});

  @override
  State<HiveScreen> createState() => _HiveScreenState();
}

class _HiveScreenState extends State<HiveScreen> {

  final Box box = Hive.box('products');

  final nameController = TextEditingController();
  final priceController = TextEditingController();

  dynamic selectedKey;

  // =========================
  // CREATE & UPDATE
  // =========================

  Future<void> saveProduct() async {
    final name = nameController.text.trim();
    final price = double.tryParse(priceController.text);

    if (name.isEmpty ||
        price == null ||
        !price.isFinite ||
        price < 0) {
      return;
    }

    final product = {
      "name": name,
      "price": price,
    };

    if (selectedKey == null) {

      // Insert new product
      await box.add(product);

    } else {

      // Update existing product
      await box.put(selectedKey, product);

    }

    if (!mounted) return;

    clearInputs();
  }

  // =========================
  // READ SINGLE PRODUCT
  // =========================

  void editProduct(dynamic key) {
    final product = box.get(key);

    setState(() {
      selectedKey = key;

      nameController.text = product["name"];
      priceController.text =
          product["price"].toString();
    });
  }

  // =========================
  // DELETE PRODUCT
  // =========================

  Future<void> deleteProduct(dynamic key) async {
    await box.delete(key);

    if (!mounted) return;

    if (selectedKey == key) {
      clearInputs();
    }
  }

  // =========================
  // DELETE ALL PRODUCTS
  // =========================

  Future<void> clearProducts() async {
    await box.clear();

    if (!mounted) return;

    clearInputs();
  }

  void clearInputs() {
    setState(() {
      selectedKey = null;
      nameController.clear();
      priceController.clear();
    });
  }

  // =========================
  // UI
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hive Database"),
        actions: [
          IconButton(
            onPressed: clearProducts,
            icon: const Icon(Icons.delete_forever),
          ),
        ],
      ),

      body: Column(
        children: [

          // Product Form
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  selectedKey == null
                      ? "Add Product"
                      : "Update Product",
                  style: const TextStyle(
                    fontSize: 24,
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
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: saveProduct,
                    icon: Icon(
                      selectedKey == null
                          ? Icons.add
                          : Icons.save,
                    ),
                    label: Text(
                      selectedKey == null
                          ? "Add Product"
                          : "Save Changes",
                    ),
                  ),
                ),

                if (selectedKey != null)
                  TextButton(
                    onPressed: clearInputs,
                    child: const Text("Cancel"),
                  ),
              ],
            ),
          ),

          const Divider(),

          // Reactive Products List
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),

              builder: (context, Box box, child) {

                if (box.isEmpty) {
                  return const Center(
                    child: Text("No products saved"),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: box.length,

                  itemBuilder: (context, index) {

                    final key = box.keyAt(index);
                    final product = box.get(key);

                    return Card(
                      child: ListTile(
                        contentPadding:
                        const EdgeInsets.all(12),

                        leading: const CircleAvatar(
                          child: Icon(
                            Icons.shopping_bag_outlined,
                          ),
                        ),

                        title: Text(
                          product["name"],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        subtitle: Text(
                          "EGP ${product['price']}",
                        ),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            IconButton(
                              onPressed: () {
                                editProduct(key);
                              },
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.indigo,
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                deleteProduct(key);
                              },
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),

                          ],
                        ),
                      ),
                    );
                  },
                );
              },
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
