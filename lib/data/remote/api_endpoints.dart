class ApiEndpoints {
  static const String baseUrl =
      "https://dummyjson.com";

  // Authentication
  static const String login = "/auth/login";
  static const String me = "/auth/me";
  static const String refresh = "/auth/refresh";

  // Public resources
  static const String recipes = "/recipes";
  static const String products = "/products";

  // Protected resources
  static const String protectedRecipes = "/auth/recipes";
  static const String protectedProducts = "/auth/products";


}