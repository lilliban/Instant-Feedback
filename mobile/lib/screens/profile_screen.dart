import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';
import 'auth_screen.dart';
import 'my_feedback_screen.dart';
import 'saved_screen.dart';

/// Optional account: sign in or register, then see points and activity.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.api,
    required this.onChanged,
    required this.onRewards,
    required this.onBack,
  });

  final VoidCallback onBack;

  final VoidCallback onRewards;

  final ApiClient api;

  /// Called after signing in or out, so other tabs can reload.
  final VoidCallback onChanged;

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  Future<Account>? _account;

  @override
  void initState() {
    super.initState();
    if (widget.api.signedIn) _account = widget.api.me();
  }

  void reload() => setState(() {
    _account = widget.api.signedIn ? widget.api.me() : null;
  });

  Future<void> _open({required bool register}) async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AuthScreen(api: widget.api, register: register),
      ),
    );
    if (done == true && mounted) {
      reload();
      widget.onChanged();
    }
  }

  Future<void> _signOut() async {
    await widget.api.signOut();
    reload();
    widget.onChanged();
  }

  Future<void> _deleteAccount() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteAccountTitle),
        content: Text(l.deleteAccountText),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.deleteForever),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.api.deleteAccount();
    } on ApiException {
      messenger.showSnackBar(SnackBar(content: Text(l.loadError)));
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(l.accountDeleted)));
    if (!mounted) return;
    reload();
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        BrandHeader(
          title: l.profile,
          onBack: widget.onBack,
          trailing: const LanguageButton(),
        ),
        Expanded(
          child: _account == null
              ? _form(l)
              : Loader<Account>(
                  future: _account!,
                  onRetry: reload,
                  builder: (context, account) => _overview(l, account),
                ),
        ),
      ],
    );
  }

  /// Signed out: the account is optional, so this only invites to create one.
  Widget _form(AppLocalizations l) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const SizedBox(height: 12),
      Center(
        child: Image.asset(
          'assets/mascot/okay.png',
          height: 120,
          excludeFromSemantics: true,
        ),
      ),
      const SizedBox(height: 16),
      Text(
        l.signIn,
        textAlign: TextAlign.center,
        style: text(24, FontWeight.w800),
      ),
      const SizedBox(height: 8),
      Text(
        l.profileSignedOut,
        textAlign: TextAlign.center,
        style: text(13, FontWeight.w400, Brand.secondary),
      ),
      const SizedBox(height: 24),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Brand.green,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
        ),
        onPressed: () => _open(register: true),
        child: Text(
          l.createAccount,
          style: text(16, FontWeight.w600, Colors.white),
        ),
      ),
      TextButton(
        onPressed: () => _open(register: false),
        child: Text(
          l.haveAccount,
          style: text(14, FontWeight.w600, Brand.green),
        ),
      ),
      const Divider(height: 32, color: Brand.track),
      _entry(
        Icons.chat_bubble_outline,
        l.myFeedback,
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MyFeedbackScreen(api: widget.api),
          ),
        ),
      ),
      _entry(
        Icons.bookmark_border,
        l.savedReviews,
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SavedReviewsScreen(api: widget.api),
          ),
        ),
      ),
    ],
  );

  Widget _overview(AppLocalizations l, Account account) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Center(
        child: CircleAvatar(
          radius: 44,
          backgroundColor: Brand.lime,
          child: Text(
            account.name.characters.first.toUpperCase(),
            style: text(34, FontWeight.w800, Brand.green),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        account.name,
        textAlign: TextAlign.center,
        style: text(22, FontWeight.w800),
      ),
      Text(
        l.memberSince(
          MaterialLocalizations.of(
            context,
          ).formatMonthYear(account.memberSince.toLocal()),
        ),
        textAlign: TextAlign.center,
        style: text(13, FontWeight.w500, Brand.muted),
      ),
      const SizedBox(height: 18),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _number(account.feedbacks, l.feedbackLabel),
          _number(account.points, l.points),
        ],
      ),
      const Divider(height: 32, color: Brand.track),
      NameSwitch(value: widget.api.showName, onChanged: _setShowName),
      _entry(
        Icons.chat_bubble_outline,
        l.myFeedback,
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MyFeedbackScreen(api: widget.api),
          ),
        ),
      ),
      _entry(
        Icons.bookmark_border,
        l.savedReviews,
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SavedReviewsScreen(api: widget.api),
          ),
        ),
      ),
      _entry(Icons.card_giftcard, l.myRewards, widget.onRewards),
      _entry(
        Icons.shield_outlined,
        l.privacy,
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                PrivacyScreen(api: widget.api, onChanged: () => reload()),
          ),
        ),
      ),
      _entry(Icons.logout, l.signOut, _signOut),
      _entry(Icons.delete_outline, l.deleteAccount, _deleteAccount),
    ],
  );

  Widget _entry(IconData glyph, String label, VoidCallback onTap) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(glyph, color: Brand.ink),
    title: Text(label, style: text(15, FontWeight.w600)),
    trailing: const Icon(Icons.chevron_right, color: Brand.muted),
    onTap: onTap,
  );

  Future<void> _setShowName(bool value) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.api.setShowName(value);
    } on ApiException {
      messenger.showSnackBar(SnackBar(content: Text(l.loadError)));
    }
    if (mounted) reload();
  }

  Widget _number(int value, String label) => Column(
    children: [
      Text('$value', style: text(24, FontWeight.w800)),
      Text(label, style: text(12, FontWeight.w500, Brand.muted)),
    ],
  );
}

/// What is stored, and the choice to show the name. Has its own back arrow.
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key, required this.api, required this.onChanged});

  final ApiClient api;
  final VoidCallback onChanged;

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  Future<void> _set(bool value) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.api.setShowName(value);
      widget.onChanged();
    } on ApiException {
      messenger.showSnackBar(SnackBar(content: Text(l.loadError)));
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            title: l.privacy,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                NameSwitch(value: widget.api.showName, onChanged: _set),
                const Divider(color: Brand.track),
                Text(
                  l.privacyText,
                  style: text(14, FontWeight.w400, Brand.secondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
