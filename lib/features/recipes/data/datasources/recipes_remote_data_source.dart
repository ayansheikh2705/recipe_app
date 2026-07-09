import 'package:dio/dio.dart';
import 'package:recipe_app/features/recipes/data/models/recipe_model.dart';

abstract class RecipesRemoteDataSource {
  Future<List<RecipeModel>> getRecipes();
  Future<RecipeModel> getRecipeDetail(int id);
}

class RecipesRemoteDataSourceImpl implements RecipesRemoteDataSource {
  final Dio _dio;

  RecipesRemoteDataSourceImpl(this._dio);

  @override
  Future<List<RecipeModel>> getRecipes() async {
    try {
      final response = await _dio.get('/recipes');
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> list = response.data['recipes'] as List;
        return list.map((json) => RecipeModel.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load recipes from server');
      }
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Failed to retrieve recipes';
      throw Exception(message);
    }
  }

  @override
  Future<RecipeModel> getRecipeDetail(int id) async {
    try {
      final response = await _dio.get('/recipes/$id');
      if (response.statusCode == 200 && response.data != null) {
        return RecipeModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to load recipe details');
      }
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Failed to retrieve recipe details';
      throw Exception(message);
    }
  }
}
