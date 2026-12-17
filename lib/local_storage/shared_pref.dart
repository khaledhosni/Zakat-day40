
import 'package:day37/util/storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() =>
      _PreferencesScreenState();
}

class _PreferencesScreenState
    extends State<PreferencesScreen> {

  final prefs = SharedPreferencesAsync();

  String? username;
  int? age;
  double? salary;
  bool? isLoggedIn;
  List<String>? skills;

  // =========================
  // Write all data types
  // =========================

  Future<void> writeData() async {

    await StorageService.saveString("username1","meshmesh");

    await prefs.setString("username", "Khaled");

    await prefs.setInt("age", 30);

    await prefs.setDouble("salary", 25000.50);

    await prefs.setBool("isLoggedIn", true);

    await prefs.setStringList(
      "skills",
      ["Flutter", "Dart", "React", "Java"],
    );

    showMessage("Data saved successfully");
  }

  // =========================
  // Read all data types
  // =========================

  Future<void> readData() async {
    final name = await prefs.getString("username");
    final userAge = await prefs.getInt("age");
    final userSalary = await prefs.getDouble("salary");
    final loggedIn = await prefs.getBool("isLoggedIn");
    final userSkills = await prefs.getStringList("skills");

    if (!mounted) return;

    setState(() {
      username = name;
      age = userAge;
      salary = userSalary;
      isLoggedIn = loggedIn;
      skills = userSkills;
    });

    showMessage("Data loaded successfully");

    var username1=await StorageService.getString("username1");

    print(username1);
  }

  // =========================
  // Remove specific key
  // =========================

  Future<void> removeData() async {
    await prefs.remove("username");
    await readData();

    showMessage("Username removed");
  }

  // =========================
  // Clear demo preferences
  // =========================

  Future<void> clearData() async {
    await prefs.clear(
      allowList: {
        "username",
        "age",
        "salary",
        "isLoggedIn",
        "skills",
      },
    );

    await readData();

    showMessage("Data cleared");
  }

  // =========================
  // Check if key exists
  // =========================

  Future<void> checkKey() async {
    bool exists = await prefs.containsKey("username");

    showMessage("Username exists: $exists");
  }

  // =========================
  // Get all keys
  // =========================

  Future<void> getKeys() async {
    Set<String> keys = await prefs.getKeys();

    showMessage(keys.join(", "));
  }

  // =========================
  // Get all data as Map
  // =========================

  Future<void> getAllData() async {
    Map<String, Object?> data = await prefs.getAll();

    debugPrint(data.toString());

    showMessage(data.toString());
  }

  // =========================
  // UI
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Shared Preferences"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          const Text(
            "Local Storage",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Text(
            "SharedPreferencesAsync Example",
          ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  dataItem(
                    "String",
                    "Username",
                    username,
                    Icons.person_outline,
                  ),
                  const Divider(),
                  dataItem(
                    "int",
                    "Age",
                    age,
                    Icons.numbers,
                  ),
                  const Divider(),
                  dataItem(
                    "double",
                    "Salary",
                    salary,
                    Icons.payments_outlined,
                  ),
                  const Divider(),
                  dataItem(
                    "bool",
                    "Logged In",
                    isLoggedIn,
                    Icons.verified_user_outlined,
                  ),
                  const Divider(),
                  dataItem(
                    "List<String>",
                    "Skills",
                    skills?.join(", "),
                    Icons.code,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: writeData,
            icon: const Icon(Icons.save_outlined),
            label: const Text("Write All Data"),
          ),

          const SizedBox(height: 10),

          FilledButton.icon(
            onPressed: readData,
            icon: const Icon(Icons.download),
            label: const Text("Read All Data"),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            onPressed: checkKey,
            icon: const Icon(Icons.search),
            label: const Text("Check Key"),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            onPressed: getKeys,
            icon: const Icon(Icons.key),
            label: const Text("Get All Keys"),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            onPressed: getAllData,
            icon: const Icon(Icons.storage),
            label: const Text("Get All Data as Map"),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            onPressed: removeData,
            icon: const Icon(Icons.delete_outline),
            label: const Text("Remove Username"),
          ),

          const SizedBox(height: 10),

          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: clearData,
            icon: const Icon(Icons.delete_forever),
            label: const Text("Clear Demo Data"),
          ),
        ],
      ),
    );
  }

  Widget dataItem(
      String type,
      String title,
      Object? value,
      IconData icon,
      ) {
    return ListTile(
      leading: CircleAvatar(
        child: Icon(icon),
      ),
      title: Text(title),
      subtitle: Text(type),
      trailing: SizedBox(
        width: 140,
        child: Text(
          value?.toString() ?? "null",
          textAlign: TextAlign.end,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
