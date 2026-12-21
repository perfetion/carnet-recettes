import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../repositories/recipe_repository.dart';

/// VIEWMODEL de l'écran "liste des recettes".
/// Il garde l'état (liste, chargement) et prévient la vue avec notifyListeners().
class RecipeListViewModel extends ChangeNotifier {
  RecipeListViewModel(this._repository);
  final RecipeRepository _repository;
  List<Recipe> _recipes = [];
  bool _isLoading = true;
  List<Recipe> get recipes => List.unmodifiable(_recipes);
  bool get isLoading => _isLoading;
  Future<void> load() async {
    _recipes = await _repository.loadAll();
    _isLoading = false;
    notifyListeners(); // "la vue doit se redessiner"
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    await load();
  }
}
