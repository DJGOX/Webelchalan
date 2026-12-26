import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../language.dart';
import '../money.dart';
import '../order/cart.dart';
import '../strings.dart';
import 'brand.dart';
import 'theme.dart';

/// Keeps text and lists at a comfortable width on an iPad.
class Contained extends StatelessWidget {
  const Contained({required this.child, this.maxWidth = 720, super.key}) : _fill = true;

  /// For a bar at the bottom: only as tall as its content.
  const Contained.bottom({required this.child, this.maxWidth = 560, super.key}) : _fill = false;

  final Widget child;
  final double maxWidth;
  final bool _fill;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: _fill ? null : 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

PreferredSizeWidget brandBar({bool back = false}) => AppBar(
  automaticallyImplyLeading: false,
  leading: back ? const _BackButton() : null,
  titleSpacing: back ? 0 : 12,
  toolbarHeight: 72,
  title: const HomeLogo(),
  actions: const [LanguageButton(), SizedBox(width: 8)],
);

class _BackButton extends ConsumerWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: ref.watch(stringsProvider).back,
    icon: const Icon(Icons.arrow_back_rounded),
    onPressed: () => context.canPop() ? context.pop() : context.go('/'),
  );
}

class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: ref.watch(stringsProvider).switchLanguage,
    icon: LanguageFlag(ref.watch(languageProvider)),
    onPressed: ref.read(languageProvider.notifier).toggle,
  );
}

class Photo extends StatelessWidget {
  const Photo(this.name, {this.alignment = Alignment.center, super.key});

  final String name;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/photos/$name.webp',
    fit: BoxFit.cover,
    width: double.infinity,
    alignment: alignment,
    excludeFromSemantics: true,
  );
}

class QuantityStepper extends ConsumerWidget {
  const QuantityStepper({required this.value, required this.onChanged, this.min = 1, super.key});

  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: Theme.of(context).colorScheme.outline)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: value == 1 && min == 0 ? strings.remove : strings.fewer,
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: Icon(
              value == 1 && min == 0 ? Icons.delete_outline_rounded : Icons.remove_rounded,
            ),
          ),
          SizedBox(
            width: 26,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(
            tooltip: strings.more,
            onPressed: value < CartLine.maxQuantity ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}

/// The order so far, always one tap away.
class OrderBar extends ConsumerWidget {
  const OrderBar({this.last = false, super.key});

  /// Nothing below it, so it keeps clear of the phone's home indicator.
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lines = ref.watch(pricedCartProvider);
    if (lines.isEmpty) return const SizedBox.shrink();
    final count = lines.fold(0, (sum, l) => sum + l.line.quantity);
    return Container(
      color: Palette.panel,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: SafeArea(
        top: false,
        bottom: last,
        child: Contained.bottom(
          child: FilledButton(
            onPressed: () => context.push('/order'),
            child: Row(
              children: [
                Expanded(child: Text(ref.watch(stringsProvider).viewOrder(count))),
                Text(dollars(ref.watch(totalsProvider).subtotal)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyNote extends StatelessWidget {
  const EmptyNote({required this.title, required this.hint, required this.action, super.key});

  final String title;
  final String hint;
  final Widget action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Rooster(),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Palette.muted, height: 1.5),
          ),
          const SizedBox(height: 24),
          action,
        ],
      ),
    ),
  );
}

/// Opens a map, a call or a web page outside the app.
Future<void> openLink(BuildContext context, String url, String failed) async {
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } on PlatformException {
    opened = false;
  }
  if (!opened && context.mounted) showNote(context, failed);
}

void showNote(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

/// The one look of every choice in the app.
class PickChip extends StatelessWidget {
  const PickChip({required this.label, required this.selected, required this.onTap, super.key});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    shape: const StadiumBorder(),
    selectedColor: Palette.red,
    backgroundColor: Palette.page,
    labelStyle: TextStyle(
      fontFamily: 'Inter',
      fontWeight: FontWeight.w600,
      color: selected ? Colors.white : Palette.ink,
    ),
    onSelected: (_) => onTap(),
  );
}

/// How the screen is laid out for the device in hand.
abstract final class Layout {
  /// Tabs go to the side on wide screens and on a phone held sideways, where
  /// height is scarce.
  static bool sideTabs(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width >= 840 || (size.width > size.height && short(context));
  }

  /// A phone held sideways.
  static bool short(BuildContext context) => MediaQuery.sizeOf(context).height < 500;

  static int columns(double width) => switch (width) {
    < 640 => 1,
    < 1000 => 2,
    _ => 3,
  };
}
