import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';

/// COUCHE DONNÉES : lit et écrit les recettes sur le téléphone.
/// Toutes les recettes sont stockées sous une seule clé, en une chaîne JSON.
/// Les ViewModels ne savent pas COMMENT on sauvegarde : ils appellent
/// seulement loadAll, upsert et delete.
class RecipeRepository {
  static const _key = 'recipes';

  /// Renvoie toutes les recettes. Si rien n'est enregistré, ou si les
  /// données sont illisibles, renvoie une liste vide (l'app ne plante pas).
  Future<List<Recipe>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return []; // texte qui n'est pas du JSON valide
    } on TypeError {
      return []; // JSON valide mais de structure inattendue
    }
  }

  Future<void> _saveAll(List<Recipe> recipes) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(recipes.map((r) => r.toJson()).toList());
    final ok = await prefs.setString(_key, raw);
    if (!ok) throw Exception("Impossible d'enregistrer les recettes");
  }

  /// Ajoute la recette, ou remplace celle qui a le même id (pas de doublon).
  Future<void> upsert(Recipe recipe) async {
    final recipes = await loadAll();
    final index = recipes.indexWhere((r) => r.id == recipe.id);
    if (index >= 0) {
      recipes[index] = recipe;
    } else {
      recipes.add(recipe);
    }
    await _saveAll(recipes);
  }

  Future<void> delete(String id) async {
    final recipes = await loadAll();
    recipes.removeWhere((r) => r.id == id);
    await _saveAll(recipes);
  }
}
