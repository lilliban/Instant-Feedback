import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:instant_feedback/api.dart';
import 'package:instant_feedback/main.dart';
import 'package:instant_feedback/voice_capture.dart';

class _FakeCapture implements VoiceCapture {
  @override
  Future<bool> start() async => true;

  @override
  Future<Uint8List?> stop() async => Uint8List.fromList([1, 2, 3]);

  @override
  Future<void> dispose() async {}
}

void main() {
  setUp(() => newVoiceCapture = _FakeCapture.new);

  const id = '3f2b8c1e-5a4d-4e8f-9b0a-1c2d3e4f5a6b';

  /// Opens the form of company [id] as a tag link does. Returns the POST
  /// requests the app sends.
  Future<List<http.Request>> openForm(
    WidgetTester tester, {
    int feedbackStatus = 201,
    List<Map<String, String>> questions = const [],
  }) async {
    final posts = <http.Request>[];
    final client = MockClient((request) async {
      http.Response json(Object body, [int status = 200]) =>
          http.Response(jsonEncode(body), status);
      if (request.url.path.endsWith('/voice/transcriptions')) {
        posts.add(request);
        return json({'text': 'Friendly staff'});
      }
      if (request.method == 'POST') {
        posts.add(request);
        return request.url.path.endsWith('/feedbacks')
            ? json({
                'status': 'APPROVED',
                'points': 5,
                'claimToken': 't1',
              }, feedbackStatus)
            : json({'token': 'session'}, 201);
      }
      final path = request.url.path;
      if (path.endsWith('/companies/$id')) {
        return json({'id': id, 'name': 'Muster', 'category': 'SHOP'});
      }
      return json(path.endsWith('/questions') ? questions : []);
    });

    // A phone-sized screen: the default test screen is too small for the
    // voice screens, which are made for a phone.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    tester.platformDispatcher.defaultRouteNameTestValue = '/c/$id';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(
      InstantFeedbackApp(
        api: ApiClient(client: client, baseUrl: 'http://test/api/v1'),
      ),
    );
    await tester.pumpAndSettle();
    return posts;
  }

  /// Gives 4 stars and moves on to the last step (the form has no questions).
  Future<void> rateAndContinue(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('4 of 5 stars'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next →'));
    await tester.pumpAndSettle();
  }

  testWidgets('a tag link opens the form and sends the rating', (tester) async {
    final posts = await openForm(tester);
    expect(find.text('Muster'), findsOneWidget);

    await tester.tap(find.text('Next →'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2'), findsOneWidget, reason: 'stars are mandatory');

    await tester.tap(find.bySemanticsLabel('4 of 5 stars'));
    await tester.pumpAndSettle();
    expect(find.text('Good.'), findsOneWidget);
    await tester.tap(find.text('Next →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip and send'));
    await tester.pumpAndSettle();

    expect(jsonDecode(posts.single.body)['stars'], 4);
    expect(posts.single.headers['Idempotency-Key'], hasLength(32));
    expect(find.textContaining('Thank you'), findsOneWidget);
    expect(find.text('+5'), findsOneWidget);
    expect(find.text('5 total'), findsOneWidget);
    expect(find.text('Create an account to keep your points'), findsOneWidget);

    // The link opened the form on the welcome screen. Leaving goes to the app.
    await tester.tap(find.text('Back to home'));
    // The map keeps loading in tests, so waiting for it to settle never ends.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Nearby'), findsOneWidget);
    expect(find.text('Get started'), findsNothing);
  });

  testWidgets(
    'the comment can be typed and the back button leaves the screen',
    (tester) async {
      final posts = await openForm(tester);
      await rateAndContinue(tester);

      expect(
        find.text('Do you want to tell us something more?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Prefer to type?'));
      await tester.pumpAndSettle();
      expect(find.text('Write your comment.'), findsOneWidget);

      // Back from the typing screen returns to the choice, not to the stars.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(
        find.text('Do you want to tell us something more?'),
        findsOneWidget,
      );

      await tester.tap(find.text('Prefer to type?'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Friendly staff');
      await tester.tap(find.text('Send it'));
      await tester.pumpAndSettle();

      expect(jsonDecode(posts.single.body)['comment'], 'Friendly staff');
      expect(find.textContaining('Thank you'), findsOneWidget);
    },
  );

  testWidgets('the first question is the mandatory rating', (tester) async {
    final posts = await openForm(
      tester,
      questions: [
        {'id': 'q1', 'text': 'Overall: How was your visit?'},
        {'id': 'q2', 'text': 'Quality: How good was it?'},
      ],
    );
    expect(find.text('How was it?'), findsNothing);
    expect(find.text('Overall'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);

    await tester.tap(find.text('Next →'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3'), findsOneWidget, reason: 'rating is mandatory');

    await tester.tap(find.bySemanticsLabel('4 of 5 stars'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip and send'));
    await tester.pumpAndSettle();

    final sent = jsonDecode(posts.single.body);
    expect(sent['stars'], 4);
    expect(sent['answers'], [
      {'questionId': 'q1', 'stars': 4},
    ]);
  });

  testWidgets('a second feedback within a day is explained', (tester) async {
    await openForm(tester, feedbackStatus: 409);
    await rateAndContinue(tester);
    await tester.tap(find.text('Skip and send'));
    await tester.pumpAndSettle();

    expect(find.textContaining('after 24 hours'), findsOneWidget);
    expect(find.textContaining('Thank you'), findsNothing);
  });

  testWidgets('a voice message leads to the words to check', (tester) async {
    final posts = await openForm(tester);
    await rateAndContinue(tester);

    await tester.tap(find.text('Give voice feedback'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tell us how it went.'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Tap to talk'));
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.bySemanticsLabel('Tap to stop'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(posts.single.headers['Content-Type'], startsWith('multipart/'));
    expect(find.text('Friendly staff'), findsOneWidget);
    expect(find.text('Check your words.'), findsOneWidget);
    expect(find.text('Record again'), findsOneWidget);
    expect(find.text('Send it'), findsOneWidget);

    await tester.tap(find.text('Send it'));
    await tester.pumpAndSettle();
    expect(jsonDecode(posts.last.body)['viaVoice'], isTrue);
  });

  test('signing in claims the feedback sent as a guest', () async {
    final posts = <http.Request>[];
    final api = ApiClient(
      baseUrl: 'http://test/api/v1',
      client: MockClient((request) async {
        posts.add(request);
        return http.Response(
          jsonEncode({'token': 'session', 'points': 5, 'claimToken': 't1'}),
          201,
        );
      }),
    );

    for (var retry = 0; retry < 2; retry++) {
      await api.sendFeedback(
        id,
        stars: 5,
        comment: '',
        answers: const {},
        idempotencyKey: 'k',
      );
    }
    expect(api.guestPoints, 5);

    await api.signIn('a@example.test', 'password-1');

    expect(posts.last.url.path, endsWith('/account/claims'));
    expect(jsonDecode(posts.last.body)['claimTokens'], ['t1']);
    expect(api.guestPoints, 0);
  });

  test(
    'an expired access token is renewed once and the request repeats',
    () async {
      var renewals = 0;
      final api = ApiClient(
        baseUrl: 'http://test/api/v1',
        client: MockClient((request) async {
          final path = request.url.path;
          if (path.endsWith('/login')) {
            return http.Response('{"token":"old","refreshToken":"r1"}', 200);
          }
          if (path.endsWith('/refresh')) {
            renewals++;
            return http.Response('{"token":"new","refreshToken":"r2"}', 200);
          }
          return request.headers['Authorization'] == 'Bearer new'
              ? http.Response('', 204)
              : http.Response('', 401);
        }),
      );
      await api.signIn('a@example.test', 'password-1');

      await Future.wait([api.setShowName(true), api.setShowName(true)]);

      expect(renewals, 1);
      expect(api.signedIn, isTrue);
    },
  );
}
