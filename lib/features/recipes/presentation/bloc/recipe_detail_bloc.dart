import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/recipes/domain/usecases/get_recipe_detail_usecase.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipe_detail_event.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipe_detail_state.dart';

class RecipeDetailBloc extends Bloc<RecipeDetailEvent, RecipeDetailState> {
  final GetRecipeDetailUseCase _getRecipeDetailUseCase;

  RecipeDetailBloc({required GetRecipeDetailUseCase getRecipeDetailUseCase})
      : _getRecipeDetailUseCase = getRecipeDetailUseCase,
        super(RecipeDetailInitial()) {
    on<LoadRecipeDetailEvent>(_onLoadRecipeDetail);
  }

  Future<void> _onLoadRecipeDetail(
    LoadRecipeDetailEvent event,
    Emitter<RecipeDetailState> emit,
  ) async {
    emit(RecipeDetailLoading());
    try {
      final recipe = await _getRecipeDetailUseCase.execute(event.recipeId);
      emit(RecipeDetailLoaded(recipe));
    } catch (e) {
      emit(RecipeDetailError(e.toString().replaceAll('Failure: ', '')));
    }
  }
}
