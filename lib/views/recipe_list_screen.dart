import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repositories/recipe_repository.dart';
import '../viewmodels/recipe_list_viewmodel.dart';
import 'recipe_form_screen.dart';

/// VUE : page d'accueil = LISTE des recettes enregistrées.
/// La vue ne contient AUCUNE logique : elle affiche ce que dit le ViewModel.
class RecipeListScreen extends StatelessWidget {
  const RecipeListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // ..load() = on crée le ViewModel puis on lance le chargement
      create: (ctx) =>
          RecipeListViewModel(ctx.read<RecipeRepository>())..load(),
      child: const _RecipeListView(),
    );
  }
}

class _RecipeListView extends StatelessWidget {
  const _RecipeListView();

  /// Ouvre un écran puis recharge la liste quand on revient

  Future<void> _open(BuildContext context, Widget screen) async {
    final vm = context.read<RecipeListViewModel>();
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    await vm.load();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context
        .watch<RecipeListViewModel>(); // watch = se redessine si ça change
    Widget body;
    if (vm.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.recipes.isEmpty) {
      body = const Center(child: Text('Aucune recette pour le moment'));
    } else {
      body = ListView.builder(
        itemCount: vm.recipes.length,
        itemBuilder: (context, index) {
          final recipe = vm.recipes[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: recipe.photoPath != null
                  ? FileImage(File(recipe.photoPath!))
                  : null,
              child: recipe.photoPath == null
                  ? const Icon(Icons.restaurant)
                  : null,
            ),
            title: Text(recipe.title),
            subtitle: Text(
              '${recipe.ingredients.length} ingrédients · '
              'pour ${recipe.baseServings} pers.',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => vm.delete(recipe.id),
            ),
            onTap: () => _open(context, RecipeFormScreen(existing: recipe)),
          );
        },
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Carnet de recettes')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(context, const RecipeFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle recette'),
      ),
    );
  }
}
