import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'cart.dart';
import 'order.dart';

/// What the guest sends. Prices are left out on purpose: the server works them
/// out from the till's menu and never trusts the phone.
@immutable
class OrderRequest {
  const OrderRequest({
    required this.lines,
    required this.tip,
    required this.name,
    required this.phone,
  });

  final List<CartLine> lines;

  /// In cents.
  final int tip;
  final String name;
  final String phone;
}

/// The order did not go through and nothing was charged.
class OrderNotSent implements Exception {
  const OrderNotSent();
}

/// Where orders go. The real one will call the restaurant's own server, which
/// holds the Shift4 keys and creates the order in the till. No key belongs here.
abstract interface class OrderGateway {
  /// Returns the order number, or throws [OrderNotSent].
  Future<String> place(OrderRequest request);

  /// Its progress, from the current step until it is ready.
  Stream<OrderStatus> follow(String number, OrderStatus from);
}

/// Pretends to be the till, so the whole flow can be tried before it is
/// connected. It sends and charges nothing.
class DemoOrderGateway implements OrderGateway {
  const DemoOrderGateway({this.step = const Duration(seconds: 8)});

  final Duration step;

  @override
  Future<String> place(OrderRequest request) async {
    await Future<void>.delayed(step ~/ 10);
    return testNumber(DateTime.now());
  }

  /// Seconds since 2026 in base 36: short, and never repeated on a phone.
  static String testNumber(DateTime now) {
    final seconds = now.toUtc().difference(DateTime.utc(2026)).inSeconds;
    return 'T-${seconds.toRadixString(36).toUpperCase()}';
  }

  @override
  Stream<OrderStatus> follow(String number, OrderStatus from) async* {
    for (final next in OrderStatus.values.skip(from.index + 1)) {
      await Future<void>.delayed(step);
      yield next;
    }
  }
}

final orderGatewayProvider = Provider<OrderGateway>((ref) => const DemoOrderGateway());
