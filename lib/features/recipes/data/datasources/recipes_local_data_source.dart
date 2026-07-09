import 'dart:convert';
import 'package:recipe_app/core/storage/local_storage_service.dart';
import 'package:recipe_app/features/recipes/data/models/recipe_model.dart';

abstract class RecipesLocalDataSource {
  Future<List<RecipeModel>> getCachedRecipes();
  Future<void> cacheRecipes(List<RecipeModel> recipes);
  Future<List<int>> getFavoriteIds();
  Future<void> toggleFavorite(int recipeId);
}

class RecipesLocalDataSourceImpl implements RecipesLocalDataSource {
  final LocalStorageService _localStorageService;

  RecipesLocalDataSourceImpl(this._localStorageService);

  static const String _favoritesKey = 'favorite_recipe_ids';

  @override
  Future<List<RecipeModel>> getCachedRecipes() async {
    final jsonString = _localStorageService.getRecipesJson();
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final List<dynamic> jsonList = jsonDecode(jsonString) as List;
        return jsonList.map((json) => RecipeModel.fromJson(json as Map<String, dynamic>)).toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  @override
  Future<void> cacheRecipes(List<RecipeModel> recipes) async {
    final listJson = recipes.map((recipe) => recipe.toJson()).toList();
    await _localStorageService.saveRecipesJson(jsonEncode(listJson));
  }

  @override
  Future<List<int>> getFavoriteIds() async {
    final list = _localStorageService.getStringList(_favoritesKey);
    if (list != null) {
      return list.map((e) => int.parse(e)).toList();
    }
    return [];
  }

  @override
  Future<void> toggleFavorite(int recipeId) async {
    final list = _localStorageService.getStringList(_favoritesKey) ?? [];
    final idStr = recipeId.toString();
    if (list.contains(idStr)) {
      list.remove(idStr);
    } else {
      list.add(idStr);
    }
    await _localStorageService.saveStringList(_favoritesKey, list);
  }
}
