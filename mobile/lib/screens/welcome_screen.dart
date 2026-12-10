import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'auth_screen.dart';
import 'home_screen.dart';

/// First screen: create an account, sign in, or go on without one.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.api});

  final ApiClient api;

  void _home(BuildContext context) => Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(builder: (_) => HomeScreen(api: api)),
  );

  Future<void> _auth(BuildContext context, {required bool register}) async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AuthScreen(api: api, register: register),
      ),
    );
    if (done == true && context.mounted) _home(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Brand.green,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.welcomeTitle,
                  style: text(
                    32,
                    FontWeight.w800,
                    Colors.white,
                  ).copyWith(height: 1.2),
                ),
                Expanded(
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 250,
                          height: 250,
                          decoration: const BoxDecoration(
                            color: Brand.deepGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Image.asset(
                          'assets/mascot/great.png',
                          height: 230,
                          excludeFromSemantics: true,
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  l.welcomeTagline,
                  style: text(13, FontWeight.w400, Brand.lime),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Brand.green,
                    minimumSize: const Size.fromHeight(56),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => _auth(context, register: true),
                  child: Text(
                    l.getStarted,
                    style: text(16, FontWeight.w700, Brand.green),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: TextButton(
                    onPressed: () => _auth(context, register: false),
                    child: Text(
                      l.haveAccount,
                      style: text(14, FontWeight.w700, Colors.white),
                    ),
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: () => _home(context),
                    child: Text(
                      l.continueAsGuest,
                      style: text(12, FontWeight.w500, Brand.lime),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
