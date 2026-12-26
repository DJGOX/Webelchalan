import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'menu.dart';

/// What the guest is looking for in the menu.
@immutable
class MenuFilter {
  const MenuFilter({
    this.text = '',
    this.proteins = const {},
    this.maxPrice,
    this.onlyAvailable = false,
  });

  /// The price limits offered, in cents.
  static const priceSteps = [1700, 2000, 2300];

  final String text;
  final Set<Protein> proteins;
  final int? maxPrice;
  final bool onlyAvailable;

  /// Filters switched on in the filter sheet, without the search text.
  int get count => proteins.length + (maxPrice == null ? 0 : 1) + (onlyAvailable ? 1 : 0);

  bool get isEmpty => count == 0 && text.trim().isEmpty;

  MenuFilter withText(String value) =>
      MenuFilter(text: value, proteins: proteins, maxPrice: maxPrice, onlyAvailable: onlyAvailable);

  MenuFilter toggleProtein(Protein value) => MenuFilter(
    text: text,
    proteins: proteins.contains(value) ? proteins.difference({value}) : {...proteins, value},
    maxPrice: maxPrice,
    onlyAvailable: onlyAvailable,
  );

  MenuFilter withMaxPrice(int? value) =>
      MenuFilter(text: text, proteins: proteins, maxPrice: value, onlyAvailable: onlyAvailable);

  MenuFilter withOnlyAvailable(bool value) =>
      MenuFilter(text: text, proteins: proteins, maxPrice: maxPrice, onlyAvailable: value);

  /// The sections that still have something, with only the dishes that match.
  List<MenuSection> apply(List<MenuSection> sections) => isEmpty
      ? sections
      : [
          for (final s in sections)
            if (s.dishes.where((d) => _matches(d, s)).toList() case final dishes
                when dishes.isNotEmpty)
              MenuSection(s.id, s.name, dishes, note: s.note, photo: s.photo),
        ];

  bool _matches(Dish dish, MenuSection section) {
    if (proteins.isNotEmpty && proteins.intersection(dish.proteins).isEmpty) return false;
    if (onlyAvailable && !dish.canOrder) return false;
    if (maxPrice case final limit?) {
      final price = dish.lowestPrice;
      if (price == null || price > limit) return false;
    }
    final words = plain(text).split(' ').where((w) => w.isNotEmpty);
    if (words.isEmpty) return true;
    // Both languages, because "chicken" and "pollo" are used by the same guests.
    final about = plain(
      [
        for (final t in [
          section.name,
          dish.name,
          ?dish.description,
          for (final p in dish.proteins) p.label,
          for (final o in dish.options) o.name,
        ]) ...[t.en, t.es],
      ].join(' '),
    );
    return words.every(about.contains);
  }
}

/// Lower case and without accents, so that "lucuma" finds "Lúcuma".
String plain(String text) {
  const accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};
  return text.toLowerCase().replaceAllMapped(RegExp('[áéíóúüñ]'), (m) => accents[m[0]]!);
}

class MenuFilterController extends Notifier<MenuFilter> {
  @override
  MenuFilter build() => const MenuFilter();

  void set(MenuFilter filter) => state = filter;

  void clear() => state = const MenuFilter();
}

final menuFilterProvider = NotifierProvider<MenuFilterController, MenuFilter>(
  MenuFilterController.new,
);

final filteredMenuProvider = Provider<List<MenuSection>>(
  (ref) => ref.watch(menuFilterProvider).apply(ref.watch(menuProvider).sections),
);
