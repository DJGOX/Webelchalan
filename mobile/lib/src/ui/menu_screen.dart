import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../language.dart';
import '../menu/menu.dart';
import '../menu/menu_filter.dart';
import '../money.dart';
import '../strings.dart';
import 'common.dart';
import 'dish_sheet.dart';
import 'filter_bar.dart';
import 'theme.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({this.section, this.visit, super.key});

  /// Where to open the menu, when coming from a card of the home screen.
  final String? section;

  /// Changes with every tap on a card, so that the same card works again.
  final Object? visit;

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  final _scroll = ScrollController();
  final _viewport = GlobalKey();
  late final Map<String, GlobalKey> _sections = {
    for (final s in ref.read(menuProvider).sections) s.id: GlobalKey(),
  };
  late final Map<String, GlobalKey> _chips = {for (final id in _sections.keys) id: GlobalKey()};
  late String _current = _sections.keys.first;
  bool _jumping = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_track);
    _openAsked();
  }

  @override
  void didUpdateWidget(MenuScreen old) {
    super.didUpdateWidget(old);
    if (old.section != widget.section || old.visit != widget.visit) _openAsked();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _openAsked() {
    final id = widget.section;
    if (id == null || !_sections.containsKey(id)) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // A card of the home screen shows its whole section.
      ref.read(menuFilterProvider.notifier).clear();
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _goTo(id, animate: false);
      });
    });
  }

  Future<void> _goTo(String id, {bool animate = true}) async {
    final target = _sections[id]?.currentContext;
    if (target == null) return;
    _jumping = true;
    _select(id);
    final still = !animate || MediaQuery.disableAnimationsOf(context);
    await Scrollable.ensureVisible(
      target,
      duration: still ? Duration.zero : const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
    _jumping = false;
  }

  /// Marks the section being read.
  void _track() {
    if (_jumping) return;
    final view = _viewport.currentContext?.findRenderObject() as RenderBox?;
    if (view == null) return;
    var current = _sections.keys.first;
    for (final MapEntry(:key, :value) in _sections.entries) {
      final box = value.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.localToGlobal(Offset.zero, ancestor: view).dy <= 80) current = key;
    }
    if (_scroll.position.extentAfter < 1 && _scroll.offset > 0) {
      current = ref.read(filteredMenuProvider).lastOrNull?.id ?? current;
    }
    if (current != _current) _select(current);
  }

  void _select(String id) {
    setState(() => _current = id);
    final chip = _chips[id]?.currentContext;
    if (chip != null) {
      Scrollable.ensureVisible(
        chip,
        alignment: 0.5,
        duration: const Duration(milliseconds: 200),
      ).ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final strings = ref.watch(stringsProvider);
    final sections = ref.watch(filteredMenuProvider);
    // A filter can hide the section that was being read.
    final current = sections.any((s) => s.id == _current) ? _current : sections.firstOrNull?.id;
    ref.listen(menuFilterProvider, (_, _) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
    final chips = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        spacing: 8,
        children: [
          for (final s in sections)
            PickChip(
              key: _chips[s.id],
              label: s.name.of(language),
              selected: s.id == current,
              onTap: () => _goTo(s.id),
            ),
        ],
      ),
    );
    final short = Layout.short(context);
    return Column(
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Palette.line)),
          ),
          child: Contained(
            maxWidth: 1280,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              // One line on a phone held sideways, to leave room for the dishes.
              child: Flex(
                direction: short ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: short ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: short ? 320 : null,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: FilterBar(),
                    ),
                  ),
                  if (short) Expanded(child: chips) else chips,
                ],
              ),
            ),
          ),
        ),
        Expanded(
          key: _viewport,
          child: sections.isEmpty
              ? EmptyNote(
                  title: strings.nothingFound,
                  hint: strings.nothingFoundHint,
                  action: OutlinedButton(
                    onPressed: ref.read(menuFilterProvider.notifier).clear,
                    child: Text(strings.clearFilters),
                  ),
                )
              : SingleChildScrollView(
                  controller: _scroll,
                  child: Contained(
                    maxWidth: 1280,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                      child: Column(
                        children: [for (final s in sections) _Section(s, key: _sections[s.id])],
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _Section extends ConsumerWidget {
  const _Section(this.section, {super.key});

  final MenuSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final rows = [for (final d in section.dishes) _DishRow(d)];
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              section.name.of(language),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          if (section.note case final note?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(note.of(language), style: const TextStyle(color: Palette.muted)),
            ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, box) {
              final columns = Layout.columns(box.maxWidth);
              if (columns == 1) return Column(children: rows);
              return Column(
                children: [
                  for (var i = 0; i < rows.length; i += columns)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 32,
                        children: [
                          for (var j = i; j < i + columns; j++)
                            Expanded(child: j < rows.length ? rows[j] : const SizedBox()),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DishRow extends ConsumerWidget {
  const _DishRow(this.dish);

  final Dish dish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final language = ref.watch(languageProvider);
    final price = dish.lowestPrice;
    return InkWell(
      onTap: dish.canOrder ? () => showDish(context, dish) : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Palette.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish.name.of(language),
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: dish.canOrder ? Palette.ink : Palette.muted),
                  ),
                  if (dish.description case final text?) ...[
                    const SizedBox(height: 3),
                    Text(text.of(language), style: const TextStyle(color: Palette.muted)),
                  ],
                  const SizedBox(height: 6),
                  if (price == null)
                    Text(strings.priceSoon, style: const TextStyle(color: Palette.muted))
                  else
                    Text(
                      dish.hasPriceRange ? strings.from(dollars(price)) : dollars(price),
                      style: const TextStyle(
                        color: Palette.redText,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                ],
              ),
            ),
            if (dish.photo case final photo?)
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(dimension: 92, child: Photo(photo)),
                ),
              )
            else if (dish.canOrder)
              const Padding(
                padding: EdgeInsets.only(left: 14),
                child: Icon(Icons.add_circle_outline_rounded, size: 28, color: Palette.ink),
              ),
          ],
        ),
      ),
    );
  }
}
