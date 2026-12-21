/// MODÈLE : un ingrédient (nom, quantité, unité).
/// Classe immuable : on ne la modifie jamais, on en crée une copie (copyWith).
class Ingredient {
  final String name;
  final double quantity;
  final String unit; // "g", "L"... peut être vide (ex : 2 œufs)

  const Ingredient({
    required this.name,
    required this.quantity,
    this.unit = '',
  });

  Ingredient copyWith({String? name, double? quantity, String? unit}) {
    return Ingredient(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
    );
  }

  /// Quantité prête à afficher : 2 décimales maximum, sans ".0" inutile.
  /// 2.0 -> "2" | 1.5 -> "1.5" | 33.333 -> "33.33"
  String get displayQuantity {
    final rounded = (quantity * 100).round() / 100;
    return rounded == rounded.truncateToDouble()
        ? rounded.toInt().toString()
        : rounded.toString();
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'quantity': quantity,
    'unit': unit,
  };

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String? ?? '',
    );
  }
}
