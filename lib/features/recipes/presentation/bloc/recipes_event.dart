import 'package:equatable/equatable.dart';

abstract class RecipesEvent extends Equatable {
  const RecipesEvent();

  @override
  List<Object?> get props => [];
}

class LoadRecipesEvent extends RecipesEvent {
  final bool forceRefresh;

  const LoadRecipesEvent({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

class SearchRecipesEvent extends RecipesEvent {
  final String query;

  const SearchRecipesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterRecipesEvent extends RecipesEvent {
  final String cuisine;

  const FilterRecipesEvent(this.cuisine);

  @override
  List<Object?> get props => [cuisine];
}

enum SortOption { name, rating, time }

class SortRecipesEvent extends RecipesEvent {
  final SortOption sortOption;

  const SortRecipesEvent(this.sortOption);

  @override
  List<Object?> get props => [sortOption];
}

class ToggleFavoriteEvent extends RecipesEvent {
  final int recipeId;

  const ToggleFavoriteEvent(this.recipeId);

  @override
  List<Object?> get props => [recipeId];
}

class ToggleShowFavoritesOnlyEvent extends RecipesEvent {}
