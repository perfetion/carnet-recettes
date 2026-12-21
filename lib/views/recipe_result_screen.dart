import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../viewmodels/recipe_result_viewmodel.dart';

/// VUE : ÉCRAN 2 = résultat du calcul.
/// L'utilisateur change le nombre de personnes avec - / + et les quantités
/// se recalculent. Le bouton "retour" (flèche de la barre du haut ou bouton
/// du bas) revient au formulaire pour modifier les ingrédients.
class RecipeResultScreen extends StatelessWidget {
  const RecipeResultScreen({super.key, required this.recipe});
  final Recipe recipe;
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecipeResultViewModel(recipe),
      child: const _RecipeResultBody(),
    );
  }
}

class _RecipeResultBody extends StatelessWidget {
  const _RecipeResultBody();
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecipeResultViewModel>();
    final recipe = vm.recipe;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      // La flèche "retour" de l'AppBar est ajoutée automatiquement par Flutter.
      appBar: AppBar(title: Text(recipe.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (recipe.photoPath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(recipe.photoPath!),
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 16),
          // ----- Sélecteur du nombre de personnes -----
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                onPressed: vm.decrement,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${vm.persons} personne${vm.persons > 1 ? 's' : ''}',

                  style: textTheme.titleLarge,
                ),
              ),
              IconButton.filledTonal(
                onPressed: vm.increment,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Recette de base : ${recipe.baseServings} personnes',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const Divider(height: 32),
          // ----- Quantités recalculées -----
          for (final ingredient in vm.ingredients)
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text(ingredient.name),
              trailing: Text(
                '${ingredient.displayQuantity} ${ingredient.unit}'.trim(),
                style: textTheme.titleMedium,
              ),
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context).pop(), // retour au formulaire
            icon: const Icon(Icons.edit),
            label: const Text('Modifier les ingrédients'),
          ),
        ],
      ),
    );
  }
}
