import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SkeletonScreen extends StatefulWidget {
  const SkeletonScreen({super.key});

  @override
  State<SkeletonScreen> createState() => _SkeletonScreenState();
}

class _SkeletonScreenState extends State<SkeletonScreen> {
  bool isLoading = true;

  final products = [
    {
      "name": "iPhone 17",
      "price": 45000,
      "icon": Icons.phone_iphone,
    },
    {
      "name": "MacBook Pro",
      "price": 85000,
      "icon": Icons.laptop_mac,
    },
    {
      "name": "Apple Watch",
      "price": 22000,
      "icon": Icons.watch,
    },
    {
      "name": "AirPods Pro",
      "price": 12000,
      "icon": Icons.headphones,
    },
    {
      "name": "iPad Pro",
      "price": 38000,
      "icon": Icons.tablet_mac,
    },
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Fake loading without API
  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        title: const Text("Products"),
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: Skeletonizer(
        enabled: isLoading,

        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: Colors.white,

              child: ListTile(
                contentPadding: const EdgeInsets.all(16),

                leading: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    product["icon"] as IconData,
                    color: Colors.indigo,
                    size: 32,
                  ),
                ),

                title: Text(
                  product["name"].toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Available in stock"),
                    Text(
                      "EGP ${product['price']}",
                      style: const TextStyle(
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                trailing: const Icon(Icons.chevron_right),

                onTap: isLoading
                    ? null
                    : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        product["name"].toString(),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}