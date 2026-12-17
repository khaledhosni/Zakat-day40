import 'package:day37/data/remote/api_exceptions.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../models/recipe.dart';
import '../repositories/recipe_repository.dart';

class RecipeViewModel extends ChangeNotifier {
  final RecipeRepository _repository;

  RecipeViewModel({
    required RecipeRepository repository,
  }) : _repository = repository;

  List<Recipe> _recipes = [];

  bool _isLoading = false;

  String? _error;

  bool _disposed = false;

  CancelToken? _cancelToken;

  // Public getters
  List<Recipe> get recipes =>
      List.unmodifiable(_recipes);

  bool get isLoading => _isLoading;

  String? get error => _error;

  // Load recipes
  Future<void> loadRecipes() async {
    if (_isLoading || _disposed) return;

    _isLoading = true;
    _error = null;
    _cancelToken = CancelToken();

    notifyListeners();

    try {
      final response = await _repository.getRecipes(
        limit: 0,
        cancelToken: _cancelToken,
      );

      if (_disposed) return;

      _recipes = response.recipes;

    } on ApiException catch (e) {
      if (!_disposed) {
        _error = e.message;
      }

    } catch (e) {
      if (!_disposed) {
        _error = "Unable to load recipes.";
      }

    } finally {
      _isLoading = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelToken?.cancel();
    super.dispose();
  }
}