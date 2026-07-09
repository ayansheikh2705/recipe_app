import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_app/features/recipes/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:recipe_app/features/recipes/domain/usecases/get_recipes_usecase.dart';
import 'package:recipe_app/features/recipes/domain/usecases/toggle_favorite_usecase.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipes_event.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipes_state.dart';

class RecipesBloc extends Bloc<RecipesEvent, RecipesState> {
  final GetRecipesUseCase _getRecipesUseCase;
  final ToggleFavoriteUseCase _toggleFavoriteUseCase;
  final GetFavoriteIdsUseCase _getFavoriteIdsUseCase;

  RecipesBloc({
    required GetRecipesUseCase getRecipesUseCase,
    required ToggleFavoriteUseCase toggleFavoriteUseCase,
    required GetFavoriteIdsUseCase getFavoriteIdsUseCase,
  })  : _getRecipesUseCase = getRecipesUseCase,
        _toggleFavoriteUseCase = toggleFavoriteUseCase,
        _getFavoriteIdsUseCase = getFavoriteIdsUseCase,
        super(RecipesInitial()) {
    on<LoadRecipesEvent>(_onLoadRecipes);
    on<SearchRecipesEvent>(_onSearchRecipes);
    on<FilterRecipesEvent>(_onFilterRecipes);
    on<SortRecipesEvent>(_onSortRecipes);
    on<ToggleFavoriteEvent>(_onToggleFavorite);
    on<ToggleShowFavoritesOnlyEvent>(_onToggleShowFavoritesOnly);
  }

  Future<void> _onLoadRecipes(LoadRecipesEvent event, Emitter<RecipesState> emit) async {
    emit(RecipesLoading());

    // Fetch initial favorites list
    final favoriteIds = await _getFavoriteIdsUseCase.execute();

    await emit.forEach<List<Recipe>>(
      _getRecipesUseCase.execute(forceRefresh: event.forceRefresh),
      onData: (recipes) {
        final List<String> cuisines = ['All'];
        final rawCuisines = recipes.map((r) => r.cuisine).toSet().toList();
        rawCuisines.sort();
        cuisines.addAll(rawCuisines);

        String currentSearch = '';
        String currentCuisine = 'All';
        SortOption currentSort = SortOption.name;
        List<int> currentFavorites = favoriteIds;
        bool showFavorites = false;

        if (state is RecipesLoaded) {
          final loaded = state as RecipesLoaded;
          currentSearch = loaded.searchQuery;
          currentCuisine = loaded.selectedCuisine;
          currentSort = loaded.sortOption;
          currentFavorites = loaded.favoriteIds;
          showFavorites = loaded.showFavoritesOnly;
        }

        final filtered = _filterAndSearch(
          recipes,
          currentSearch,
          currentCuisine,
          showFavorites,
          currentFavorites,
        );
        final sorted = _sortRecipes(filtered, currentSort);

        return RecipesLoaded(
          recipes: recipes,
          displayedRecipes: sorted,
          searchQuery: currentSearch,
          selectedCuisine: currentCuisine,
          cuisines: cuisines,
          sortOption: currentSort,
          favoriteIds: currentFavorites,
          showFavoritesOnly: showFavorites,
        );
      },
      onError: (error, stackTrace) {
        return RecipesError(error.toString());
      },
    );
  }

  void _onSearchRecipes(SearchRecipesEvent event, Emitter<RecipesState> emit) {
    if (state is RecipesLoaded) {
      final loaded = state as RecipesLoaded;
      final filtered = _filterAndSearch(
        loaded.recipes,
        event.query,
        loaded.selectedCuisine,
        loaded.showFavoritesOnly,
        loaded.favoriteIds,
      );
      final sorted = _sortRecipes(filtered, loaded.sortOption);
      emit(loaded.copyWith(
        displayedRecipes: sorted,
        searchQuery: event.query,
      ));
    }
  }

  void _onFilterRecipes(FilterRecipesEvent event, Emitter<RecipesState> emit) {
    if (state is RecipesLoaded) {
      final loaded = state as RecipesLoaded;
      final filtered = _filterAndSearch(
        loaded.recipes,
        loaded.searchQuery,
        event.cuisine,
        loaded.showFavoritesOnly,
        loaded.favoriteIds,
      );
      final sorted = _sortRecipes(filtered, loaded.sortOption);
      emit(loaded.copyWith(
        displayedRecipes: sorted,
        selectedCuisine: event.cuisine,
      ));
    }
  }

  void _onSortRecipes(SortRecipesEvent event, Emitter<RecipesState> emit) {
    if (state is RecipesLoaded) {
      final loaded = state as RecipesLoaded;
      final filtered = _filterAndSearch(
        loaded.recipes,
        loaded.searchQuery,
        loaded.selectedCuisine,
        loaded.showFavoritesOnly,
        loaded.favoriteIds,
      );
      final sorted = _sortRecipes(filtered, event.sortOption);
      emit(loaded.copyWith(
        displayedRecipes: sorted,
        sortOption: event.sortOption,
      ));
    }
  }

  Future<void> _onToggleFavorite(ToggleFavoriteEvent event, Emitter<RecipesState> emit) async {
    if (state is RecipesLoaded) {
      final loaded = state as RecipesLoaded;
      await _toggleFavoriteUseCase.execute(event.recipeId);
      final newFavorites = await _getFavoriteIdsUseCase.execute();

      final filtered = _filterAndSearch(
        loaded.recipes,
        loaded.searchQuery,
        loaded.selectedCuisine,
        loaded.showFavoritesOnly,
        newFavorites,
      );
      final sorted = _sortRecipes(filtered, loaded.sortOption);

      emit(loaded.copyWith(
        displayedRecipes: sorted,
        favoriteIds: newFavorites,
      ));
    }
  }

  void _onToggleShowFavoritesOnly(ToggleShowFavoritesOnlyEvent event, Emitter<RecipesState> emit) {
    if (state is RecipesLoaded) {
      final loaded = state as RecipesLoaded;
      final newShowFavorites = !loaded.showFavoritesOnly;

      final filtered = _filterAndSearch(
        loaded.recipes,
        loaded.searchQuery,
        loaded.selectedCuisine,
        newShowFavorites,
        loaded.favoriteIds,
      );
      final sorted = _sortRecipes(filtered, loaded.sortOption);

      emit(loaded.copyWith(
        displayedRecipes: sorted,
        showFavoritesOnly: newShowFavorites,
      ));
    }
  }

  List<Recipe> _filterAndSearch(
    List<Recipe> recipes,
    String query,
    String cuisine,
    bool showFavoritesOnly,
    List<int> favoriteIds,
  ) {
    return recipes.where((recipe) {
      final matchesSearch = recipe.name.toLowerCase().contains(query.toLowerCase()) ||
          recipe.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase()));
      final matchesCuisine = cuisine == 'All' || recipe.cuisine == cuisine;
      final matchesFavorites = !showFavoritesOnly || favoriteIds.contains(recipe.id);
      return matchesSearch && matchesCuisine && matchesFavorites;
    }).toList();
  }

  List<Recipe> _sortRecipes(List<Recipe> recipes, SortOption option) {
    final sorted = List<Recipe>.from(recipes);
    switch (option) {
      case SortOption.name:
        sorted.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case SortOption.rating:
        sorted.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.time:
        sorted.sort((a, b) =>
            (a.prepTimeMinutes + a.cookTimeMinutes).compareTo(b.prepTimeMinutes + b.cookTimeMinutes));
        break;
    }
    return sorted;
  }
}
