import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../language.dart';
import '../restaurant.dart';
import '../strings.dart';
import 'common.dart';
import 'theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: brandBar(back: true, settings: false),
      body: SingleChildScrollView(
        child: Contained(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.settings, style: text.headlineMedium),
                const SizedBox(height: 24),
                Text(strings.languageLabel, style: text.titleMedium),
                RadioGroup<AppLanguage>(
                  groupValue: ref.watch(languageProvider),
                  onChanged: (l) => ref.read(languageProvider.notifier).choose(l!),
                  child: Column(
                    children: [
                      for (final l in AppLanguage.values)
                        RadioListTile<AppLanguage>(
                          value: l,
                          contentPadding: EdgeInsets.zero,
                          title: Text(l.label),
                          activeColor: Palette.red,
                        ),
                    ],
                  ),
                ),
                const Divider(height: 32),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(strings.licenses),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showLicensePage(context: context, applicationName: Restaurant.name),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
