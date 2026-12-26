import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'preferences.dart';

enum AppLanguage {
  en(Locale('en', 'US')),
  es(Locale('es', 'PE'));

  const AppLanguage(this.locale);

  final Locale locale;

  AppLanguage get other => this == en ? es : en;
}

/// A text in both languages.
@immutable
class Txt {
  const Txt(this.en, this.es);

  /// The same in both languages, such as a brand.
  const Txt.same(String text) : en = text, es = text;

  final String en;
  final String es;

  String of(AppLanguage language) => language == AppLanguage.en ? en : es;
}

/// The language of the phone, until the person taps the flag.
class LanguageController extends Notifier<AppLanguage> {
  static const _key = 'language';

  @override
  AppLanguage build() {
    final saved = ref.watch(preferencesProvider).getString(_key);
    final phone = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return AppLanguage.values.asNameMap()[saved ?? phone] ?? AppLanguage.en;
  }

  void toggle() {
    state = state.other;
    ref.read(preferencesProvider).setString(_key, state.name).ignore();
  }
}

final languageProvider = NotifierProvider<LanguageController, AppLanguage>(LanguageController.new);
