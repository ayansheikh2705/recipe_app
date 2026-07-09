import 'package:recipe_app/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_app/features/recipes/domain/repositories/recipes_repository.dart';

class GetRecipeDetailUseCase {
  final RecipesRepository _repository;

  GetRecipeDetailUseCase(this._repository);

  Future<Recipe> execute(int id) async {
    return await _repository.getRecipeDetail(id);
  }
}
