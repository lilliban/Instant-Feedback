import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';

/// Fictional points. A guest sees what registering would give.
class RewardsScreen extends StatefulWidget {
  const RewardsScreen({
    super.key,
    required this.api,
    required this.onSignIn,
    required this.onBack,
  });

  final VoidCallback onBack;

  final ApiClient api;
  final VoidCallback onSignIn;

  @override
  State<RewardsScreen> createState() => RewardsScreenState();
}

class RewardsScreenState extends State<RewardsScreen> {
  late Future<Account?> _account = _fetch();

  Future<Account?> _fetch() async =>
      widget.api.signedIn ? await widget.api.me() : null;

  void reload() => setState(() {
    _account = _fetch();
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        BrandHeader(title: l.rewards, onBack: widget.onBack),
        Expanded(
          child: Loader<Account?>(
            future: _account,
            onRetry: reload,
            builder: (context, account) => _content(l, account),
          ),
        ),
      ],
    );
  }

  Widget _content(AppLocalizations l, Account? account) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Brand.green,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          children: [
            Text(
              '${account?.points ?? widget.api.guestPoints}',
              style: text(56, FontWeight.w800, Brand.lime),
            ),
            Text(l.points, style: text(14, FontWeight.w700, Colors.white)),
            const SizedBox(height: 8),
            Text(
              account == null ? l.guestPointsHint : l.pointsRule,
              textAlign: TextAlign.center,
              style: text(12, FontWeight.w500, Colors.white70),
            ),
            if (account == null) ...[
              const SizedBox(height: 8),
              PrimaryButton(label: l.signIn, onPressed: widget.onSignIn),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      Text(l.demoNotice, style: text(12, FontWeight.w500, Brand.muted)),
    ],
  );
}
