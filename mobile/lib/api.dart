import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'local_store.dart';
import 'saved_reviews.dart';

class ApiException implements Exception {
  ApiException(this.status);

  /// HTTP status, or 0 when the server could not be reached.
  final int status;
}

class Company {
  Company.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      name = j['name'] as String,
      category = j['category'] as String,
      latitude = (j['latitude'] as num?)?.toDouble(),
      longitude = (j['longitude'] as num?)?.toDouble(),
      address = [
        j['street'],
        [j['postalCode'], j['city']].whereType<String>().join(' '),
      ].whereType<String>().where((s) => s.isNotEmpty).join(', ');

  final String id;
  final String name;
  final String category;
  final String address;
  final double? latitude;
  final double? longitude;
}

class Rating {
  const Rating(this.average, this.count);

  final double average;
  final int count;
}

/// A code/id with its label: a category or a question.
class Option {
  const Option(this.id, this.label);

  final String id;
  final String label;
}

/// Why a feedback is reported. The names are the ones the backend expects.
enum ReportReason { spam, offensive, falseContent, other }

/// A feedback of the signed-in user, in any status.
class MyFeedback {
  MyFeedback.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      companyId = j['companyId'] as String,
      companyName = j['companyName'] as String,
      stars = j['stars'] as int,
      comment = j['comment'] as String?,
      createdAt = DateTime.tryParse(j['createdAt'] as String? ?? ''),
      status = j['status'] as String,
      showName = j['showName'] as bool,
      points = j['points'] as int;

  Map<String, dynamic> toJson() => {
    'id': id,
    'companyId': companyId,
    'companyName': companyName,
    'stars': stars,
    'comment': comment,
    'createdAt': createdAt?.toIso8601String(),
    'status': status,
    'showName': showName,
    'points': points,
  };

  final String id;
  final String companyId;
  final String companyName;
  final int stars;
  final String? comment;
  final DateTime? createdAt;

  /// APPROVED, REJECTED or UNDER_REVIEW.
  final String status;

  /// True when the name is shown on this feedback (open eye).
  final bool showName;
  final int points;
}

class FeedbackEntry {
  FeedbackEntry.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      stars = j['stars'] as int,
      comment = j['comment'] as String?,
      createdAt = DateTime.tryParse(j['createdAt'] as String? ?? ''),
      authorName = j['authorName'] as String?,
      viaVoice = j['viaVoice'] == true;

  /// The comment was spoken. Only its text exists.
  final bool viaVoice;
  final String id;
  final int stars;
  final String? comment;
  final DateTime? createdAt;

  /// Null for an anonymous review.
  final String? authorName;
}

/// What the backend decided about a feedback that was just sent.
class SendResult {
  const SendResult({required this.approved, required this.points});

  final bool approved;
  final int points;
}

class Account {
  Account.fromJson(Map<String, dynamic> j)
    : name = j['displayName'] as String,
      email = j['email'] as String,
      points = j['points'] as int,
      feedbacks = j['feedbacks'] as int,
      memberSince = DateTime.parse(j['memberSince'] as String),
      showName = j['showName'] as bool? ?? false;

  final String name;
  final String email;
  final int points;
  final int feedbacks;
  final DateTime memberSince;
  final bool showName;
}

