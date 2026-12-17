
import 'package:day37/ui/listviews/model/recipie.dart';
import 'package:material_ui/material_ui.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback? onTap;

  const RecipeCard({
    super.key,
    required this.recipe,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 4,
      shadowColor: Colors.black26,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Recipe Image
          Image.network(
            recipe.image,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Cuisine and Rating
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        recipe.cuisine.toUpperCase(),
                        style: TextStyle(
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),

                    const Spacer(),

                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 20,
                    ),

                    const SizedBox(width: 4),

                    Text(
                      "${recipe.rating} (${recipe.reviewCount})",
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Recipe Name
                Text(
                  recipe.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                // Recipe Information
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    buildInfo(
                      Icons.access_time,
                      "${recipe.prepTimeMinutes + recipe.cookTimeMinutes} min",
                      "Total time",
                    ),

                    buildInfo(
                      Icons.local_fire_department,
                      "${recipe.caloriesPerServing} kcal",
                      "Calories",
                      color: Colors.orange,
                    ),

                    buildInfo(
                      Icons.people_outline,
                      "${recipe.servings}",
                      "Servings",
                    ),

                    buildInfo(
                      Icons.restaurant_menu,
                      recipe.difficulty,
                      "Difficulty",
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                const Divider(),

                // View Recipe Button
                InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Text(
                          "View Recipe",
                          style: TextStyle(
                            color: Colors.green.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        const Spacer(),

                        Icon(
                          Icons.arrow_forward,
                          color: Colors.green.shade800,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildInfo(
      IconData icon,
      String value,
      String label, {
        Color color = Colors.green,
      }) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 24,
        ),

        const SizedBox(height: 6),

        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}