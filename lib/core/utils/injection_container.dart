import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:recipe_app/core/network/api_client.dart';
import 'package:recipe_app/core/storage/local_storage_service.dart';
import 'package:recipe_app/core/storage/secure_storage_service.dart';
import 'package:recipe_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:recipe_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:recipe_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:recipe_app/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:recipe_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:recipe_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:recipe_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:recipe_app/features/recipes/data/datasources/recipes_local_data_source.dart';
import 'package:recipe_app/features/recipes/data/datasources/recipes_remote_data_source.dart';
import 'package:recipe_app/features/recipes/data/repositories/recipes_repository_impl.dart';
import 'package:recipe_app/features/recipes/domain/repositories/recipes_repository.dart';
import 'package:recipe_app/features/recipes/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:recipe_app/features/recipes/domain/usecases/get_recipe_detail_usecase.dart';
import 'package:recipe_app/features/recipes/domain/usecases/get_recipes_usecase.dart';
import 'package:recipe_app/features/recipes/domain/usecases/toggle_favorite_usecase.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipe_detail_bloc.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipes_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());

  // Core Services
  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService(sl(), sl()));
  sl.registerLazySingleton<LocalStorageService>(() => LocalStorageService(sl()));
  
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      secureStorage: sl(),
      onRefreshFailed: () async {
        // Trigger a force logout by calling AuthRepository's logout
        await sl<AuthRepository>().logout();
      },
    ),
  );

  // --- Auth Feature ---
  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(sl<ApiClient>().dio));
  
  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl(), sl()),
  );

  // Use Cases
  sl.registerLazySingleton<LoginUseCase>(() => LoginUseCase(sl()));
  sl.registerLazySingleton<LogoutUseCase>(() => LogoutUseCase(sl()));
  sl.registerLazySingleton<CheckAuthStatusUseCase>(() => CheckAuthStatusUseCase(sl()));

  // BLoC
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: sl(),
      logoutUseCase: sl(),
      checkAuthStatusUseCase: sl(),
      authRepository: sl(),
    ),
  );

  // --- Recipes Feature ---
  // Data Sources
  sl.registerLazySingleton<RecipesRemoteDataSource>(() => RecipesRemoteDataSourceImpl(sl<ApiClient>().dio));
  sl.registerLazySingleton<RecipesLocalDataSource>(() => RecipesLocalDataSourceImpl(sl()));

  // Repository
  sl.registerLazySingleton<RecipesRepository>(
    () => RecipesRepositoryImpl(sl(), sl()),
  );

  // Use Cases
  sl.registerLazySingleton<GetRecipesUseCase>(() => GetRecipesUseCase(sl()));
  sl.registerLazySingleton<GetRecipeDetailUseCase>(() => GetRecipeDetailUseCase(sl()));
  sl.registerLazySingleton<ToggleFavoriteUseCase>(() => ToggleFavoriteUseCase(sl()));
  sl.registerLazySingleton<GetFavoriteIdsUseCase>(() => GetFavoriteIdsUseCase(sl()));

  // BLoCs
  sl.registerFactory<RecipesBloc>(
    () => RecipesBloc(
      getRecipesUseCase: sl(),
      toggleFavoriteUseCase: sl(),
      getFavoriteIdsUseCase: sl(),
    ),
  );
  sl.registerFactory<RecipeDetailBloc>(() => RecipeDetailBloc(getRecipeDetailUseCase: sl()));
}
