import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:instant_feedback/api.dart';
import 'package:instant_feedback/local_store.dart';

void main() {
  final client = MockClient((request) async {
    final path = request.url.path;
    if (path.endsWith('/feedbacks') && request.method == 'POST') {
      return http.Response(
        jsonEncode({
          'id': 'f1',
          'status': 'APPROVED',
          'points': 5,
          'claimToken': 'claim-1',
        }),
        201,
      );
    }
    if (path.endsWith('/account/login')) {
      return http.Response(
        jsonEncode({'token': 't', 'refreshToken': 'r'}),
        200,
      );
    }
    return http.Response('', 204);
  });

  Future<ApiClient> start(LocalStore store) async {
    final api = ApiClient(
      client: client,
      baseUrl: 'http://test/api/v1',
      store: store,
    );
    await api.restore();
    return api;
  }

  test('a guest keeps the history after the app is closed', () async {
    final store = MemoryStore();
    final first = await start(store);
    await first.sendFeedback(
      'c1',
      companyName: 'Demo Bakery',
      stars: 4,
      comment: 'Nice bread',
      answers: {},
      idempotencyKey: 'k1',
    );

    final reopened = await start(store);
    final history = await reopened.myFeedbacks();

    expect(history.single.companyName, 'Demo Bakery');
    expect(history.single.stars, 4);
    expect(history.single.comment, 'Nice bread');
    expect(reopened.guestPoints, 5);
  });

  test(
    'signing in moves the history to the account and is remembered',
    () async {
      final store = MemoryStore();
      final guest = await start(store);
      await guest.sendFeedback(
        'c1',
        stars: 5,
        comment: '',
        answers: {},
        idempotencyKey: 'k1',
      );

      await guest.signIn('demo.user@example.test', 'demo-password-1');
      final reopened = await start(store);

      expect(reopened.signedIn, isTrue);
      expect(reopened.guestPoints, 0);
      await reopened.signOut();
      expect(await reopened.myFeedbacks(), isEmpty);
      expect((await start(store)).signedIn, isFalse);
    },
  );

  test('deleting the account signs out for good', () async {
    final store = MemoryStore();
    final api = await start(store);
    await api.signIn('demo.test@example.test', 'demo-password-1');

    await api.deleteAccount();

    expect(api.signedIn, isFalse);
    expect((await start(store)).signedIn, isFalse);
  });
}
