import 'package:flutter/material.dart';

import 'api.dart';
import 'deep_link.dart';
import 'l10n/app_localizations.dart';
import 'language.dart';
import 'local_store.dart';
import 'screens/feedback_screen.dart';
import 'theme.dart';
import 'screens/home_screen.dart';
import 'screens/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = SecureStore();
  await rememberLanguage(store);
  final api = ApiClient(store: store);
  await api.restore();
  runApp(InstantFeedbackApp(api: api));
}

class InstantFeedbackApp extends StatelessWidget {
  const InstantFeedbackApp({super.key, required this.api});

  final ApiClient api;

  Route<void> _home() =>
      MaterialPageRoute(builder: (_) => HomeScreen(api: api));

  /// A link from a tag or QR code opens the feedback form of that company.
  Route<void>? _feedback(String? link) {
    final id = companyIdFromLink(link);
    if (id == null) return null;
    return MaterialPageRoute(
      builder: (_) => FeedbackScreen(api: api, companyId: id, fromLink: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: appLanguage,
      builder: (context, locale, _) => _app(locale),
    );
  }

  Widget _app(Locale? locale) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      // The server answers in the language the app is shown in.
      builder: (context, child) {
        api.language = Localizations.localeOf(context).languageCode;
        return child!;
      },
      theme: appTheme(),
      // App already running: the link is pushed on top of the current screen.
      onGenerateRoute: (settings) => _feedback(settings.name) ?? _home(),
      // App started by the link: home stays below, so "back" works. Only the
      // first normal start opens the welcome screen.
      onGenerateInitialRoutes: (route) {
        final feedback = _feedback(route);
        if (feedback != null) return [_home(), feedback];
        return api.welcomeSeen || api.signedIn
            ? [_home()]
            : [MaterialPageRoute(builder: (_) => WelcomeScreen(api: api))];
      },
    );
  }
}
