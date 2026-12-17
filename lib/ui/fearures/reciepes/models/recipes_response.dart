import 'recipe.dart';

class RecipesResponse {
  final List<Recipe> recipes;
  final int total;
  final int skip;
  final int limit;

  const RecipesResponse({
    required this.recipes,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory RecipesResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return RecipesResponse(
      recipes: (json["recipes"] as List)
          .map((item) => Recipe.fromJson(item))
          .toList(),

      total: json["total"],
      skip: json["skip"],
      limit: json["limit"],
    );
  }
}