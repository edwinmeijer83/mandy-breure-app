import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/recipe_card.dart';
import '../../core/theme/app_theme.dart';

class RecipesScreen extends ConsumerWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipesAsync = ref.watch(recipesProvider);
    final filters = ref.watch(recipeFiltersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recepten'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Show search modal
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Show filter modal
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Active filters chips
          if (filters.hasActiveFilters)
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.white,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  if (filters.recipeType != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        label: Text(_getRecipeTypeLabel(filters.recipeType!)),
                        onDeleted: () {
                          ref.read(recipeFiltersProvider.notifier).state =
                              filters.copyWith(recipeType: '');
                        },
                      ),
                    ),
                  if (filters.maxPrepTime != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        label: Text('Max ${filters.maxPrepTime} min'),
                        onDeleted: () {
                          ref.read(recipeFiltersProvider.notifier).state =
                              filters.copyWith(maxPrepTime: null);
                        },
                      ),
                    ),
                  TextButton(
                    onPressed: () {
                      ref.read(recipeFiltersProvider.notifier).state =
                          RecipeFilters();
                    },
                    child: const Text('Reset alle filters'),
                  ),
                ],
              ),
            ),

          // Sort dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                const Text('Sorteer op: '),
                DropdownButton<String>(
                  value: filters.sortBy,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(
                      value: 'newest',
                      child: Text('Nieuwste'),
                    ),
                    DropdownMenuItem(
                      value: 'prep_time',
                      child: Text('Bereidingstijd'),
                    ),
                    DropdownMenuItem(
                      value: 'calories',
                      child: Text('Calorieën'),
                    ),
                    DropdownMenuItem(
                      value: 'complexity',
                      child: Text('Complexiteit'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(recipeFiltersProvider.notifier).state =
                          filters.copyWith(sortBy: value);
                    }
                  },
                ),
              ],
            ),
          ),

          // Recipe grid
          Expanded(
            child: recipesAsync.when(
              data: (recipes) {
                if (recipes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant_menu_outlined,
                          size: 64,
                          color: AppTheme.textLight,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          filters.hasActiveFilters
                              ? 'Geen recepten met deze filters'
                              : 'Geen recepten gevonden',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (filters.hasActiveFilters) ...[
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () {
                              ref.read(recipeFiltersProvider.notifier).state =
                                  RecipeFilters();
                            },
                            child: const Text('Reset Filters'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(recipesProvider);
                  },
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: recipes.length,
                    itemBuilder: (context, index) {
                      return RecipeCard(recipe: recipes[index]);
                    },
                  ),
                );
              },
              loading: () => GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: 6,
                itemBuilder: (context, index) {
                  return Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            color: Colors.grey[200],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 16,
                                width: double.infinity,
                                color: Colors.grey[200],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 12,
                                width: 100,
                                color: Colors.grey[200],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppTheme.errorRed,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Kon recepten niet laden',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(recipesProvider),
                      child: const Text('Probeer Opnieuw'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getRecipeTypeLabel(String type) {
    switch (type) {
      case 'breakfast':
        return 'Ontbijt';
      case 'lunch':
        return 'Lunch';
      case 'dinner':
        return 'Diner';
      case 'snack':
        return 'Snack';
      default:
        return type;
    }
  }
}
