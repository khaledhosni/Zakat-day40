
import 'package:day37/ui/tabbar/favourite_screen.dart';
import 'package:day37/ui/tabbar/home_screen.dart';
import 'package:day37/ui/tabbar/profile_screen.dart';
import 'package:material_ui/material_ui.dart';

class TabsScreen extends StatelessWidget {
  const TabsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Recipes"),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          centerTitle: true,

          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,

            tabs: [
              Tab(
                icon: Icon(Icons.home),
                text: "Home",
              ),
              Tab(
                icon: Icon(Icons.favorite),
                text: "Favorites",
              ),
              Tab(
                icon: Icon(Icons.person),
                text: "Profile",
              ),
            ],
          ),
        ),

        body: const TabBarView(

          children: [
            HomeScreen(),
            FavoritesScreen(),
            ProfileScreen(),
          ],
        ),
      ),
    );
  }
}