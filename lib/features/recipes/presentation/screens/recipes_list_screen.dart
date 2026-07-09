import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:recipe_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipes_bloc.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipes_event.dart';
import 'package:recipe_app/features/recipes/presentation/bloc/recipes_state.dart';
import 'package:recipe_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:recipe_app/features/auth/presentation/screens/login_screen.dart';
import 'package:recipe_app/features/recipes/presentation/screens/recipe_detail_screen.dart';
import 'package:shimmer/shimmer.dart';

class RecipesListScreen extends StatefulWidget {
  const RecipesListScreen({super.key});

  @override
  State<RecipesListScreen> createState() => _RecipesListScreenState();
}

class _RecipesListScreenState extends State<RecipesListScreen> {
  final TextEditingController _searchController = TextEditingController();
  late ScrollController _scrollController;
  int _visibleCount = 10;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    context.read<RecipesBloc>().add(const LoadRecipesEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      final recipesState = context.read<RecipesBloc>().state;
      if (recipesState is RecipesLoaded) {
        final displayed = recipesState.displayedRecipes;
        if (_visibleCount < displayed.length) {
          setState(() {
            _visibleCount = (_visibleCount + 10).clamp(0, displayed.length);
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is Unauthenticated) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }
          },
        ),
        BlocListener<RecipesBloc, RecipesState>(
          listener: (context, state) {
            if (state is RecipesLoaded) {
              setState(() {
                _visibleCount = 10;
              });
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
        title: const Text(
          'Gourmet Recipes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        actions: [
          BlocBuilder<RecipesBloc, RecipesState>(
            builder: (context, state) {
              if (state is RecipesLoaded) {
                return PopupMenuButton<SortOption>(
                  icon: const Icon(Icons.sort),
                  tooltip: 'Sort Recipes',
                  onSelected: (option) {
                    context.read<RecipesBloc>().add(SortRecipesEvent(option));
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: SortOption.name,
                      child: Text('Sort by Name'),
                    ),
                    const PopupMenuItem(
                      value: SortOption.rating,
                      child: Text('Sort by Rating'),
                    ),
                    const PopupMenuItem(
                      value: SortOption.time,
                      child: Text('Sort by Cook Time'),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () {
              showDialog(
                context: context,
                builder: (dialogCtx) => AlertDialog(
                  title: const Text('Sign Out'),
                  content: const Text('Are you sure you want to sign out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade800,
                      ),
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        context.read<AuthBloc>().add(LogoutRequestedEvent());
                      },
                      child: const Text('Logout', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (query) {
                      context.read<RecipesBloc>().add(SearchRecipesEvent(query));
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by name or tags...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                context.read<RecipesBloc>().add(const SearchRecipesEvent(''));
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Theme.of(context).cardColor,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.orange.shade800, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                BlocBuilder<RecipesBloc, RecipesState>(
                  builder: (context, state) {
                    if (state is RecipesLoaded) {
                      final showFavorites = state.showFavoritesOnly;
                      return IconButton(
                        icon: Icon(
                          showFavorites ? Icons.favorite : Icons.favorite_border,
                          color: showFavorites ? Colors.red : Colors.grey,
                        ),
                        tooltip: showFavorites ? 'Show All' : 'Show Favorites',
                        onPressed: () {
                          context.read<RecipesBloc>().add(ToggleShowFavoritesOnlyEvent());
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),

          // Main content
          Expanded(
            child: BlocBuilder<RecipesBloc, RecipesState>(
              builder: (context, state) {
                if (state is RecipesLoading) {
                  return _buildSkeletonLoader();
                } else if (state is RecipesLoaded) {
                  return Column(
                    children: [
                      // Cuisine filters
                      _buildCuisineFilters(state),
                      const SizedBox(height: 8),
                      // Grid list of recipes
                      Expanded(
                        child: RefreshIndicator(
                          color: Colors.orange.shade800,
                          onRefresh: () async {
                            context.read<RecipesBloc>().add(const LoadRecipesEvent(forceRefresh: true));
                          },
                          child: state.displayedRecipes.isEmpty
                              ? _buildEmptyState()
                              : GridView.builder(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 220,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                    childAspectRatio: 0.72,
                                  ),
                                  itemCount: state.displayedRecipes.take(_visibleCount).length +
                                      (_visibleCount < state.displayedRecipes.length ? 2 : 0),
                                  itemBuilder: (context, index) {
                                    final displayed = state.displayedRecipes;
                                    if (index >= displayed.take(_visibleCount).length) {
                                      return _buildShimmerCard();
                                    }
                                    final recipe = displayed[index];
                                    return _buildRecipeCard(recipe);
                                  },
                                ),
                        ),
                      ),
                    ],
                  );
                } else if (state is RecipesError) {
                  return _buildErrorState(state.message);
                }
                return Container();
              },
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildCuisineFilters(RecipesLoaded state) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        padding: const EdgeInsets.only(left: 16),
        scrollDirection: Axis.horizontal,
        itemCount: state.cuisines.length,
        itemBuilder: (context, index) {
          final cuisine = state.cuisines[index];
          final isSelected = state.selectedCuisine == cuisine;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(cuisine),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  context.read<RecipesBloc>().add(FilterRecipesEvent(cuisine));
                }
              },
              selectedColor: Colors.orange.shade800,
              backgroundColor: Theme.of(context).brightness == Brightness.light
                  ? Colors.grey.shade200
                  : Colors.grey.shade800,
              labelStyle: TextStyle(
                color: isSelected
                    ? Colors.white
                    : (Theme.of(context).brightness == Brightness.light
                        ? Colors.black87
                        : Colors.white70),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecipeCard(dynamic recipe) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RecipeDetailScreen(recipeId: recipe.id, recipeName: recipe.name),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.grey.shade200
                  : Colors.black38,
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    recipe.image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.broken_image, color: Colors.grey, size: 40),
                      );
                    },
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: BlocBuilder<RecipesBloc, RecipesState>(
                      builder: (context, state) {
                        if (state is RecipesLoaded) {
                          final isFavorite = state.favoriteIds.contains(recipe.id);
                          return GestureDetector(
                            onTap: () {
                              context.read<RecipesBloc>().add(ToggleFavoriteEvent(recipe.id));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(120),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border,
                                color: isFavorite ? Colors.red : Colors.white,
                                size: 18,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(153),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 2),
                          Text(
                            recipe.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Details
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.cuisine,
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recipe.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${recipe.prepTimeMinutes + recipe.cookTimeMinutes} mins',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.72,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShimmerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.2),
        const Icon(Icons.search_off, size: 80, color: Colors.grey),
        const SizedBox(height: 16),
        const Text(
          'No Recipes Found',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Try adjusting your filters or search keywords.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text(
              'Something went wrong',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade800,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                context.read<RecipesBloc>().add(const LoadRecipesEvent(forceRefresh: true));
              },
              child: const Text('Try Again', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
