import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/core/utils/injection_container.dart';
import 'package:recipe_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:recipe_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:recipe_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipe_detail_bloc.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipes_bloc.dart';

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => sl<AuthBloc>()..add(AppStartedEvent()),
        ),
        BlocProvider<RecipesBloc>(
          create: (_) => sl<RecipesBloc>(),
        ),
        BlocProvider<RecipeDetailBloc>(
          create: (_) => sl<RecipeDetailBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'Gourmet Recipes',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system, // Supports automatic light/dark mode based on system settings
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.orange,
            primary: Colors.orange.shade800,
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.orange,
            primary: Colors.orange.shade800,
            brightness: Brightness.dark,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
