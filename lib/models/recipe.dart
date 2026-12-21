import 'ingredient.dart';

/// MODÈLE : une recette, avec la règle métier du sujet 15 :
/// nouvelle quantité = quantité de base × personnes voulues ÷ personnes de base.
class Recipe {
  final String id;
  final String title;
  final int baseServings; // pour combien de personnes la recette est écrite
  final List<Ingredient> ingredients;
  final String? photoPath; // chemin permanent de la photo (peut être absent)

  const Recipe({
    required this.id,
    required this.title,
    required this.baseServings,
    required this.ingredients,
    this.photoPath,
  });

  Recipe copyWith({
    String? id,
    String? title,
    int? baseServings,
    List<Ingredient>? ingredients,
    String? photoPath,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      baseServings: baseServings ?? this.baseServings,
      ingredients: ingredients ?? this.ingredients,
      photoPath: photoPath ?? this.photoPath,
    );
  }

  /// Recalcule les quantités pour [persons] personnes, arrondies à 2 décimales.
  /// La recette d'origine n'est jamais modifiée : on renvoie une nouvelle liste.
  List<Ingredient> ingredientsFor(int persons) {
    if (persons <= 0) {
      throw ArgumentError.value(
          persons, 'persons', 'Le nombre de personnes doit être supérieur à 0');
    }
    if (baseServings <= 0) {
      throw StateError('baseServings doit être supérieur à 0');
    }
    return ingredients.map((ingredient) {
      final scaled = ingredient.quantity * persons / baseServings;
      return ingredient.copyWith(quantity: _round2(scaled));
    }).toList();
  }

  static double _round2(double value) => (value * 100).round() / 100;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'baseServings': baseServings,
    'ingredients': ingredients.map((i) => i.toJson()).toList(),
    'photoPath': photoPath,
  };

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      baseServings: (json['baseServings'] as num).toInt(),
      ingredients: (json['ingredients'] as List<dynamic>)
          .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
          .toList(),
      photoPath: json['photoPath'] as String?,
    );
  }
}
