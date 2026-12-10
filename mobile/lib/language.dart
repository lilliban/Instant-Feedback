import 'package:flutter/material.dart';

import 'local_store.dart';

/// The languages of the app. The names are written in their own language, so
/// everybody can find theirs.
final languages = <Locale, String>{
  const Locale('en'): 'English',
  const Locale('de'): 'Deutsch',
};

/// The language chosen by the user. `null` means "follow the phone".
final appLanguage = ValueNotifier<Locale?>(null);

/// Reads the chosen language and saves every later choice.
Future<void> rememberLanguage(LocalStore store) async {
  final code = await store.read('language');
  if (code != null) appLanguage.value = Locale(code);
  appLanguage.addListener(
    () => store.write('language', appLanguage.value?.languageCode),
  );
}
