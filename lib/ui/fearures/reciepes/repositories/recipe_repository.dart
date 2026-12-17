import 'package:day37/data/remote/api_client.dart';
import 'package:day37/data/remote/api_endpoints.dart';
import 'package:day37/data/remote/api_exceptions.dart';
import 'package:dio/dio.dart';


import '../models/recipe.dart';
import '../models/recipes_response.dart';

class RecipeRepository {

  final ApiClient _client;

  RecipeRepository({ApiClient? client})
      : _client = client ?? ApiClient.instance;

  Future<RecipesResponse> getRecipes({
    int limit = 30,
    int skip = 0,
    CancelToken? cancelToken,
  }) async {

    try {

      final response =
      await _client.get<Map<String, dynamic>>(
        ApiEndpoints.protectedRecipes,

        queryParameters: {
          "limit": limit,
          "skip": skip,
        },

        cancelToken: cancelToken,
      );

      return RecipesResponse.fromJson(
        response.data!,
      );

    } on DioException catch (e) {

      throw ApiException.fromDio(e);
    }
  }

  Future<Recipe> getRecipeById(int id) async {

    try {

      final response =
      await _client.get<Map<String, dynamic>>(
        "${ApiEndpoints.protectedRecipes}/$id",
      );

      return Recipe.fromJson(response.data!);

    } on DioException catch (e) {

      throw ApiException.fromDio(e);
    }
  }

  Future<RecipesResponse> searchRecipes(
      String keyword,
      ) async {

    try {

      final response =
      await _client.get<Map<String, dynamic>>(
        "${ApiEndpoints.protectedRecipes}/search",

        queryParameters: {
          "q": keyword,
        },
      );

      return RecipesResponse.fromJson(response.data!);

    } on DioException catch (e) {

      throw ApiException.fromDio(e);
    }
  }
}