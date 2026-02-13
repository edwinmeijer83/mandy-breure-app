import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/recipe_provider.dart';
import '../../models/recipe.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/recipe_card.dart';

class RecipeDetailScreen extends ConsumerStatefulWidget {
  final String recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  int _currentServings = 4;
  int _currentPhotoIndex = 0;
  final Set<int> _checkedIngredients = {};
  final Set<int> _checkedSteps = {};

  @override
  Widget build(BuildContext context) {
    final recipeAsync = ref.watch(recipeDetailProvider(widget.recipeId));
    final similarRecipesAsync = ref.watch(similarRecipesProvider(widget.recipeId));

    return Scaffold(
      body: recipeAsync.when(
        data: (recipe) {
          if (_currentServings == 4) {
            _currentServings = recipe.baseServings;
          }

          return CustomScrollView(
            slivers: [
              // App Bar with image carousel
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: recipe.photos.isNotEmpty
                      ? PageView.builder(
                          itemCount: recipe.photos.length,
                          onPageChanged: (index) {
                            setState(() => _currentPhotoIndex = index);
                          },
                          itemBuilder: (context, index) {
                            return CachedNetworkImage(
                              imageUrl: recipe.photos[index].url,
                              fit: BoxFit.cover,
                            );
                          },
                        )
                      : Container(color: Colors.grey[300]),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Photo indicators
                    if (recipe.photos.length > 1)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            recipe.photos.length,
                            (index) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: index == _currentPhotoIndex
                                    ? AppTheme.primaryGreen
                                    : Colors.grey[300],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Title and metadata
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recipe.title,
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(Icons.access_time, 
                                size: 18, 
                                color: AppTheme.textLight),
                              const SizedBox(width: 4),
                              Text('${recipe.prepTimeMinutes} min'),
                              const SizedBox(width: 16),
                              Text(recipe.complexityStars),
                              const SizedBox(width: 16),
                              Text('${_getScaledCalories(recipe)} kcal/portie'),
                            ],
                          ),
                          if (recipe.introText != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              recipe.introText!,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ],
                      ),
                    ),

                    const Divider(height: 1),

                    // Servings selector
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PORTIES',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: AppTheme.textDark,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: _currentServings > 1
                                    ? () => setState(() => _currentServings--)
                                    : null,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppTheme.borderGrey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$_currentServings',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: _currentServings < 8
                                    ? () => setState(() => _currentServings++)
                                    : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const Divider(height: 1),

                    // Ingredients
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'BOODSCHAPPENLIJST',
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: AppTheme.textDark,
                                    ),
                              ),
                              TextButton.icon(
                                onPressed: () => _emailGroceryList(recipe),
                                icon: const Icon(Icons.email_outlined, size: 18),
                                label: const Text('Email lijst'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...recipe.ingredients.map((ingredient) {
                            final scaledAmount = ingredient.getScaledAmount(
                              recipe.baseServings,
                              _currentServings,
                            );
                            return CheckboxListTile(
                              value: _checkedIngredients.contains(
                                ingredient.sortOrder,
                              ),
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    _checkedIngredients.add(ingredient.sortOrder);
                                  } else {
                                    _checkedIngredients.remove(ingredient.sortOrder);
                                  }
                                });
                              },
                              title: Text(
                                '$scaledAmount ${ingredient.unit} ${ingredient.ingredient.nameNl}',
                                style: TextStyle(
                                  decoration: _checkedIngredients.contains(
                                    ingredient.sortOrder,
                                  )
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                            );
                          }).toList(),
                        ],
                      ),
                    ),

                    const Divider(height: 1),

                    // Steps
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BEREIDINGSWIJZE',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: AppTheme.textDark,
                                ),
                          ),
                          const SizedBox(height: 12),
                          ...recipe.steps.map((step) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: CheckboxListTile(
                                value: _checkedSteps.contains(step.stepNumber),
                                onChanged: (value) {
                                  setState(() {
                                    if (value == true) {
                                      _checkedSteps.add(step.stepNumber);
                                    } else {
                                      _checkedSteps.remove(step.stepNumber);
                                    }
                                  });
                                },
                                title: Text(
                                  '${step.stepNumber}. ${step.instruction}',
                                  style: TextStyle(
                                    decoration: _checkedSteps.contains(
                                      step.stepNumber,
                                    )
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                controlAffinity: ListTileControlAffinity.leading,
                                contentPadding: EdgeInsets.zero,
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),

                    const Divider(height: 1),

                    // Similar recipes
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'VERGELIJKBARE RECEPTEN',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: AppTheme.textDark,
                                ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 240,
                            child: similarRecipesAsync.when(
                              data: (similar) => similar.isEmpty
                                  ? const Center(
                                      child: Text('Geen vergelijkbare recepten'),
                                    )
                                  : ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: similar.length,
                                      itemBuilder: (context, index) {
                                        return SizedBox(
                                          width: 160,
                                          child: RecipeCard(
                                            recipe: similar[index],
                                          ),
                                        );
                                      },
                                    ),
                              loading: () => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              error: (_, __) => const Center(
                                child: Text('Kon niet laden'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Fout: $error'),
        ),
      ),
    );
  }

  int _getScaledCalories(Recipe recipe) {
    final totalCalories = recipe.caloriesPerServing * recipe.baseServings;
    return (totalCalories / _currentServings).round();
  }

  Future<void> _emailGroceryList(Recipe recipe) async {
    final buffer = StringBuffer();
    buffer.writeln('Boodschappen voor ${recipe.title}\n');
    
    for (final ingredient in recipe.ingredients) {
      final scaledAmount = ingredient.getScaledAmount(
        recipe.baseServings,
        _currentServings,
      );
      buffer.writeln('• $scaledAmount ${ingredient.unit} ${ingredient.ingredient.nameNl}');
    }

    final subject = Uri.encodeComponent('Boodschappen voor ${recipe.title}');
    final body = Uri.encodeComponent(buffer.toString());
    final emailUrl = 'mailto:?subject=$subject&body=$body';

    if (await canLaunchUrl(Uri.parse(emailUrl))) {
      await launchUrl(Uri.parse(emailUrl));
    }
  }
}
