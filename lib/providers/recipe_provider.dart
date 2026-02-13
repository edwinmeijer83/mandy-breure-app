import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/recipe.dart';
import 'auth_provider.dart';

// Recipe filter state
class RecipeFilters {
  final String? searchQuery;
  final String? recipeType;
  final int? maxPrepTime;
  final int? maxCalories;
  final int? minCalories;
  final int? complexity;
  final List<int> excludedAllergenIds;
  final List<int> excludedIngredientIds;
  final String sortBy;

  RecipeFilters({
    this.searchQuery,
    this.recipeType,
    this.maxPrepTime,
    this.maxCalories,
    this.minCalories,
    this.complexity,
    this.excludedAllergenIds = const [],
    this.excludedIngredientIds = const [],
    this.sortBy = 'newest',
  });

  RecipeFilters copyWith({
    String? searchQuery,
    String? recipeType,
    int? maxPrepTime,
    int? maxCalories,
    int? minCalories,
    int? complexity,
    List<int>? excludedAllergenIds,
    List<int>? excludedIngredientIds,
    String? sortBy,
  }) {
    return RecipeFilters(
      searchQuery: searchQuery ?? this.searchQuery,
      recipeType: recipeType ?? this.recipeType,
      maxPrepTime: maxPrepTime ?? this.maxPrepTime,
      maxCalories: maxCalories ?? this.maxCalories,
      minCalories: minCalories ?? this.minCalories,
      complexity: complexity ?? this.complexity,
      excludedAllergenIds: excludedAllergenIds ?? this.excludedAllergenIds,
      excludedIngredientIds: excludedIngredientIds ?? this.excludedIngredientIds,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  bool get hasActiveFilters {
    return searchQuery != null ||
        recipeType != null ||
        maxPrepTime != null ||
        maxCalories != null ||
        minCalories != null ||
        complexity != null ||
        excludedAllergenIds.isNotEmpty ||
        excludedIngredientIds.isNotEmpty;
  }
}

// Filter state provider
final recipeFiltersProvider = StateProvider<RecipeFilters>((ref) {
  return RecipeFilters();
});

// Recipe service
final recipeServiceProvider = Provider<RecipeService>((ref) {
  return RecipeService(ref.watch(supabaseClientProvider));
});

// Recipes list provider
final recipesProvider = FutureProvider.autoDispose<List<Recipe>>((ref) async {
  final service = ref.watch(recipeServiceProvider);
  final filters = ref.watch(recipeFiltersProvider);
  return service.fetchRecipes(filters: filters);
});

// Single recipe provider
final recipeDetailProvider = FutureProvider.family<Recipe, String>((ref, recipeId) async {
  final service = ref.watch(recipeServiceProvider);
  return service.fetchRecipeDetail(recipeId);
});

// Similar recipes provider
final similarRecipesProvider = FutureProvider.family<List<Recipe>, String>((ref, recipeId) async {
  final service = ref.watch(recipeServiceProvider);
  return service.fetchSimilarRecipes(recipeId);
});

class RecipeService {
  final SupabaseClient _supabase;

  RecipeService(this._supabase);

  Future<List<Recipe>> fetchRecipes({
    RecipeFilters? filters,
    int page = 0,
    int pageSize = 20,
  }) async {
    var query = _supabase
        .from('recipes')
        .select('''
          *,
          photos:recipe_photos(id, url, sort_order),
          ingredients:recipe_ingredients(
            id, amount, unit, sort_order,
            ingredient:ingredients(
              id, name_nl, name_en,
              allergens:ingredient_allergens(
                allergen:allergens(id, name_nl, name_en)
              )
            )
          ),
          steps:recipe_steps(step_number, instruction)
        ''')
        .eq('status', 'published');

    // Apply filters
    if (filters != null) {
      if (filters.recipeType != null) {
        query = query.eq('recipe_type', filters.recipeType!);
      }

      if (filters.maxPrepTime != null) {
        query = query.lte('prep_time_minutes', filters.maxPrepTime!);
      }

      if (filters.minCalories != null) {
        query = query.gte('calories_per_serving', filters.minCalories!);
      }

      if (filters.maxCalories != null) {
        query = query.lte('calories_per_serving', filters.maxCalories!);
      }

      if (filters.complexity != null) {
        query = query.eq('complexity', filters.complexity!);
      }

      // Search query
      if (filters.searchQuery != null && filters.searchQuery!.isNotEmpty) {
        query = query.textSearch('title', "'${filters.searchQuery}'", 
          config: 'dutch');
      }

      // Sorting
      switch (filters.sortBy) {
        case 'prep_time':
          query = query.order('prep_time_minutes', ascending: true);
          break;
        case 'calories':
          query = query.order('calories_per_serving', ascending: true);
          break;
        case 'complexity':
          query = query.order('complexity', ascending: true);
          break;
        default: // 'newest'
          query = query.order('published_at', ascending: false);
      }
    } else {
      query = query.order('published_at', ascending: false);
    }

    // Pagination
    query = query.range(page * pageSize, (page + 1) * pageSize - 1);

    final response = await query;
    return (response as List).map((json) => Recipe.fromJson(json)).toList();
  }

  Future<Recipe> fetchRecipeDetail(String recipeId) async {
    final response = await _supabase
        .from('recipes')
        .select('''
          *,
          photos:recipe_photos(id, url, sort_order),
          ingredients:recipe_ingredients(
            id, amount, unit, sort_order,
            ingredient:ingredients(
              id, name_nl, name_en,
              allergens:ingredient_allergens(
                allergen:allergens(id, name_nl, name_en)
              )
            )
          ),
          steps:recipe_steps(step_number, instruction)
        ''')
        .eq('id', recipeId)
        .eq('status', 'published')
        .single();

    return Recipe.fromJson(response);
  }

  Future<List<Recipe>> fetchSimilarRecipes(String recipeId, {int limit = 6}) async {
    // Call the Supabase function for similar recipes
    final response = await _supabase
        .rpc('calculate_similar_recipes', params: {
      'current_recipe_id': recipeId,
      'result_limit': limit,
    });

    final recipeIds = (response as List).map((r) => r['recipe_id']).toList();

    if (recipeIds.isEmpty) {
      return [];
    }

    // Fetch full recipe details
    final recipes = await _supabase
        .from('recipes')
        .select('''
          *,
          photos:recipe_photos(id, url, sort_order),
          ingredients:recipe_ingredients(
            id, amount, unit, sort_order,
            ingredient:ingredients(id, name_nl, name_en)
          )
        ''')
        .in_('id', recipeIds)
        .eq('status', 'published');

    return (recipes as List).map((json) => Recipe.fromJson(json)).toList();
  }
}
