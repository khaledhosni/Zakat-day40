
import 'package:day37/ui/fearures/auth/viewmodels/auth_viewmodel.dart';
import 'package:day37/ui/fearures/reciepes/viewmodles/recipe_viewmodel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../models/recipe.dart';
import '../repositories/recipe_repository.dart';
import '../widgets/recipe_card.dart';

class RecipesScreen extends StatefulWidget {
  final AuthViewModel authViewModel;

  const RecipesScreen({
    super.key,
    required this.authViewModel,
  });


  @override
  State<RecipesScreen> createState() =>
      _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {

  late final RecipeViewModel viewModel;

  @override
  void initState() {
    super.initState();

    viewModel = RecipeViewModel(
      repository: RecipeRepository(),
    );

    viewModel.loadRecipes();
  }


  void showProfile() {

    final user = widget.authViewModel.user;

    if (user == null) return;

    showModalBottomSheet(

      context: context,

      builder: (context) {

        return SafeArea(

          child: Padding(

            padding: const EdgeInsets.all(24),

            child: Column(

              mainAxisSize: MainAxisSize.min,

              children: [

                CircleAvatar(
                  radius: 45,
                  backgroundImage: NetworkImage(user.image),
                ),

                const SizedBox(height: 16),

                Text(
                  user.fullName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text("@${user.username}"),

                const SizedBox(height: 8),

                Text(user.email),

                const SizedBox(height: 20),

                const Chip(
                  avatar: Icon(
                    Icons.verified_user,
                    color: Colors.green,
                  ),
                  label: Text("Authenticated"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  Future<void> confirmLogout() async {

    final confirmed = await showDialog<bool>(

      context: context,

      builder: (context) {

        return AlertDialog(

          title: const Text("Logout"),

          content: const Text(
            "Are you sure you want to logout?",
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("Cancel"),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {

      await widget.authViewModel.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(

        title: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text("Discover Recipes"),

            Text(
              "Welcome, ${widget.authViewModel.user?.firstName ?? ''}",

              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),

        actions: [

          // User profile

          IconButton(
            onPressed: showProfile,
            icon: const Icon(Icons.account_circle),
          ),

          // Refresh recipes

          IconButton(
            onPressed: viewModel.loadRecipes,
            icon: const Icon(Icons.refresh),
          ),

          // Logout

          IconButton(
            onPressed: confirmLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: ListenableBuilder(
        listenable: viewModel,

        builder: (context, child) {

          // 1. Loading state
          if (viewModel.isLoading) {
            return Skeletonizer(
              enabled: true,

              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 4,

                itemBuilder: (context, index) {
                  return RecipeCard(
                    recipe: Recipe.fake(),
                  );
                },
              ),
            );
          }

          // 2. Error state
          if (viewModel.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    const Icon(
                      Icons.cloud_off,
                      size: 70,
                      color: Colors.red,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      viewModel.error!,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    FilledButton.icon(
                      onPressed: viewModel.loadRecipes,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Try Again"),
                    ),
                  ],
                ),
              ),
            );
          }

          // 3. Empty state
          if (viewModel.recipes.isEmpty) {
            return const Center(
              child: Text("No recipes found"),
            );
          }

          // 4. Success state
          final recipes = viewModel.recipes;

          return RefreshIndicator(
            onRefresh: viewModel.loadRecipes,

            child: ListView.builder(
              physics:
              const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.all(16),

              itemCount: recipes.length,

              itemBuilder: (context, index) {
                return RecipeCard(
                  recipe: recipes[index],
                );
              },
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }
}