/// The only place that talks to the backend. The app contains no business rules.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl, LocalStore? store})
    : _client = client ?? http.Client(),
      _store = store ?? MemoryStore(),
      // 10.0.2.2 is the host PC as seen from the Android emulator.
      _base =
          baseUrl ??
          const String.fromEnvironment(
            'API_BASE_URL',
            defaultValue: 'http://10.0.2.2:8080/api/v1',
          );

  final http.Client _client;
  final String _base;
  final LocalStore _store;

  /// Reviews the user saved on this device.
  final saved = SavedReviews();

  /// Random value that tells this phone apart, only to limit abuse.
  String _deviceId = _randomId();

  static String _randomId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  /// Short access token and the token that renews it, so the user stays signed
  /// in after closing the app.
  String? _token;
  String? _refreshToken;

  /// The running renewal: a refresh token must be used only once.
  Future<void>? _renewal;

  /// Language code sent to the server, so categories and questions come in
  /// the language of the app.
  String language = 'en';

  Future<void> _keep(dynamic json) async {
    final tokens = json as Map<String, dynamic>;
    _token = tokens['token'] as String;
    _refreshToken = tokens['refreshToken'] as String?;
    await _storeTokens();
  }

  Future<void> _storeTokens() async {
    await _store.write('token', _token);
    await _store.write('refreshToken', _refreshToken);
  }

  /// True once the first screen was passed, so it is not shown again.
  bool welcomeSeen = false;

  Future<void> markWelcomeSeen() async {
    welcomeSeen = true;
    await _store.write('welcomeSeen', 'yes');
  }

  /// Reads what was remembered on the phone. Called once at start.
  Future<void> restore() async {
    final deviceId = await _store.read('deviceId');
    if (deviceId == null) {
      await _store.write('deviceId', _deviceId);
    } else {
      _deviceId = deviceId;
    }
    _token = await _store.read('token');
    _refreshToken = await _store.read('refreshToken');
    showName = await _store.read('showName') == 'yes';
    welcomeSeen = await _store.read('welcomeSeen') == 'yes';
    guestPoints = int.tryParse(await _store.read('guestPoints') ?? '') ?? 0;
    _claimTokens.addAll(
      (await _readList('claimTokens')).map((t) => t as String),
    );
    _guestHistory.addAll(
      (await _readList(
        'guestHistory',
      )).map((j) => MyFeedback.fromJson(j as Map<String, dynamic>)),
    );
  }

  Future<List<dynamic>> _readList(String key) async {
    final value = await _store.read(key);
    return value == null ? const [] : jsonDecode(value) as List<dynamic>;
  }

  Future<void> _storeGuest() async {
    await _store.write('claimTokens', jsonEncode(_claimTokens));
    await _store.write('guestPoints', '$guestPoints');
    await _store.write('guestHistory', jsonEncode(_guestHistory));
  }

  /// Feedback sent without an account, newest first. It exists only on this
  /// phone: the server does not link it to anybody.
  final _guestHistory = <MyFeedback>[];

  bool get signedIn => _token != null;

  /// One-time tokens of feedback sent as a guest.
  final _claimTokens = <String>[];

  /// Points a guest gets after registering. Only a display.
  int guestPoints = 0;

  /// The user's choice whether new reviews carry their name.
  bool showName = false;

  Future<void> setShowName(bool value) async {
    await _send('PUT', '/account/preferences', body: {'showName': value});
    await _rememberShowName(value);
  }

  Future<void> _rememberShowName(bool value) async {
    showName = value;
    await _store.write('showName', value ? 'yes' : null);
  }

  /// Registers when a display name is given, otherwise signs in.
  Future<void> signIn(
    String email,
    String password, {
    String? displayName,
  }) async {
    final json = await _send(
      'POST',
      displayName == null ? '/account/login' : '/account/register',
      body: {
        'email': email.trim(),
        'password': password,
        'displayName': ?displayName,
      },
    );
    await _keep(json);
    await _claimGuestFeedback();
  }

  Future<void> _claimGuestFeedback() async {
    if (_claimTokens.isEmpty) return;
    try {
      await _send(
        'POST',
        '/account/claims',
        body: {'claimTokens': _claimTokens},
      );
      // The account history has them from now on.
      _claimTokens.clear();
      _guestHistory.clear();
      guestPoints = 0;
      await _storeGuest();
    } on ApiException {
      // Signing in still works. The next sign-in tries again.
    }
  }

  Future<void> signOut() async {
    try {
      await _send(
        'POST',
        '/account/logout',
        body: {'refreshToken': _refreshToken},
      );
    } on ApiException {
      // The local session ends anyway.
    }
    await _forgetSession();
  }

  /// Deletes the account on the server for good, then signs out here.
  Future<void> deleteAccount() async {
    await _send('DELETE', '/account');
    await _forgetSession();
  }

  Future<void> _forgetSession() async {
    _token = null;
    _refreshToken = null;
    await _storeTokens();
    await _rememberShowName(false);
  }

  Future<Account> me() async {
    final account = Account.fromJson(
      await _send('GET', '/account/me') as Map<String, dynamic>,
    );
    await _rememberShowName(account.showName);
    return account;
  }

  Future<void> _renew() =>
      _renewal ??= _requestNewTokens().whenComplete(() => _renewal = null);

  Future<void> _requestNewTokens() async {
    try {
      await _keep(
        await _request(
          'POST',
          '/account/refresh',
          body: {'refreshToken': _refreshToken},
        ),
      );
    } on ApiException catch (e) {
      // Without network the session stays and is renewed later.
      if (e.status == 401) {
        _token = null;
        _refreshToken = null;
        await _storeTokens();
      }
      rethrow;
    }
  }

  /// Sends a request and repeats it once if the access token had expired.
  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    String? idempotencyKey,
  }) async {
    Future<dynamic> attempt() => _request(
      method,
      path,
      query: query,
      body: body,
      idempotencyKey: idempotencyKey,
    );
    final used = _token;
    try {
      return await attempt();
    } on ApiException catch (e) {
      if (e.status != 401 || used == null || _refreshToken == null) rethrow;
      // Another request may have renewed the tokens in the meantime.
      if (_token == used) await _renew();
      return attempt();
    }
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    String? idempotencyKey,
  }) async {
    final uri = Uri.parse('$_base$path').replace(queryParameters: query);
    final request = http.Request(method, uri);
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    if (idempotencyKey != null) {
      request.headers['Idempotency-Key'] = idempotencyKey;
    }
    request.headers['X-Device-Id'] = _deviceId;
    request.headers['Accept-Language'] = language;
    if (_token != null) request.headers['Authorization'] = 'Bearer $_token';
    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request),
      ).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw ApiException(0);
    }
    // An expired session without renewal must not block anonymous use.
    if (response.statusCode == 401 && _refreshToken == null) _token = null;
    if (response.statusCode >= 300) throw ApiException(response.statusCode);
    if (response.bodyBytes.isEmpty) return null;
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<List<T>> _list<T>(
    String path,
    T Function(Map<String, dynamic>) map, {
    Map<String, String>? query,
  }) async {
    final json = await _send('GET', path, query: query) as List<dynamic>;
    return json.map((e) => map(e as Map<String, dynamic>)).toList();
  }

  /// With a position the nearest companies come first.
  Future<List<Company>> search(
    String q,
    String? category, {
    double? lat,
    double? lon,
  }) => _list(
    '/companies',
    Company.fromJson,
    query: {
      'q': q,
      'category': ?category,
      'lat': ?lat?.toString(),
      'lon': ?lon?.toString(),
    },
  );

  /// Rating overview by company id. Companies without ratings are missing.
  Future<Map<String, Rating>> ratings() async => Map.fromEntries(
    await _list(
      '/ratings',
      (j) => MapEntry(
        j['companyId'] as String,
        Rating((j['average'] as num).toDouble(), j['count'] as int),
      ),
    ),
  );

  Future<Company> company(String id) async => Company.fromJson(
    await _send('GET', '/companies/$id') as Map<String, dynamic>,
  );

  Future<List<Option>> categories() => _list(
    '/categories',
    (j) => Option(j['code'] as String, j['name'] as String),
  );

  Future<List<Option>> questions(String companyId) => _list(
    '/companies/$companyId/questions',
    (j) => Option(j['id'] as String, j['text'] as String),
  );

  Future<List<FeedbackEntry>> feedbacks(String companyId) =>
      _list('/companies/$companyId/feedbacks', FeedbackEntry.fromJson);

  /// Of the account when signed in, otherwise what this phone sent.
  Future<List<MyFeedback>> myFeedbacks() async => signedIn
      ? await _list('/account/feedbacks', MyFeedback.fromJson)
      : List.of(_guestHistory);

  /// Shows (open eye) or hides (closed eye) the name on one sent feedback.
  Future<MyFeedback> setFeedbackNameVisible(String id, bool show) async =>
      MyFeedback.fromJson(
        await _send(
              'PUT',
              '/account/feedbacks/$id/visibility',
              body: {'showName': show},
            )
            as Map<String, dynamic>,
      );

  Future<void> report(String feedbackId, ReportReason reason) => _send(
    'POST',
    '/feedbacks/$feedbackId/reports',
    body: {
      'reason': switch (reason) {
        ReportReason.spam => 'SPAM',
        ReportReason.offensive => 'OFFENSIVE',
        ReportReason.falseContent => 'FALSE_CONTENT',
        ReportReason.other => 'OTHER',
      },
    },
  );

  Future<Company> addCompany(Map<String, String> data) async =>
      Company.fromJson(
        await _send('POST', '/companies', body: data) as Map<String, dynamic>,
      );

  /// Sends a recording to the backend and returns the words in it. Needs no
  /// account, so no session token goes with the audio.
  Future<String> transcribe(Uint8List audio) async {
    final boundary = _randomId();
    final request =
        http.Request('POST', Uri.parse('$_base/voice/transcriptions'))
          ..headers['Content-Type'] = 'multipart/form-data; boundary=$boundary'
          ..headers['Accept-Language'] = language
          ..bodyBytes = [
            ...utf8.encode(
              '--$boundary\r\n'
              'Content-Disposition: form-data; name="audio"; '
              'filename="voice.m4a"\r\n'
              'Content-Type: audio/mp4\r\n\r\n',
            ),
            ...audio,
            ...utf8.encode('\r\n--$boundary--\r\n'),
          ];
    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request),
      ).timeout(const Duration(seconds: 30));
    } catch (_) {
      throw ApiException(0);
    }
    if (response.statusCode >= 300) throw ApiException(response.statusCode);
    final json = jsonDecode(utf8.decode(response.bodyBytes));
    return (json as Map<String, dynamic>)['text'] as String;
  }

  Future<SendResult> sendFeedback(
    String companyId, {
    required int stars,
    required String comment,
    required Map<String, int> answers,
    required String idempotencyKey,
    bool showName = false,
    bool viaVoice = false,
    String companyName = '',
  }) async {
    final json = await _send(
      'POST',
      '/companies/$companyId/feedbacks',
      idempotencyKey: idempotencyKey,
      body: {
        'stars': stars,
        'comment': comment,
        'showName': showName,
        'viaVoice': viaVoice,
        'answers': [
          for (final a in answers.entries)
            {'questionId': a.key, 'stars': a.value},
        ],
      },
    );
    final result = json as Map<String, dynamic>;
    final points = result['points'] as int? ?? 0;
    final token = result['claimToken'] as String?;
    // A retry returns the same token: count it once.
    if (token != null && !_claimTokens.contains(token)) {
      _claimTokens.add(token);
      guestPoints += points;
      _guestHistory.insert(
        0,
        MyFeedback.fromJson({
          'id': result['id'] ?? idempotencyKey,
          'companyId': companyId,
          'companyName': companyName,
          'stars': stars,
          'comment': result['comment'] ?? (comment.isEmpty ? null : comment),
          'createdAt': DateTime.now().toIso8601String(),
          'status': result['status'] ?? 'APPROVED',
          'showName': false,
          'points': points,
        }),
      );
      await _storeGuest();
    }
    return SendResult(approved: result['status'] != 'REJECTED', points: points);
  }
}
