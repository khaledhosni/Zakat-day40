
import 'package:material_ui/material_ui.dart';
import '../models/customer.dart';
import '../repositories/customer_repository.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() =>
      _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final repository = CustomerRepository();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  List<Customer> customers = [];

  int? selectedId;

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    final data = await repository.getAll();

    if (!mounted) return;

    setState(() {
      customers = data;
    });
  }

  Future<void> saveCustomer() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) return;

    final customer = Customer(
      id: selectedId,
      name: name,
      phone: phone,
    );

    if (selectedId == null) {
      await repository.insert(customer);
    } else {
      await repository.update(customer);
    }

    if (!mounted) return;

    clearInputs();
    await loadCustomers();
  }

  void editCustomer(Customer customer) {
    setState(() {
      selectedId = customer.id;
      nameController.text = customer.name;
      phoneController.text = customer.phone;
    });
  }

  Future<void> deleteCustomer(int id) async {
    try {
      await repository.delete(id);

      if (!mounted) return;

      if (selectedId == id) clearInputs();

      await loadCustomers();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Cannot delete customer. Customer may have orders.",
          ),
        ),
      );
    }
  }

  void clearInputs() {
    setState(() {
      selectedId = null;
      nameController.clear();
      phoneController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Customers"),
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
                        ? "Add Customer"
                        : "Update Customer",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Customer Name",
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Phone Number",
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: saveCustomer,
                      icon: const Icon(Icons.save),
                      label: Text(
                        selectedId == null
                            ? "Add Customer"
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
          Text("Customers (${customers.length})"),
          const SizedBox(height: 8),
          ...customers.map(
                (customer) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(customer.name[0].toUpperCase()),
                ),
                title: Text(customer.name),
                subtitle: Text(customer.phone),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => editCustomer(customer),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () =>
                          deleteCustomer(customer.id!),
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
    phoneController.dispose();
    super.dispose();
  }
}
