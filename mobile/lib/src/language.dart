import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'preferences.dart';

enum AppLanguage {
  en(Locale('en', 'US'), 'English'),
  es(Locale('es', 'PE'), 'Español');

  const AppLanguage(this.locale, this.label);

  final Locale locale;

  /// Its own name, so that anyone can find it.
  final String label;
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

/// The language of the phone, until the person picks one in the settings.
class LanguageController extends Notifier<AppLanguage> {
  static const _key = 'language';

  @override
  AppLanguage build() {
    final saved = ref.watch(preferencesProvider).getString(_key);
    final phone = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return AppLanguage.values.asNameMap()[saved ?? phone] ?? AppLanguage.en;
  }

  void choose(AppLanguage language) {
    state = language;
    ref.read(preferencesProvider).setString(_key, state.name).ignore();
  }
}

final languageProvider = NotifierProvider<LanguageController, AppLanguage>(LanguageController.new);
