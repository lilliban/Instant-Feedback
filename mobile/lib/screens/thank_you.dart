import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';

/// Shown after sending, as in the Figma design. The level bar of the design is
/// not built: gamification is not part of the MVP.
class ThankYouView extends StatelessWidget {
  const ThankYouView({
    super.key,
    required this.companyName,
    required this.result,
    required this.signedIn,
    required this.total,
    required this.onHome,
    required this.onProfile,
    required this.onCreateAccount,
  });

  final String companyName;
  final SendResult result;
  final bool signedIn;

  /// All points of this user, to show next to the new ones.
  final Future<int>? total;

  final VoidCallback onHome;
  final VoidCallback onProfile;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final earned = result.approved && result.points > 0;
    // A guest with points is offered an account here, never forced into one.
    final offerAccount = !signedIn && earned;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ColoredBox(
        color: Brand.green,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(child: _content(l, earned)),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Brand.green,
                    minimumSize: const Size.fromHeight(56),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: onHome,
                  child: Text(
                    l.backToHome,
                    style: text(16, FontWeight.w600, Brand.green),
                  ),
                ),
                TextButton(
                  onPressed: offerAccount ? onCreateAccount : onProfile,
                  child: Text(
                    offerAccount ? l.keepPoints : l.seeProfile,
                    style: text(14, FontWeight.w600, Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(AppLocalizations l, bool earned) => Column(
    children: [
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutBack,
        builder: (_, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          width: 300,
          height: 240,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                Colors.white.withValues(alpha: 0.22),
                Colors.white.withValues(alpha: 0),
              ],
            ),
          ),
          child: Image.asset(
            'assets/mascot/great.png',
            height: 200,
            excludeFromSemantics: true,
          ),
        ),
      ),
      Text(
        l.thankYou,
        textAlign: TextAlign.center,
        style: text(40, FontWeight.w800, Colors.white),
      ),
      const SizedBox(height: 4),
      Text(
        l.reached(companyName),
        textAlign: TextAlign.center,
        style: text(14, FontWeight.w400, Colors.white.withValues(alpha: 0.85)),
      ),
      const SizedBox(height: 20),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: earned
            ? _points(l)
            : Text(
                result.approved ? l.noNewPoints : l.notApproved,
                style: text(14, FontWeight.w600, Brand.ink),
              ),
      ),
    ],
  );

  Widget _points(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(l.youEarned, style: text(11, FontWeight.w600, Brand.muted)),
      const SizedBox(height: 6),
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '+${result.points}',
            style: text(40, FontWeight.w800, Brand.green),
          ),
          const SizedBox(width: 10),
          Text(l.pointsWord, style: text(14, FontWeight.w400, Brand.secondary)),
          const Spacer(),
          FutureBuilder<int>(
            future: total,
            builder: (_, snapshot) => snapshot.hasData
                ? Text(
                    l.pointsTotal(snapshot.data!),
                    style: text(12, FontWeight.w400, Brand.muted),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    ],
  );
}
