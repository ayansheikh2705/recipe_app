import 'package:recipe_app/features/recipes/domain/entities/recipe.dart';

abstract class RecipesRepository {
  Stream<List<Recipe>> getRecipes({bool forceRefresh = false});
  Future<Recipe> getRecipeDetail(int id);
  Future<List<int>> getFavoriteIds();
  Future<void> toggleFavorite(int recipeId);
}
