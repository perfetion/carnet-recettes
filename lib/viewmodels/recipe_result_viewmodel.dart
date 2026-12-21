import 'package:flutter/foundation.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';

/// VIEWMODEL de l'écran "résultat" (écran 2) :
/// garde le nombre de personnes choisi et expose les quantités recalculées.
/// Le CALCUL lui-même est dans le modèle (Recipe.ingredientsFor) : le ViewModel
/// ne fait que l'appeler.
class RecipeResultViewModel extends ChangeNotifier {
  RecipeResultViewModel(this.recipe) : _persons = recipe.baseServings;
  static const int maxPersons = 100;
  final Recipe recipe;
  int _persons;
  int get persons => _persons;

  /// Ingrédients recalculés pour le nombre de personnes actuel.
  List<Ingredient> get ingredients => recipe.ingredientsFor(_persons);
  void increment() {
    if (_persons < maxPersons) {
      _persons++;
      notifyListeners();
    }
  }

  void decrement() {
    if (_persons > 1) {
      _persons--;
      notifyListeners();
    }
  }
}
