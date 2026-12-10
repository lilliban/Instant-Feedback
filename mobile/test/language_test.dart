import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instant_feedback/l10n/app_localizations.dart';
import 'package:instant_feedback/language.dart';
import 'package:instant_feedback/screens/common.dart';

void main() {
  testWidgets('the globe switches the app between English and German', (
    tester,
  ) async {
    addTearDown(() => appLanguage.value = null);
    await tester.pumpWidget(
      ValueListenableBuilder<Locale?>(
        valueListenable: appLanguage,
        builder: (context, locale, _) => MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            appBar: AppBar(actions: const [LanguageButton()]),
            body: Builder(
              builder: (context) => Text(AppLocalizations.of(context).next),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deutsch'));
    await tester.pumpAndSettle();
    expect(find.text('Weiter'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Next'), findsOneWidget);
  });
}
