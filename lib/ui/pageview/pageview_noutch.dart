import 'package:material_ui/material_ui.dart';

import 'home.dart';
import 'reels.dart';
import 'marketplace.dart';

class MainScreenPageViewNoutch extends StatefulWidget {
  const MainScreenPageViewNoutch({super.key});

  @override
  State<MainScreenPageViewNoutch> createState() =>
      _MainScreenPageViewNoutchState();
}

class _MainScreenPageViewNoutchState
    extends State<MainScreenPageViewNoutch> {

  final PageController controller = PageController();

  int selectedIndex = 0;

  void navigate(int index) {
    controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      extendBody: true,

      body: PageView(
        controller: controller,
        onPageChanged: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        children: const [
          HomeScreen(),
          ReelsScreen(),
          MarketplaceScreen(),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () {},
        child: const Icon(Icons.add, size: 30),
      ),

      floatingActionButtonLocation:
      FloatingActionButtonLocation.endDocked,

      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        elevation: 10,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,

        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            navItem(Icons.home_outlined, "Home", 0),

            navItem(Icons.video_collection_outlined, "Reels", 1),

            const SizedBox(width: 48),

            navItem(Icons.storefront_outlined, "Market", 2),
          ],
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String title, int index) {
    final color = selectedIndex == index
        ? Colors.indigo
        : Colors.grey;

    return InkWell(
      onTap: () => navigate(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}