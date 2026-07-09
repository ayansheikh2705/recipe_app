import 'package:recipe_app/features/recipes/domain/repositories/recipes_repository.dart';

class ToggleFavoriteUseCase {
  final RecipesRepository _repository;

  ToggleFavoriteUseCase(this._repository);

  Future<void> execute(int recipeId) async {
    await _repository.toggleFavorite(recipeId);
  }
}
