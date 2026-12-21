import 'package:carnet_recettes/models/ingredient.dart';
import 'package:carnet_recettes/models/recipe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Recette de référence : crêpes pour 4 personnes.
  late Recipe crepes;

  setUp(() {
    crepes = const Recipe(
      id: '1',
      title: 'Crêpes',
      baseServings: 4,
      ingredients: [
        Ingredient(name: 'Farine', quantity: 200, unit: 'g'),
        Ingredient(name: 'Lait', quantity: 0.5, unit: 'L'),
        Ingredient(name: 'Oeufs', quantity: 2),
      ],
    );
  });

  group('Recalcul des quantités (règle du sujet 15)', () {
    test('même nombre de personnes : les quantités ne changent pas', () {
      final result = crepes.ingredientsFor(4);
      expect(result[0].quantity, closeTo(200, 0.001));
      expect(result[1].quantity, closeTo(0.5, 0.001));
      expect(result[2].quantity, closeTo(2, 0.001));
    });

    test('on double les personnes (4 -> 8) : quantités doublées', () {
      final result = crepes.ingredientsFor(8);
      expect(result[0].quantity, closeTo(400, 0.001));
      expect(result[1].quantity, closeTo(1, 0.001));
      expect(result[2].quantity, closeTo(4, 0.001));
    });

    test('on réduit de moitié (4 -> 2) : quantités divisées par 2', () {
      final result = crepes.ingredientsFor(2);
      expect(result[0].quantity, closeTo(100, 0.001));
      expect(result[1].quantity, closeTo(0.25, 0.001));
      expect(result[2].quantity, closeTo(1, 0.001));
    });

    test('résultat arrondi à 2 décimales (100 g pour 3 -> 1 personne)', () {
      const soupe = Recipe(
        id: '2',
        title: 'Soupe',
        baseServings: 3,
        ingredients: [Ingredient(name: 'Poireaux', quantity: 100, unit: 'g')],
      );
      final result = soupe.ingredientsFor(1);
      expect(result[0].quantity, closeTo(33.33, 0.001));
    });

    test('zéro personne : lance une erreur', () {
      expect(() => crepes.ingredientsFor(0), throwsArgumentError);
    });

    test('nombre de personnes négatif : lance une erreur', () {
      expect(() => crepes.ingredientsFor(-3), throwsArgumentError);
    });

    test('la recette d\'origine n\'est jamais modifiée par le calcul', () {
      crepes.ingredientsFor(10);
      expect(crepes.ingredients[0].quantity, 200);
      expect(crepes.baseServings, 4);
    });
  });

  group('Affichage et sauvegarde', () {
    test('displayQuantity et toJson/fromJson restent cohérents', () {
      // Affichage : pas de ".0" inutile, 2 décimales maximum.
      expect(const Ingredient(name: 'a', quantity: 2.0).displayQuantity, '2');
      expect(const Ingredient(name: 'a', quantity: 1.5).displayQuantity, '1.5');
      expect(const Ingredient(name: 'a', quantity: 33.333).displayQuantity,
          '33.33');

      // JSON : aller-retour sans perte.
      final copy = Recipe.fromJson(crepes.toJson());
      expect(copy.id, crepes.id);
      expect(copy.title, crepes.title);
      expect(copy.baseServings, crepes.baseServings);
      expect(copy.ingredients.length, 3);
      expect(copy.ingredients[1].name, 'Lait');
      expect(copy.ingredients[1].quantity, 0.5);
    });
  });
}
