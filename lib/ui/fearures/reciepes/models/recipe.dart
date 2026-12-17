class Recipe {
  final int id;
  final String name;
  final List<String> ingredients;
  final List<String> instructions;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final String difficulty;
  final String cuisine;
  final int caloriesPerServing;
  final String image;
  final double rating;
  final int reviewCount;
  final List<String> tags;
  final List<String> mealType;

  const Recipe({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.instructions,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.cuisine,
    required this.caloriesPerServing,
    required this.image,
    required this.rating,
    required this.reviewCount,
    required this.tags,
    required this.mealType,
  });

  int get totalTime =>
      prepTimeMinutes + cookTimeMinutes;

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json["id"],
      name: json["name"],

      ingredients:
      List<String>.from(json["ingredients"]),

      instructions:
      List<String>.from(json["instructions"]),

      prepTimeMinutes: json["prepTimeMinutes"],
      cookTimeMinutes: json["cookTimeMinutes"],
      servings: json["servings"],
      difficulty: json["difficulty"],
      cuisine: json["cuisine"],
      caloriesPerServing: json["caloriesPerServing"],
      image: json["image"],
      rating: (json["rating"] as num).toDouble(),
      reviewCount: json["reviewCount"],
      tags: List<String>.from(json["tags"]),
      mealType: List<String>.from(json["mealType"]),
    );
  }

  // Dummy object for Skeletonizer
  factory Recipe.fake() {
    return const Recipe(
      id: 0,
      name: "Delicious Classic Recipe",
      ingredients: [],
      instructions: [],
      prepTimeMinutes: 20,
      cookTimeMinutes: 15,
      servings: 4,
      difficulty: "Medium",
      cuisine: "Italian",
      caloriesPerServing: 350,
      image: "",
      rating: 4.5,
      reviewCount: 100,
      tags: [],
      mealType: [],
    );
  }
}