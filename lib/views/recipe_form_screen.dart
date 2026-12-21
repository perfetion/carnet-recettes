import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../repositories/recipe_repository.dart';
import '../services/photo_service.dart';
import '../viewmodels/recipe_form_viewmodel.dart';
import 'recipe_result_screen.dart';

/// VUE : ÉCRAN 1 = formulaire (nom, personnes, ingrédients, photo).
/// [existing] est rempli quand on modifie une recette déjà enregistrée.
class RecipeFormScreen extends StatelessWidget {
  const RecipeFormScreen({super.key, this.existing});
  final Recipe? existing;
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => RecipeFormViewModel(
        ctx.read<RecipeRepository>(),
        ctx.read<PhotoService>(),
        existing: existing,
      ),
      child: const _RecipeFormBody(),
    );
  }
}

/// Une ligne d'ingrédient = 3 contrôleurs de texte (nom, quantité, unité).
/// Les TextEditingController sont de l'affichage : ils restent dans la vue.
class _IngredientFields {
  final name = TextEditingController();
  final quantity = TextEditingController();
  final unit = TextEditingController();
  void dispose() {
    name.dispose();
    quantity.dispose();
    unit.dispose();
  }
}

class _RecipeFormBody extends StatefulWidget {
  const _RecipeFormBody();
  @override
  State<_RecipeFormBody> createState() => _RecipeFormBodyState();
}

class _RecipeFormBodyState extends State<_RecipeFormBody> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _servingsCtrl = TextEditingController(text: '4');
  final List<_IngredientFields> _rows = [];
  @override
  void initState() {
    super.initState();
    // Si on modifie une recette existante, on pré-remplit les champs.
    final existing = context.read<RecipeFormViewModel>().initial;
    if (existing != null) {
      _titleCtrl.text = existing.title;
      _servingsCtrl.text = existing.baseServings.toString();
      for (final ingredient in existing.ingredients) {
        final row = _IngredientFields();
        row.name.text = ingredient.name;
        row.quantity.text = ingredient.displayQuantity;
        row.unit.text = ingredient.unit;
        _rows.add(row);
      }
    }
    if (_rows.isEmpty) _rows.add(_IngredientFields());
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _servingsCtrl.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addRow() => setState(() => _rows.add(_IngredientFields()));
  void _removeRow(int index) {
    final row = _rows[index];
    setState(() => _rows.removeAt(index));
    // On libère les contrôleurs APRÈS le redessin, sinon Flutter signale une erreur.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  Future<void> _submit() async {
    // validate() appelle tous les validator et affiche les messages d'erreur.
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<RecipeFormViewModel>();
    final navigator = Navigator.of(context);
    final recipe = await vm.save(
      title: _titleCtrl.text,
      servings: _servingsCtrl.text,
      drafts: _rows
          .map(
            (r) => IngredientDraft(r.name.text, r.quantity.text, r.unit.text),
          )
          .toList(),
    );
    if (!mounted) return;
    // push (et non pushReplacement) : le bouton "retour" de l'écran 2
    // ramène ici, pour modifier les ingrédients.
    navigator.push(
      MaterialPageRoute(builder: (_) => RecipeResultScreen(recipe: recipe)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecipeFormViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          vm.initial == null ? 'Nouvelle recette' : 'Modifier la recette',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ----- Photo -----
            Container(
              height: 180,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: vm.photoPath == null
                  ? const Center(child: Icon(Icons.restaurant, size: 48))
                  : Image.file(
                      File(vm.photoPath!),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (context, error, stack) => const Center(
                        child: Icon(Icons.broken_image, size: 48),
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: vm.takePhoto,
              icon: const Icon(Icons.photo_camera),
              label: Text(
                vm.photoPath == null
                    ? 'Prendre une photo du plat'
                    : 'Reprendre la photo',
              ),
            ),
            if (vm.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  vm.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 16),
            // ----- Nom + nombre de personnes -----

            TextFormField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nom du plat',
                border: OutlineInputBorder(),
              ),
              validator: vm.validateTitle,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _servingsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Recette pour combien de personnes ?',
                border: OutlineInputBorder(),
              ),
              validator: vm.validateServings,
            ),
            const SizedBox(height: 20),
            // ----- Ingrédients -----
            Text('Ingrédients', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (var i = 0; i < _rows.length; i++) _buildIngredientRow(i, vm),
            TextButton.icon(
              onPressed: _addRow,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un ingrédient'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: vm.isSaving ? null : _submit,
              icon: const Icon(Icons.calculate),
              label: const Text('Enregistrer et calculer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIngredientRow(int index, RecipeFormViewModel vm) {
    final row = _rows[index];
    return Padding(
      key: ObjectKey(row), // clé stable : chaque ligne garde ses propres champs
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: row.name,
              decoration: const InputDecoration(
                labelText: 'Ingrédient',
                border: OutlineInputBorder(),
              ),
              validator: vm.validateIngredientName,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: TextFormField(
              controller: row.quantity,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Qté',
                border: OutlineInputBorder(),
              ),
              validator: vm.validateQuantity,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 70,
            child: TextFormField(
              controller: row.unit,
              decoration: const InputDecoration(
                labelText: 'Unité',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          IconButton(
            onPressed: _rows.length > 1 ? () => _removeRow(index) : null,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}
