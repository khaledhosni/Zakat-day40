

import 'package:day37/data/remote/api_client.dart';
import 'package:material_ui/material_ui.dart';

class ProductsScreen extends StatelessWidget {



  ProductsScreen({super.key});

  final List<String> products = [
    "iPhone",
    "Samsung",
    "MacBook",
    "iPad",
    "Apple Watch",
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
      ),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: const Icon(Icons.devices),
            title: Text(products[index]),
            subtitle: const Text("Available in stock"),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              print(products[index]);
            },
          );
        },
      ),
    );
  }
}