import 'package:material_ui/material_ui.dart';


class ScaffoldScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ScaffoldScreen> createState() => _ScaffoldScreenState();
}

class _ScaffoldScreenState extends State<ScaffoldScreen> {
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      appBar:AppBar(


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
              final screenHeight = MediaQuery.sizeOf(context).height;
              final statusBarHeight = MediaQuery.paddingOf(context).top;

              showModalBottomSheet(
                context: context,
                showDragHandle: true,
                backgroundColor: Colors.white,
                isDismissible: true,
                enableDrag: true,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(25),
                  ),
                ),
                builder: (context) {
                  return SizedBox(
                    height: screenHeight- statusBarHeight - kToolbarHeight,
                    width: double.infinity,
                    child: const Center(
                      child: Text("Shopping Cart"),
                    ),
                  );
                },
              );
            },
          ),

        ],
      ),
      body: Center(
        child: Text('Body of Scaffold Screen'),
      ),
      drawer: Drawer(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const UserAccountsDrawerHeader(
                accountName: Text("Khaled Hosni"),
                accountEmail: Text("william.henry.harrison@example-pet-store.com"),
                  currentAccountPicture: CircleAvatar(
                    child: Icon(Icons.person),
                  )
              ),

              ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    leading: const Icon(Icons.home),
                    title: const Text("Home"),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text("Profile"),
                    onTap: () {},
                  ),



                ]
              )


              ]
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (int index) {},
        destinations: [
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
    );
  }
  bool isSearching = false;
}
