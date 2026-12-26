import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../language.dart';
import '../menu/menu.dart';
import '../order/orders.dart';
import '../restaurant.dart';
import '../strings.dart';
import 'common.dart';
import 'orders_screen.dart';
import 'theme.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final language = ref.watch(languageProvider);
    final sections = ref.watch(menuProvider).sections.where((s) => s.photo != null).toList();
    final last = ref.watch(ordersProvider).firstOrNull;
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return SingleChildScrollView(
      child: Column(
        children: [
          const _Hero(),
          Contained(
            maxWidth: 1000,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (last != null) ...[
                    Text(strings.orderAgain, style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 14),
                    OrderCard(last),
                    const SizedBox(height: 32),
                  ],
                  Text(strings.cravings, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 18),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: wide ? 4 : 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.8,
                    children: [
                      for (final s in sections)
                        _SectionCard(
                          name: s.name.of(language),
                          photo: s.photo!,
                          onTap: () => context.go(
                            '/menu?section=${s.id}',
                            extra: DateTime.now().microsecondsSinceEpoch,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends ConsumerWidget {
  const _Hero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width >= 700;
    final text = Theme.of(context).textTheme;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${strings.openDaily} · ${Restaurant.street}',
          style: const TextStyle(color: Palette.muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Text(
          strings.headline,
          style: text.displaySmall?.copyWith(fontSize: wide && screen.height >= 500 ? 44 : 31),
        ),
        const SizedBox(height: 12),
        Text(strings.intro, style: text.bodyLarge?.copyWith(color: Palette.muted)),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            FilledButton(onPressed: () => context.go('/menu'), child: Text(strings.startOrder)),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52)),
              onPressed: () => openLink(context, Restaurant.phoneUrl, strings.couldNotOpen),
              icon: const Icon(Icons.call_rounded, size: 20),
              label: Text(strings.call),
            ),
          ],
        ),
      ],
    );
    if (wide) {
      return LayoutBuilder(
        builder: (context, box) => Stack(
          // The copy fills the left half; the picture stretches to its height.
          children: [
            SizedBox(width: box.maxWidth),
            const Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.centerRight,
                widthFactor: 0.5,
                child: Photo('pollo', alignment: Alignment(0, 0.3)),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (screen.height * 0.6).clamp(260, 460),
                maxWidth: box.maxWidth / 2,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(wide && screen.height < 500 ? 20 : 40, 24, 32, 24),
                child: copy,
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        SizedBox(
          height: (screen.height * 0.32).clamp(180, 340),
          child: const Photo('pollo', alignment: Alignment(0, 0.3)),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(20, 24, 20, 0), child: copy),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.name, required this.photo, required this.onTap});

  final String name;
  final String photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Palette.card,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Photo(photo, alignment: const Alignment(0, 0.4))),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
    ),
  );
}
