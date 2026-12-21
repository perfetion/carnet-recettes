import 'package:carnet_recettes/models/ingredient.dart';
import 'package:carnet_recettes/models/recipe.dart';
import 'package:carnet_recettes/repositories/recipe_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Recipe makeRecipe(String id, String title) => Recipe(
  id: id,
  title: title,
  baseServings: 4,
  ingredients: const [Ingredient(name: 'Farine', quantity: 200, unit: 'g')],
);

void main() {
  // Faux stockage en mémoire : pas besoin de téléphone.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('upsert ajoute puis remplace sans créer de doublon', () async {
    final repo = RecipeRepository();
    await repo.upsert(makeRecipe('1', 'Crêpes'));
    await repo.upsert(makeRecipe('1', 'Crêpes salées'));

    final all = await repo.loadAll();
    expect(all.length, 1);
    expect(all.first.title, 'Crêpes salées');
  });

  test('delete supprime la bonne recette', () async {
    final repo = RecipeRepository();
    await repo.upsert(makeRecipe('1', 'Crêpes'));
    await repo.upsert(makeRecipe('2', 'Soupe'));
    await repo.delete('1');

    final all = await repo.loadAll();
    expect(all.length, 1);
    expect(all.first.id, '2');
  });

  test('données illisibles : liste vide, pas de plantage', () async {
    SharedPreferences.setMockInitialValues({'recipes': 'pas du json'});
    expect(await RecipeRepository().loadAll(), isEmpty);
  });
}
