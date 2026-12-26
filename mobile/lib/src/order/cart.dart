import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../menu/menu.dart';
import '../money.dart';
import '../preferences.dart';
import '../restaurant.dart';

/// One line of the order. Only ids are kept: names and prices always come from
/// the current menu, so a saved order can never bring back an old price.
@immutable
class CartLine {
  const CartLine({required this.dishId, this.optionId, this.note = '', this.quantity = 1});

  static const maxQuantity = 20;
  static const maxNote = 140;

  final String dishId;
  final String? optionId;
  final String note;
  final int quantity;

  bool sameAs(CartLine other) =>
      dishId == other.dishId && optionId == other.optionId && note == other.note;

  CartLine withQuantity(int value) => CartLine(
    dishId: dishId,
    optionId: optionId,
    note: note,
    quantity: value.clamp(1, maxQuantity),
  );

  Map<String, Object?> toJson() => {
    'dish': dishId,
    'option': optionId,
    'note': note,
    'quantity': quantity,
  };

  static CartLine? fromJson(Object? json) {
    if (json case {'dish': final String dish, 'quantity': final int quantity}) {
      final option = json['option'];
      final note = json['note'];
      return CartLine(
        dishId: dish,
        optionId: option is String ? option : null,
        note: note is String ? note : '',
        quantity: quantity.clamp(1, maxQuantity),
      );
    }
    return null;
  }
}

/// A line together with today's dish and price.
@immutable
class PricedLine {
  const PricedLine(this.line, this.dish, this.option, this.unitPrice);

  final CartLine line;
  final Dish dish;
  final DishOption? option;
  final int unitPrice;

  int get total => unitPrice * line.quantity;

  /// Null when the line can no longer be ordered.
  static PricedLine? of(CartLine line, RestaurantMenu menu) {
    final dish = menu.dish(line.dishId);
    if (dish == null) return null;
    final option = dish.option(line.optionId);
    if (dish.options.isNotEmpty && option == null) return null;
    final price = dish.priceWith(option);
    return price == null ? null : PricedLine(line, dish, option, price);
  }
}

@immutable
class Totals {
  const Totals._(this.subtotal, this.tax, this.tip);

  /// The tip is over the food, without tax, and is not taxed.
  factory Totals(Iterable<PricedLine> lines, {required int tipPercent}) {
    final subtotal = lines.fold(0, (sum, l) => sum + l.total);
    return Totals._(
      subtotal,
      portion(subtotal, Restaurant.taxBasisPoints),
      portion(subtotal, tipPercent * 100),
    );
  }

  final int subtotal;
  final int tax;
  final int tip;

  int get total => subtotal + tax + tip;
}

class CartController extends Notifier<List<CartLine>> {
  static const _key = 'cart';
  static const _maxLines = 40;

  @override
  List<CartLine> build() => decodeLines(ref.watch(preferencesProvider).getString(_key));

  /// Returns false when the order is full.
  bool add(CartLine line) {
    final index = state.indexWhere(line.sameAs);
    if (index >= 0) {
      _save([
        for (final (i, l) in state.indexed)
          i == index ? l.withQuantity(l.quantity + line.quantity) : l,
      ]);
      return true;
    }
    if (state.length >= _maxLines) return false;
    _save([...state, line]);
    return true;
  }

  bool addAll(Iterable<CartLine> lines) => lines.map(add).toList().every((ok) => ok);

  void replace(CartLine old, CartLine line) {
    final index = state.indexWhere(old.sameAs);
    if (index < 0) return;
    final twin = state.indexWhere(line.sameAs);
    if (twin >= 0 && twin != index) {
      // Edited into something already in the order: join both lines.
      remove(old);
      add(line);
      return;
    }
    _save([for (final (i, l) in state.indexed) i == index ? line : l]);
  }

  void setQuantity(CartLine line, int quantity) =>
      quantity < 1 ? remove(line) : replace(line, line.withQuantity(quantity));

  void remove(CartLine line) => _save([
    for (final l in state)
      if (!l.sameAs(line)) l,
  ]);

  /// Takes out what was sent, and keeps anything added in the meantime.
  void removeOrdered(List<CartLine> sent) => _save([
    for (final l in state)
      if (l.quantity - (sent.where(l.sameAs).firstOrNull?.quantity ?? 0) case final left
          when left > 0)
        l.withQuantity(left),
  ]);

  void _save(List<CartLine> lines) {
    state = List.unmodifiable(lines);
    ref.read(preferencesProvider).setString(_key, jsonEncode(lines)).ignore();
  }
}

List<CartLine> decodeLines(String? json) {
  if (json == null) return const [];
  try {
    final rows = jsonDecode(json);
    return rows is List ? [for (final row in rows) ?CartLine.fromJson(row)] : const [];
  } on FormatException {
    return const [];
  }
}

final cartProvider = NotifierProvider<CartController, List<CartLine>>(CartController.new);

/// What can really be ordered, with today's prices.
final pricedCartProvider = Provider<List<PricedLine>>((ref) {
  final menu = ref.watch(menuProvider);
  return [for (final line in ref.watch(cartProvider)) ?PricedLine.of(line, menu)];
});

class TipController extends Notifier<int> {
  static const choices = [0, 15, 18, 20];

  @override
  int build() => 0;

  void choose(int percent) => state = percent;
}

final tipProvider = NotifierProvider<TipController, int>(TipController.new);

final totalsProvider = Provider<Totals>(
  (ref) => Totals(ref.watch(pricedCartProvider), tipPercent: ref.watch(tipProvider)),
);
