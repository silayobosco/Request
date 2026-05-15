import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('en'));

  void setLocale(Locale locale) {
    if (!['en', 'sw'].contains(locale.languageCode)) return;
    state = locale;
  }

  void toggleLocale() {
    state = state.languageCode == 'en' ? const Locale('sw') : const Locale('en');
  }
}

// Expose the provider globally
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});
