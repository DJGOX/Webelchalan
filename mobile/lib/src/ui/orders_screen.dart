import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../language.dart';
import '../menu/menu.dart';
import '../money.dart';
import '../order/cart.dart';
import '../order/order.dart';
import '../order/orders.dart';
import '../restaurant.dart';
import '../strings.dart';
import 'common.dart';
import 'theme.dart';

String _statusName(Strings strings, OrderStatus status) => switch (status) {
  OrderStatus.received => strings.received,
  OrderStatus.preparing => strings.preparing,
  OrderStatus.ready => strings.ready,
};

String _summary(Order order, RestaurantMenu menu, AppLanguage language) => [
  for (final l in order.lines)
    if (menu.dish(l.dishId) case final dish?)
      [
        '${l.quantity} × ${dish.name.of(language)}',
        if (dish.option(l.optionId) case final option?) option.name.of(language),
      ].join(', '),
].join('\n');

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final orders = ref.watch(ordersProvider);
    if (orders.isEmpty) {
      return EmptyNote(
        title: strings.noOrders,
        hint: strings.noOrdersHint,
        action: FilledButton(onPressed: () => context.go('/menu'), child: Text(strings.seeMenu)),
      );
    }
    return Contained(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => OrderCard(orders[i]),
      ),
    );
  }
}

class OrderCard extends ConsumerWidget {
  const OrderCard(this.order, {super.key});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;
    final date = MaterialLocalizations.of(context).formatShortDate(order.placedAt);
    return Material(
      color: Palette.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/orders/${order.number}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(_statusName(strings, order.status), style: text.titleMedium),
                  ),
                  Text(dollars(order.total), style: text.titleMedium),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${strings.orderNumber(order.number)} · $date',
                style: const TextStyle(color: Palette.muted),
              ),
              const SizedBox(height: 10),
              Text(_summary(order, ref.watch(menuProvider), ref.watch(languageProvider))),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  ref.read(cartProvider.notifier).addAll(order.lines);
                  context.push('/order');
                },
                child: Text(strings.repeat),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Follows one order until it is ready.
class OrderStatusScreen extends ConsumerWidget {
  const OrderStatusScreen(this.number, {super.key});

  final String number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final order = ref.watch(ordersProvider).where((o) => o.number == number).firstOrNull;
    final text = Theme.of(context).textTheme;
    if (order == null) {
      return Scaffold(
        appBar: brandBar(back: true),
        body: EmptyNote(
          title: strings.noOrders,
          hint: strings.noOrdersHint,
          action: FilledButton(onPressed: () => context.go('/menu'), child: Text(strings.seeMenu)),
        ),
      );
    }
    return Scaffold(
      appBar: brandBar(back: true),
      body: SingleChildScrollView(
        child: Contained(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.orderNumber(order.number),
                  style: const TextStyle(color: Palette.muted, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Semantics(
                  liveRegion: true,
                  child: Text(_statusName(strings, order.status), style: text.displaySmall),
                ),
                const SizedBox(height: 24),
                for (final step in OrderStatus.values)
                  _Step(_statusName(strings, step), done: step.index <= order.status.index),
                const SizedBox(height: 24),
                Text(strings.pickUpAt, style: text.titleMedium),
                const SizedBox(height: 4),
                const Text(
                  '${Restaurant.street}\n${Restaurant.city}',
                  style: TextStyle(color: Palette.muted, height: 1.5),
                ),
                const Padding(padding: EdgeInsets.symmetric(vertical: 22), child: Divider()),
                Text(
                  _summary(order, ref.watch(menuProvider), ref.watch(languageProvider)),
                  style: text.bodyLarge,
                ),
                const SizedBox(height: 12),
                Text('${strings.total} ${dollars(order.total)}', style: text.titleMedium),
                const SizedBox(height: 24),
                Text(strings.testMode, style: const TextStyle(color: Palette.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.label, {required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: done,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            color: done ? Palette.redText : Palette.muted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 17, color: done ? Palette.ink : Palette.muted),
            ),
          ),
        ],
      ),
    ),
  );
}
