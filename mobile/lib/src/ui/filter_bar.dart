import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../language.dart';
import '../menu/menu.dart';
import '../menu/menu_filter.dart';
import '../strings.dart';
import 'common.dart';
import 'theme.dart';

/// Search box and filter button on top of the menu.
class FilterBar extends ConsumerStatefulWidget {
  const FilterBar({super.key});

  @override
  ConsumerState<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends ConsumerState<FilterBar> {
  late final _text = TextEditingController(text: ref.read(menuFilterProvider).text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _search(String text) =>
      ref.read(menuFilterProvider.notifier).set(ref.read(menuFilterProvider).withText(text));

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final filter = ref.watch(menuFilterProvider);
    // The filter can also be cleared from outside this box.
    ref.listen(menuFilterProvider.select((f) => f.text), (_, text) {
      if (text != _text.text) _text.text = text;
    });
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: TextField(
            controller: _text,
            onChanged: _search,
            maxLength: 40,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: strings.search,
              counterText: '',
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: filter.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: strings.clearSearch,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => _search(''),
                    ),
            ),
          ),
        ),
        Badge(
          isLabelVisible: filter.count > 0,
          label: Text('${filter.count}'),
          backgroundColor: Palette.red,
          textColor: Colors.white,
          child: IconButton.outlined(
            tooltip: strings.filter,
            icon: const Icon(Icons.tune_rounded),
            style: IconButton.styleFrom(
              fixedSize: const Size.square(48),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useRootNavigator: true,
              useSafeArea: true,
              showDragHandle: true,
              builder: (_) => const _FilterSheet(),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final language = ref.watch(languageProvider);
    final filter = ref.watch(menuFilterProvider);
    final set = ref.read(menuFilterProvider.notifier).set;
    final found = ref.watch(filteredMenuProvider).expand((s) => s.dishes).length;
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.filter, style: text.headlineMedium),
                const SizedBox(height: 20),
                Text(strings.mainIngredient, style: text.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in Protein.values)
                      PickChip(
                        label: p.label.of(language),
                        selected: filter.proteins.contains(p),
                        onTap: () => set(filter.toggleProtein(p)),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(strings.price, style: text.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final cents in MenuFilter.priceSteps)
                      PickChip(
                        label: strings.upTo('\$${cents ~/ 100}'),
                        selected: filter.maxPrice == cents,
                        onTap: () =>
                            set(filter.withMaxPrice(filter.maxPrice == cents ? null : cents)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(strings.onlyAvailable),
                  value: filter.onlyAvailable,
                  onChanged: (v) => set(filter.withOnlyAvailable(v)),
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
              TextButton(
                onPressed: filter.count == 0 ? null : () => set(MenuFilter(text: filter.text)),
                child: Text(strings.clearFilters),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(strings.showDishes(found), textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
