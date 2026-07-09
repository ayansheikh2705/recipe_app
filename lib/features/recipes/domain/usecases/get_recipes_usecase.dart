import 'package:recipe_app/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_app/features/recipes/domain/repositories/recipes_repository.dart';

class GetRecipesUseCase {
  final RecipesRepository _repository;

  GetRecipesUseCase(this._repository);

  Stream<List<Recipe>> execute({bool forceRefresh = false}) {
    return _repository.getRecipes(forceRefresh: forceRefresh);
  }
}
