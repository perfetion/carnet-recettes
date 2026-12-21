import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repositories/recipe_repository.dart';
import 'services/photo_service.dart';
import 'views/recipe_list_screen.dart';

void main() {
  runApp(
    // MultiProvider met à disposition de TOUTE l'app les objets "outils" :
    // chaque ViewModel les récupère avec context.read<...>().
    MultiProvider(
      providers: [
        Provider<RecipeRepository>(create: (_) => RecipeRepository()),
        Provider<PhotoService>(create: (_) => PhotoService()),
      ],
      child: const CarnetApp(),
    ),
  );
}

class CarnetApp extends StatelessWidget {
  const CarnetApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carnet de recettes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigoAccent, useMaterial3: true),
      home: const RecipeListScreen(),
    );
  }
}
