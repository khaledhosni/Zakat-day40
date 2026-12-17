import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:material_ui/material_ui.dart';

class ScaffoldScreen extends StatefulWidget {
  const ScaffoldScreen({super.key});

  @override
  State<ScaffoldScreen> createState() => _ScaffoldScreenState();
}

class _ScaffoldScreenState extends State<ScaffoldScreen> {

  final _drawerController = AdvancedDrawerController();

  bool isSearching = false;
  int selectedIndex = 0;

  @override
  void dispose() {
    _drawerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdvancedDrawer(
      controller: _drawerController,
      backdropColor: Colors.blue.shade900,
      animationDuration: const Duration(milliseconds: 300),
      animationCurve: Curves.easeInOut,
      openScale: 0.85,
      openRatio: 0.65,

      childDecoration: const BoxDecoration(
        borderRadius: BorderRadius.all(
          Radius.circular(24),
        ),
      ),

      // Drawer Content
      drawer: buildDrawer(),

      // Main Screen
      child: Scaffold(
        appBar: AppBar(
          title: isSearching
              ? TextField(
            autofocus: true,
            cursorColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Search products...",
              hintStyle: TextStyle(color: Colors.white70),
              border: InputBorder.none,
            ),
            onChanged: (value) {
              print(value);
            },
          )
              : const Text("Products"),

          centerTitle: true,
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 8,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.black,

          // Open Advanced Drawer
          leading: IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              _drawerController.showDrawer();
            },
          ),

          actions: [
            IconButton(
              icon: Icon(
                isSearching ? Icons.close : Icons.search,
              ),
              onPressed: () {
                setState(() {
                  isSearching = !isSearching;
                });
              },
            ),

            IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () {
                openShoppingCart();
              },
            ),
          ],
        ),

        body: Center(
          child: Text(
            selectedIndex == 0
                ? "Home Screen"
                : "Profile Screen",
          ),
        ),

        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          child: const Icon(Icons.add),
        ),

        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home),
              label: "Home",
            ),
            NavigationDestination(
              icon: Icon(Icons.person),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }

  // Drawer UI
  Widget buildDrawer() {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: Colors.transparent,
            ),
            accountName: Text("Khaled Hosni"),
            accountEmail: Text("khaled@example.com"),
            currentAccountPicture: CircleAvatar(
              child: Icon(Icons.person, size: 40),
            ),
          ),

          ListTile(
            leading: const Icon(
              Icons.home,
              color: Colors.white,
            ),
            title: const Text(
              "Home",
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              setState(() {
                selectedIndex = 0;
              });
              _drawerController.hideDrawer();
            },
          ),

          ListTile(
            leading: const Icon(
              Icons.person,
              color: Colors.white,
            ),
            title: const Text(
              "Profile",
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              setState(() {
                selectedIndex = 1;
              });
              _drawerController.hideDrawer();
            },
          ),

          const Divider(color: Colors.white24),

          ListTile(
            leading: const Icon(
              Icons.settings,
              color: Colors.white,
            ),
            title: const Text(
              "Settings",
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              _drawerController.hideDrawer();
            },
          ),

          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Colors.white,
            ),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              _drawerController.hideDrawer();
            },
          ),
        ],
      ),
    );
  }

  // Shopping Cart Bottom Sheet
  void openShoppingCart() {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final statusBarHeight = MediaQuery.paddingOf(context).top;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      isDismissible: true,
      enableDrag: true,

      constraints: BoxConstraints(
        maxHeight: screenHeight -
            statusBarHeight -
            kToolbarHeight,
      ),

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),

      builder: (context) {
        return const SizedBox(
          height: double.infinity,
          width: double.infinity,
          child: Center(
            child: Text("Shopping Cart"),
          ),
        );
      },
    );
  }
}