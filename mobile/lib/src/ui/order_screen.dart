import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../language.dart';
import '../money.dart';
import '../order/cart.dart';
import '../order/order_gateway.dart';
import '../order/orders.dart';
import '../restaurant.dart';
import '../strings.dart';
import 'common.dart';
import 'dish_sheet.dart';
import 'theme.dart';

/// The order being prepared, its totals and the details to send it.
class OrderScreen extends ConsumerStatefulWidget {
  const OrderScreen({super.key});

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _place() async {
    if (_sending || !_form.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      final order = await ref
          .read(ordersProvider.notifier)
          .place(name: _name.text.trim(), phone: usPhone(_phone.text)!);
      if (mounted) context.go('/orders/${order.number}');
    } on OrderNotSent {
      if (mounted) showNote(context, ref.read(stringsProvider).notSent);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final lines = ref.watch(pricedCartProvider);
    final totals = ref.watch(totalsProvider);
    final text = Theme.of(context).textTheme;
    if (lines.isEmpty) {
      return Scaffold(
        appBar: brandBar(back: true),
        body: _sending
            ? const Center(child: CircularProgressIndicator())
            : EmptyNote(
                title: strings.emptyOrder,
                hint: strings.emptyOrderHint,
                action: FilledButton(
                  onPressed: () => context.go('/menu'),
                  child: Text(strings.seeMenu),
                ),
              ),
      );
    }
    return Scaffold(
      appBar: brandBar(back: true),
      body: AbsorbPointer(
        absorbing: _sending,
        child: SingleChildScrollView(
          child: Contained(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(strings.yourOrder, style: text.headlineMedium),
                    const SizedBox(height: 8),
                    for (final line in lines) _LineRow(line),
                    const SizedBox(height: 28),
                    Text(strings.pickup, style: text.headlineSmall),
                    const SizedBox(height: 6),
                    Text(
                      '${Restaurant.street}, ${Restaurant.city}\n${strings.asap}',
                      style: const TextStyle(color: Palette.muted, height: 1.5),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _name,
                      maxLength: 40,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      decoration: InputDecoration(labelText: strings.yourName, counterText: ''),
                      validator: (v) => (v ?? '').trim().isEmpty ? strings.nameNeeded : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9 ()+.\-]')),
                        LengthLimitingTextInputFormatter(20),
                      ],
                      decoration: InputDecoration(labelText: strings.yourPhone),
                      validator: (v) => usPhone(v ?? '') == null ? strings.phoneNeeded : null,
                    ),
                    const SizedBox(height: 28),
                    Text(strings.tip, style: text.titleMedium),
                    const SizedBox(height: 10),
                    const _TipPicker(),
                    const SizedBox(height: 24),
                    _Amount(strings.subtotal, totals.subtotal),
                    _Amount(strings.tax, totals.tax),
                    if (totals.tip > 0) _Amount(strings.tipLine, totals.tip),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                    _Amount(strings.total, totals.total, strong: true),
                    const SizedBox(height: 20),
                    Text(strings.allergy, style: const TextStyle(color: Palette.muted)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: ColoredBox(
        color: Palette.panel,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Contained.bottom(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.testMode,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Palette.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: _sending ? null : _place,
                    child: _sending
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Text(strings.place(dollars(totals.total)), textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ten digits of a US number, or null when it is not one.
String? usPhone(String text) {
  var digits = text.replaceAll(RegExp('[^0-9]'), '');
  if (digits.length == 11 && digits.startsWith('1')) digits = digits.substring(1);
  return RegExp(r'^[2-9][0-9]{2}[2-9][0-9]{6}$').hasMatch(digits) ? digits : null;
}

class _LineRow extends ConsumerWidget {
  const _LineRow(this.priced);

  final PricedLine priced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final language = ref.watch(languageProvider);
    final line = priced.line;
    final details = [
      if (priced.option case final option?) option.name.of(language),
      if (line.note.isNotEmpty) line.note,
    ].join('\n');
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Palette.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  priced.dish.name.of(language),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 12),
              Text(dollars(priced.total), style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          if (details.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(details, style: const TextStyle(color: Palette.muted, height: 1.4)),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              QuantityStepper(
                value: line.quantity,
                min: 0,
                onChanged: (v) => ref.read(cartProvider.notifier).setQuantity(line, v),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => showDish(context, priced.dish, editing: line),
                child: Text(strings.edit),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TipPicker extends ConsumerWidget {
  const _TipPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(tipProvider);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final percent in TipController.choices)
          PickChip(
            label: percent == 0 ? ref.watch(stringsProvider).noTip : '$percent%',
            selected: percent == chosen,
            onTap: () => ref.read(tipProvider.notifier).choose(percent),
          ),
      ],
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount(this.label, this.cents, {this.strong = false});

  final String label;
  final int cents;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 20)
        : const TextStyle(color: Palette.muted, fontSize: 15);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(dollars(cents), style: style),
        ],
      ),
    );
  }
}
