import 'dart:async';
import 'package:recipe_app/core/error/failures.dart';
import 'package:recipe_app/features/recipes/data/datasources/recipes_local_data_source.dart';
import 'package:recipe_app/features/recipes/data/datasources/recipes_remote_data_source.dart';
import 'package:recipe_app/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_app/features/recipes/domain/repositories/recipes_repository.dart';

class RecipesRepositoryImpl implements RecipesRepository {
  final RecipesRemoteDataSource _remoteDataSource;
  final RecipesLocalDataSource _localDataSource;

  RecipesRepositoryImpl(this._remoteDataSource, this._localDataSource);

  @override
  Stream<List<Recipe>> getRecipes({bool forceRefresh = false}) async* {
    List<Recipe> cachedList = [];
    try {
      cachedList = await _localDataSource.getCachedRecipes();
      if (cachedList.isNotEmpty) {
        yield cachedList;
      }
    } catch (_) {
      // Ignore cache failures and proceed to remote fetch
    }

    // Always fetch fresh data if forceRefresh is true, or if we have no cache.
    // If we have cache, we still fetch silently to update the UI with fresh data.
    try {
      final remoteList = await _remoteDataSource.getRecipes();
      await _localDataSource.cacheRecipes(remoteList);
      yield remoteList;
    } catch (e) {
      // If we don't have any cached data to show, raise the network/server error.
      // Otherwise, the failure is ignored silently (user sees cache data).
      if (cachedList.isEmpty) {
        throw ServerFailure(e.toString().replaceAll('Exception: ', ''));
      }
    }
  }

  @override
  Future<Recipe> getRecipeDetail(int id) async {
    try {
      return await _remoteDataSource.getRecipeDetail(id);
    } catch (e) {
      // Fallback: search in local cached list
      try {
        final cached = await _localDataSource.getCachedRecipes();
        return cached.firstWhere((element) => element.id == id);
      } catch (_) {
        throw ServerFailure(e.toString().replaceAll('Exception: ', ''));
      }
    }
  }

  @override
  Future<List<int>> getFavoriteIds() async {
    try {
      return await _localDataSource.getFavoriteIds();
    } catch (e) {
      throw CacheFailure(e.toString());
    }
  }

  @override
  Future<void> toggleFavorite(int recipeId) async {
    try {
      await _localDataSource.toggleFavorite(recipeId);
    } catch (e) {
      throw CacheFailure(e.toString());
    }
  }
}
