import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:instant_feedback/api.dart';
import 'package:instant_feedback/l10n/app_localizations.dart';
import 'package:instant_feedback/screens/profile_screen.dart';

void main() {
  testWidgets('the account is deleted only after confirming', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    var deletions = 0;
    final api = ApiClient(
      baseUrl: 'http://test/api/v1',
      client: MockClient((request) async {
        if (request.method == 'DELETE') {
          deletions++;
          return http.Response('', 204);
        }
        if (request.url.path.endsWith('/account/me')) {
          return http.Response(
            jsonEncode({
              'displayName': 'Demo',
              'email': 'demo.test@example.test',
              'points': 0,
              'feedbacks': 0,
              'memberSince': '2026-12-01T10:00:00Z',
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({'token': 't', 'refreshToken': 'r'}),
          200,
        );
      }),
    );
    await api.signIn('demo.test@example.test', 'demo-password-1');
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ProfileScreen(
            api: api,
            onChanged: () {},
            onRewards: () {},
            onBack: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> openDialog() async {
      await tester.scrollUntilVisible(find.text('Delete account'), 100);
      await tester.tap(find.text('Delete account'));
      await tester.pumpAndSettle();
    }

    await openDialog();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(deletions, 0);

    await openDialog();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(deletions, 1);
    expect(api.signedIn, isFalse);
    expect(find.text('Your account has been deleted.'), findsOneWidget);
  });
}
