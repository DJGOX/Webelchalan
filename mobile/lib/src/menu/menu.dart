import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../language.dart';
import 'menu_data.dart';

/// One way of having a dish: a size or a flavour.
@immutable
class DishOption {
  const DishOption(this.id, this.name, {this.price});

  final String id;
  final Txt name;

  /// Its own price in cents, when it differs from the dish.
  final int? price;
}

/// The main ingredients, taken from the name of the dish. It is a way to look
/// around the menu, not a statement about diets or allergies.
enum Protein {
  chicken(Txt('Chicken', 'Pollo')),
  beef(Txt('Beef', 'Res')),
  seafood(Txt('Seafood', 'Pescados y mariscos'));

  const Protein(this.label);

  final Txt label;
}

@immutable
class Dish {
  const Dish(
    this.id,
    this.name, {
    this.description,
    this.price,
    this.options = const [],
    this.optionLabel,
    this.photo,
    this.proteins = const {},
  });

  final String id;
  final Txt name;
  final Txt? description;

  /// More than one when the guest chooses, as in fajitas.
  final Set<Protein> proteins;

  /// In cents. Null with no priced options means it cannot be ordered yet.
  final int? price;
  final List<DishOption> options;

  /// What is being chosen, such as "a size".
  final Txt? optionLabel;

  /// Only when the picture shows this very dish.
  final String? photo;

  int? priceWith(DishOption? option) => option?.price ?? price;

  bool get canOrder => price != null || options.any((o) => o.price != null);
  bool get hasPriceRange => options.map(priceWith).toSet().length > 1;
  int? get lowestPrice => options.isEmpty
      ? price
      : options.map(priceWith).nonNulls.fold<int?>(null, (a, b) => a == null || b < a ? b : a);

  DishOption? option(String? id) => options.where((o) => o.id == id).firstOrNull;
}

@immutable
class MenuSection {
  const MenuSection(this.id, this.name, this.dishes, {this.note, this.photo});

  final String id;
  final Txt name;
  final Txt? note;
  final String? photo;
  final List<Dish> dishes;
}

@immutable
class RestaurantMenu {
  const RestaurantMenu(this.sections);

  final List<MenuSection> sections;

  Dish? dish(String id) => sections.expand((s) => s.dishes).where((d) => d.id == id).firstOrNull;
}

/// Today the menu travels inside the app. Once the till is connected, this is
/// the only place that changes: it will come from the restaurant's server.
final menuProvider = Provider<RestaurantMenu>((ref) => const RestaurantMenu(menuSections));
