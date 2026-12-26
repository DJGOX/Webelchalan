import 'package:flutter/foundation.dart';

import 'cart.dart';

/// The steps a guest sees. They match the till's READY_FOR_CONFIRMATION,
/// CONFIRMED and READY_FOR_PICKUP.
enum OrderStatus { received, preparing, ready }

@immutable
class Order {
  const Order({
    required this.number,
    required this.placedAt,
    required this.lines,
    required this.total,
    required this.status,
  });

  final String number;
  final DateTime placedAt;
  final List<CartLine> lines;

  /// What it cost that day, in cents.
  final int total;
  final OrderStatus status;

  int get count => lines.fold(0, (sum, l) => sum + l.quantity);

  Order withStatus(OrderStatus value) =>
      Order(number: number, placedAt: placedAt, lines: lines, total: total, status: value);

  Map<String, Object?> toJson() => {
    'number': number,
    'placedAt': placedAt.toUtc().toIso8601String(),
    'lines': lines,
    'total': total,
    'status': status.name,
  };

  static Order? fromJson(Object? json) {
    if (json case {
      'number': final String number,
      'placedAt': final String placedAt,
      'lines': final List<Object?> lines,
      'total': final int total,
      'status': final String status,
    }) {
      final when = DateTime.tryParse(placedAt);
      final step = OrderStatus.values.asNameMap()[status];
      if (when == null || step == null) return null;
      return Order(
        number: number,
        placedAt: when.toLocal(),
        lines: [for (final line in lines) ?CartLine.fromJson(line)],
        total: total,
        status: step,
      );
    }
    return null;
  }
}
