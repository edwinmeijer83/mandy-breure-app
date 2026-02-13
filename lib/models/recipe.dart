import 'ingredient.dart';

class Recipe {
  final String id;
  final String title;
  final String slug;
  final String recipeType;
  final int prepTimeMinutes;
  final int complexity;
  final int caloriesPerServing;
  final int baseServings;
  final String? introText;
  final String? thumbnailUrl;
  final List<RecipePhoto> photos;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;
  final DateTime? publishedAt;

  Recipe({
    required this.id,
    required this.title,
    required this.slug,
    required this.recipeType,
    required this.prepTimeMinutes,
    required this.complexity,
    required this.caloriesPerServing,
    required this.baseServings,
    this.introText,
    this.thumbnailUrl,
    this.photos = const [],
    this.ingredients = const [],
    this.steps = const [],
    this.publishedAt,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'],
      title: json['title'],
      slug: json['slug'],
      recipeType: json['recipe_type'],
      prepTimeMinutes: json['prep_time_minutes'],
      complexity: json['complexity'],
      caloriesPerServing: json['calories_per_serving'],
      baseServings: json['base_servings'] ?? 4,
      introText: json['intro_text'],
      thumbnailUrl: json['thumbnail_url'],
      photos: (json['photos'] as List<dynamic>?)
              ?.map((p) => RecipePhoto.fromJson(p))
              .toList() ??
          [],
      ingredients: (json['ingredients'] as List<dynamic>?)
              ?.map((i) => RecipeIngredient.fromJson(i))
              .toList() ??
          [],
      steps: (json['steps'] as List<dynamic>?)
              ?.map((s) => RecipeStep.fromJson(s))
              .toList() ??
          [],
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'])
          : null,
    );
  }

  String get recipeTypeDisplay {
    switch (recipeType) {
      case 'breakfast':
        return 'Ontbijt';
      case 'lunch':
        return 'Lunch';
      case 'dinner':
        return 'Diner';
      case 'snack':
        return 'Snack';
      default:
        return recipeType;
    }
  }

  String get complexityStars {
    return '⭐' * complexity;
  }
}

class RecipePhoto {
  final String id;
  final String url;
  final int sortOrder;

  RecipePhoto({
    required this.id,
    required this.url,
    required this.sortOrder,
  });

  factory RecipePhoto.fromJson(Map<String, dynamic> json) {
    return RecipePhoto(
      id: json['id'],
      url: json['url'],
      sortOrder: json['sort_order'] ?? 0,
    );
  }
}

class RecipeIngredient {
  final String id;
  final Ingredient ingredient;
  final double amount;
  final String unit;
  final int sortOrder;

  RecipeIngredient({
    required this.id,
    required this.ingredient,
    required this.amount,
    required this.unit,
    required this.sortOrder,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      id: json['id'],
      ingredient: Ingredient.fromJson(json['ingredient']),
      amount: (json['amount'] as num).toDouble(),
      unit: json['unit'],
      sortOrder: json['sort_order'] ?? 0,
    );
  }

  // Scale ingredient amount based on serving size
  String getScaledAmount(int baseServings, int newServings) {
    final multiplier = newServings / baseServings;
    final scaledAmount = amount * multiplier;

    switch (unit.toLowerCase()) {
      case 'stuks':
      case 'stuk':
      case 'eieren':
      case 'ei':
        int rounded = scaledAmount.round();
        return rounded == 0 ? '1' : rounded.toString();

      case 'el':
      case 'eetlepel':
      case 'tl':
      case 'theelepel':
        double rounded = (scaledAmount * 2).round() / 2;
        return rounded == 0 ? '0.5' : _formatDecimal(rounded);

      case 'g':
      case 'gram':
        if (scaledAmount < 100) {
          int rounded = (scaledAmount / 5).round() * 5;
          return (rounded == 0 ? 5 : rounded).toString();
        } else {
          int rounded = (scaledAmount / 10).round() * 10;
          return rounded.toString();
        }

      case 'ml':
      case 'milliliter':
        if (scaledAmount < 100) {
          int rounded = (scaledAmount / 5).round() * 5;
          return (rounded == 0 ? 5 : rounded).toString();
        } else {
          int rounded = (scaledAmount / 10).round() * 10;
          return rounded.toString();
        }

      default:
        return _formatDecimal(scaledAmount);
    }
  }

  String _formatDecimal(double value) {
    String formatted = value.toStringAsFixed(1);
    if (formatted.endsWith('.0')) {
      return formatted.substring(0, formatted.length - 2);
    }
    return formatted;
  }
}

class RecipeStep {
  final int stepNumber;
  final String instruction;

  RecipeStep({
    required this.stepNumber,
    required this.instruction,
  });

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(
      stepNumber: json['step_number'],
      instruction: json['instruction'],
    );
  }
}
