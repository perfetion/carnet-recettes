# Carnet de recettes avec photo

Projet de Programmation Mobile, L3 Informatique, Université de Kinshasa (UNIKIN), année académique 2026-2027.
Titulaire du cours : Prof. Justin Nduhura.

## Groupe

| Membre | Rôle principal |
|--------|----------------|
| MBWINI Geni | Modèles, tests, sauvegarde, service photo, GitHub et APK |
| KALUBI théo | ViewModels, écran Liste, rapport |
| NGALAMULUME Jonas | Écrans Formulaire et Résultat, présentation |

## Sujet

Sujet N°15 : Carnet de recettes avec photo.

L'utilisateur enregistre une recette (ingrédients, quantités, unités, photo du plat prise avec la caméra) pour un certain nombre de personnes. L'application recalcule ensuite automatiquement les quantités pour un autre nombre de personnes.

Règle métier testée :

    nouvelle quantité = quantité de base × personnes voulues ÷ personnes de base

## Fonctionnalités

- Liste des recettes enregistrées, conservées après fermeture de l'application
- Formulaire avec validation : nom du plat, nombre de personnes, ingrédients (nom, quantité, unité)
- Photo du plat prise avec la caméra du téléphone
- Écran de résultat : choix du nombre de personnes, quantités recalculées, retour pour modifier

## Architecture MVVM

    lib/
      main.dart
      models/         Ingredient, Recipe (données + règle de calcul)
      viewmodels/     RecipeListViewModel, RecipeFormViewModel, RecipeResultViewModel
      views/          RecipeListScreen, RecipeFormScreen, RecipeResultScreen
      repositories/   RecipeRepository (sauvegarde avec shared_preferences)
      services/       PhotoService (caméra avec image_picker)
    test/
      recipe_test.dart              8 tests de la règle de calcul
      recipe_repository_test.dart   3 tests de la sauvegarde

- La vue affiche et transmet les actions de l'utilisateur, sans logique.
- Le ViewModel garde l'état de l'écran et prévient la vue avec `notifyListeners()`.
- Le modèle contient les données et la règle de calcul, sans dépendre de Flutter.
- Le repository et le service gèrent la sauvegarde et la caméra.

## Technologies

Flutter, Dart, Android Studio, provider, shared_preferences, image_picker, path_provider, path.

## Captures d'écran

![Liste](screenshots/liste.png)
![Formulaire](screenshots/formulaire.png)
![Résultat](screenshots/resultat.png)

## Installation

Prérequis : Flutter installé, Android Studio, un téléphone Android ou un émulateur.

    git clone https://github.com/perfetion/carnet-recettes.git
    cd carnet-recettes
    flutter pub get

## Exécution

    flutter run

## Tests

    flutter test

## Générer l'APK

    flutter build apk --release

Le fichier se trouve dans `build/app/outputs/flutter-apk/app-release.apk`. Il est aussi joint à la page Releases du dépôt (v1.0).