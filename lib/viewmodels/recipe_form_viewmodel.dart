import 'package:flutter/foundation.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../repositories/recipe_repository.dart';
import '../services/photo_service.dart';

/// Données brutes d'une ligne d'ingrédient, telles que tapées dans les champs
/// (ce sont des textes : la conversion en nombre se fait dans le ViewModel).
class IngredientDraft {
  final String name;
  final String quantity;
  final String unit;
  const IngredientDraft(this.name, this.quantity, this.unit);
}

/// VIEWMODEL de l'écran "formulaire" (écran 1) : saisie + photo + validation.
class RecipeFormViewModel extends ChangeNotifier {
  RecipeFormViewModel(this._repository, this._photoService, {Recipe? existing})
    : initial = existing,
      // Un id est créé une seule fois : ainsi, si l'utilisateur revient depuis
      // l'écran 2 et re-sauvegarde, on MET À JOUR la même recette (pas de doublon).
      _id = existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      _photoPath = existing?.photoPath;
  final RecipeRepository _repository;
  final PhotoService _photoService;

  /// La recette en cours de modification (null = nouvelle recette).
  final Recipe? initial;
  final String _id;
  String? _photoPath;
  bool _isSaving = false;
  String? _errorMessage;
  String? get photoPath => _photoPath;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  // ---------- VALIDATION (branchée sur les TextFormField de la vue) ----------
  // Un validator renvoie null si la valeur est bonne, sinon le message d'erreur.
  String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Donne un nom au plat';
    }
    return null;
  }

  String? validateServings(String? value) {
    final n = int.tryParse((value ?? '').trim());
    if (n == null || n <= 0) return 'Entier > 0';
    return null;
  }

  String? validateIngredientName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Obligatoire';
    return null;
  }

  String? validateQuantity(String? value) {
    final q = parseQuantity(value);
    if (q == null || q <= 0) return 'Nombre > 0';
    return null;
  }

  /// Accepte "1,5" (clavier français) comme "1.5".
  static double? parseQuantity(String? value) {
    return double.tryParse((value ?? '').trim().replaceAll(',', '.'));
  }

  // ---------- ACTIONS ----------
  Future<void> takePhoto() async {
    try {
      final path = await _photoService.takePhoto();
      if (path != null) {
        _photoPath = path;
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = "Impossible d'utiliser la caméra";
    }
    notifyListeners();
  }

  /// Construit la recette à partir des champs et l'enregistre sur le téléphone.
  /// À appeler seulement après formKey.currentState!.validate().
  Future<Recipe> save({
    required String title,
    required String servings,
    required List<IngredientDraft> drafts,
  }) async {
    final recipe = Recipe(
      id: _id,
      title: title.trim(),
      baseServings: int.parse(servings.trim()),
      ingredients: drafts
          .map(
            (d) => Ingredient(
              name: d.name.trim(),
              quantity: parseQuantity(d.quantity) ?? 0,
              unit: d.unit.trim(),
            ),
          )
          .toList(),
      photoPath: _photoPath,
    );
    _isSaving = true;
    notifyListeners();
    await _repository.upsert(recipe);
    _isSaving = false;
    notifyListeners();
    return recipe;
  }
}
