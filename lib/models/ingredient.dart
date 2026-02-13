class Ingredient {
  final int id;
  final String nameNl;
  final String nameEn;
  final List<Allergen> allergens;

  Ingredient({
    required this.id,
    required this.nameNl,
    required this.nameEn,
    this.allergens = const [],
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'],
      nameNl: json['name_nl'],
      nameEn: json['name_en'],
      allergens: (json['allergens'] as List<dynamic>?)
              ?.map((a) => Allergen.fromJson(a['allergen']))
              .toList() ??
          [],
    );
  }
}

class Allergen {
  final int id;
  final String nameNl;
  final String nameEn;

  Allergen({
    required this.id,
    required this.nameNl,
    required this.nameEn,
  });

  factory Allergen.fromJson(Map<String, dynamic> json) {
    return Allergen(
      id: json['id'],
      nameNl: json['name_nl'],
      nameEn: json['name_en'],
    );
  }
}
