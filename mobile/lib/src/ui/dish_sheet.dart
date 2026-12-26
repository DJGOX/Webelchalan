import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../language.dart';
import '../menu/menu.dart';
import '../money.dart';
import '../order/cart.dart';
import '../strings.dart';
import 'common.dart';
import 'theme.dart';

/// Opens a dish to add it or, with [editing], to change a line of the order.
Future<void> showDish(BuildContext context, Dish dish, {CartLine? editing}) async {
  final added = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: dish.photo == null,
    clipBehavior: Clip.antiAlias,
    builder: (_) => _DishSheet(dish, editing),
  );
  if (added != null && context.mounted) showNote(context, added);
}

class _DishSheet extends ConsumerStatefulWidget {
  const _DishSheet(this.dish, this.editing);

  final Dish dish;
  final CartLine? editing;

  @override
  ConsumerState<_DishSheet> createState() => _DishSheetState();
}

class _DishSheetState extends ConsumerState<_DishSheet> {
  late String? _option = widget.editing?.optionId;
  late int _quantity = widget.editing?.quantity ?? 1;
  late final _note = TextEditingController(text: widget.editing?.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final line = CartLine(
      dishId: widget.dish.id,
      optionId: _option,
      note: _note.text.trim(),
      quantity: _quantity,
    );
    final cart = ref.read(cartProvider.notifier);
    if (widget.editing case final old?) {
      cart.replace(old, line);
      Navigator.pop(context);
    } else if (cart.add(line)) {
      final name = widget.dish.name.of(ref.read(languageProvider));
      Navigator.pop(context, ref.read(stringsProvider).added(name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final language = ref.watch(languageProvider);
    final dish = widget.dish;
    final option = dish.option(_option);
    final price = dish.priceWith(option);
    final needsOption = dish.options.isNotEmpty && option == null;
    final what = dish.optionLabel?.of(language) ?? '';
    final amount = dollars((price ?? 0) * _quantity);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (dish.photo case final photo?) SizedBox(height: 240, child: Photo(photo)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dish.name.of(language), style: text.headlineMedium),
                        if (dish.description case final description?) ...[
                          const SizedBox(height: 8),
                          Text(
                            description.of(language),
                            style: text.bodyLarge?.copyWith(color: Palette.muted),
                          ),
                        ],
                        if (dish.options.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          Text(strings.choose(what), style: text.titleMedium),
                          RadioGroup<String>(
                            groupValue: _option,
                            onChanged: (id) => setState(() => _option = id),
                            child: Column(
                              children: [
                                for (final o in dish.options)
                                  RadioListTile<String>(
                                    value: o.id,
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(o.name.of(language)),
                                    secondary: o.price == null ? null : Text(dollars(o.price!)),
                                    activeColor: Palette.redText,
                                  ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        TextField(
                          controller: _note,
                          maxLength: CartLine.maxNote,
                          minLines: 1,
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: strings.note,
                            hintText: strings.noteHint,
                            counterText: '',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Palette.line)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              spacing: 12,
              children: [
                QuantityStepper(value: _quantity, onChanged: (v) => setState(() => _quantity = v)),
                Expanded(
                  child: FilledButton(
                    onPressed: needsOption || price == null ? null : _save,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: FittedBox(
                      child: Text(
                        needsOption
                            ? strings.choose(what)
                            : widget.editing == null
                            ? strings.add(amount)
                            : strings.update(amount),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
