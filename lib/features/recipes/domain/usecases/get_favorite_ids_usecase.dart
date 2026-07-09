import 'package:recipe_app/features/recipes/domain/repositories/recipes_repository.dart';

class GetFavoriteIdsUseCase {
  final RecipesRepository _repository;

  GetFavoriteIdsUseCase(this._repository);

  Future<List<int>> execute() async {
    return await _repository.getFavoriteIds();
  }
}
