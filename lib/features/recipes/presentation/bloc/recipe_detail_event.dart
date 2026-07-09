import 'package:equatable/equatable.dart';

abstract class RecipeDetailEvent extends Equatable {
  const RecipeDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadRecipeDetailEvent extends RecipeDetailEvent {
  final int recipeId;

  const LoadRecipeDetailEvent(this.recipeId);

  @override
  List<Object?> get props => [recipeId];
}
