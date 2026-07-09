import 'package:equatable/equatable.dart';
import 'package:recipe_app/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipes_event.dart';

abstract class RecipesState extends Equatable {
  const RecipesState();

  @override
  List<Object?> get props => [];
}

class RecipesInitial extends RecipesState {}

class RecipesLoading extends RecipesState {}

class RecipesLoaded extends RecipesState {
  final List<Recipe> recipes;
  final List<Recipe> displayedRecipes;
  final String searchQuery;
  final String selectedCuisine;
  final List<String> cuisines;
  final SortOption sortOption;
  final List<int> favoriteIds;
  final bool showFavoritesOnly;

  const RecipesLoaded({
    required this.recipes,
    required this.displayedRecipes,
    this.searchQuery = '',
    this.selectedCuisine = 'All',
    required this.cuisines,
    this.sortOption = SortOption.name,
    this.favoriteIds = const [],
    this.showFavoritesOnly = false,
  });

  RecipesLoaded copyWith({
    List<Recipe>? recipes,
    List<Recipe>? displayedRecipes,
    String? searchQuery,
    String? selectedCuisine,
    List<String>? cuisines,
    SortOption? sortOption,
    List<int>? favoriteIds,
    bool? showFavoritesOnly,
  }) {
    return RecipesLoaded(
      recipes: recipes ?? this.recipes,
      displayedRecipes: displayedRecipes ?? this.displayedRecipes,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCuisine: selectedCuisine ?? this.selectedCuisine,
      cuisines: cuisines ?? this.cuisines,
      sortOption: sortOption ?? this.sortOption,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      showFavoritesOnly: showFavoritesOnly ?? this.showFavoritesOnly,
    );
  }

  @override
  List<Object?> get props => [
        recipes,
        displayedRecipes,
        searchQuery,
        selectedCuisine,
        cuisines,
        sortOption,
        favoriteIds,
        showFavoritesOnly,
      ];
}

class RecipesError extends RecipesState {
  final String message;

  const RecipesError(this.message);

  @override
  List<Object?> get props => [message];
}
