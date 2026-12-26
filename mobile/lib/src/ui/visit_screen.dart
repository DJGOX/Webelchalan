import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../language.dart';
import '../restaurant.dart';
import '../strings.dart';
import 'common.dart';
import 'theme.dart';

class VisitScreen extends ConsumerWidget {
  const VisitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final language = ref.watch(languageProvider);
    void open(String url) => openLink(context, url, strings.couldNotOpen);
    final text = Theme.of(context).textTheme;
    Widget fact(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Palette.muted)),
          const SizedBox(height: 2),
          Text(value, style: text.titleMedium?.copyWith(height: 1.4)),
        ],
      ),
    );
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).width >= 700 ? 360 : 230,
            child: const Photo('brasas'),
          ),
          Contained(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Restaurant.name, style: text.headlineMedium),
                  const SizedBox(height: 10),
                  Text(strings.about, style: text.bodyLarge?.copyWith(color: Palette.muted)),
                  const SizedBox(height: 26),
                  fact(strings.address, '${Restaurant.street}\n${Restaurant.city}'),
                  for (final h in Restaurant.hours) fact(h.days.of(language), h.open),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      FilledButton(
                        onPressed: () => open(Restaurant.mapsUrl),
                        child: Text(strings.directions),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52)),
                        onPressed: () => open(Restaurant.phoneUrl),
                        child: Text(strings.callAt(Restaurant.phone)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(strings.orderOnline, style: text.headlineSmall),
                  const SizedBox(height: 6),
                  Text(strings.orderOnlineHint, style: const TextStyle(color: Palette.muted)),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () => open(Restaurant.skyTabUrl),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(strings.orderOnline),
                  ),
                  const SizedBox(height: 32),
                  Text(strings.follow, style: text.headlineSmall),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    children: [
                      for (final MapEntry(:key, :value) in Restaurant.social.entries)
                        TextButton(onPressed: () => open(value), child: Text(key)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () =>
                        showLicensePage(context: context, applicationName: Restaurant.name),
                    child: Text(strings.licenses),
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
