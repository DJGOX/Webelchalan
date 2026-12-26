import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences.dart';
import 'cart.dart';
import 'order.dart';
import 'order_gateway.dart';

/// Orders made on this phone, newest first.
class OrdersController extends Notifier<List<Order>> {
  static const _key = 'orders';
  static const _kept = 20;

  @override
  List<Order> build() {
    final following = <StreamSubscription<OrderStatus>>[];
    ref.onDispose(() {
      for (final s in following) {
        s.cancel().ignore();
      }
    });
    _follow = (order) => following.add(
      ref
          .read(orderGatewayProvider)
          .follow(order.number, order.status)
          .listen((status) => _update(order.number, status)),
    );
    final orders = _decode(ref.watch(preferencesProvider).getString(_key));
    orders.where((o) => o.status != OrderStatus.ready).forEach(_follow);
    return orders;
  }

  late void Function(Order order) _follow;

  /// Sends the current cart and takes what was sent out of it. Throws [OrderNotSent].
  Future<Order> place({required String name, required String phone}) async {
    final lines = [for (final l in ref.read(pricedCartProvider)) l.line];
    final totals = ref.read(totalsProvider);
    final number = await ref
        .read(orderGatewayProvider)
        .place(OrderRequest(lines: lines, tip: totals.tip, name: name, phone: phone));
    final order = Order(
      number: number,
      placedAt: DateTime.now(),
      lines: lines,
      total: totals.total,
      status: OrderStatus.received,
    );
    _save([order, ...state].take(_kept).toList());
    ref.read(cartProvider.notifier).removeOrdered(lines);
    ref.invalidate(tipProvider);
    _follow(order);
    return order;
  }

  void _update(String number, OrderStatus status) =>
      _save([for (final o in state) o.number == number ? o.withStatus(status) : o]);

  void _save(List<Order> orders) {
    state = List.unmodifiable(orders);
    ref.read(preferencesProvider).setString(_key, jsonEncode(orders)).ignore();
  }

  static List<Order> _decode(String? json) {
    if (json == null) return const [];
    try {
      final rows = jsonDecode(json);
      return rows is List ? [for (final row in rows) ?Order.fromJson(row)] : const [];
    } on FormatException {
      return const [];
    }
  }
}

final ordersProvider = NotifierProvider<OrdersController, List<Order>>(OrdersController.new);
