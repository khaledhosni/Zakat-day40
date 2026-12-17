
import 'package:material_ui/material_ui.dart';

class SliverScreen extends StatelessWidget {
  const SliverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text("Recipes"),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            expandedHeight: 250,
            pinned: false,

            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                "https://cdn.dummyjson.com/recipe-images/1.webp",
                fit: BoxFit.cover,
                height: 32,
              ),
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                return ListTile(
                  leading: const Icon(Icons.restaurant),
                  title: Text("Recipe ${index + 1}"),
                );
              },
              childCount: 50,
            ),
          ),
        ],
      ),
    );
  }
}