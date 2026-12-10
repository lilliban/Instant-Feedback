import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';

/// Sign in or create an account. Pops with true when it worked.
/// The account is optional: it is needed only to keep points and show a name.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.api, this.register = true});

  final ApiClient api;

  /// Which form is shown first.
  final bool register;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _register = widget.register;
  bool _busy = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await widget.api.signIn(
        _email.text,
        _password.text,
        displayName: _register ? _name.text : null,
      );
      navigator.pop(true);
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (e.status) {
            401 => l.wrongLogin,
            409 => l.emailTaken,
            400 => l.checkFields,
            _ => l.loadError,
          }),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static const _pill = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(28)),
    borderSide: BorderSide.none,
  );

  InputDecoration _field(String label, IconData glyph, {Widget? suffix}) =>
      InputDecoration(
        hintText: label,
        prefixIcon: Icon(glyph, size: 20, color: Brand.muted),
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: _pill,
        enabledBorder: _pill,
        focusedBorder: _pill.copyWith(
          borderSide: const BorderSide(color: Brand.green, width: 1.5),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String? required(String? v) =>
        v == null || v.trim().isEmpty ? l.requiredField : null;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: BackIcon(
                  color: Brand.ink,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Image.asset(
                  'assets/mascot/${_register ? 'great' : 'good'}.png',
                  height: 120,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _register ? l.createAccount : l.welcomeBack,
                style: text(30, FontWeight.w800, Brand.green),
              ),
              const SizedBox(height: 8),
              Text(
                l.accountHint,
                style: text(13, FontWeight.w400, Brand.secondary),
              ),
              const SizedBox(height: 24),
              if (_register) ...[
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: _field(l.displayName, Icons.person_outline),
                  validator: required,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: _field(l.email, Icons.mail_outline),
                validator: required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: _hidePassword,
                decoration: _field(
                  l.password,
                  Icons.lock_outline,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                    icon: Icon(
                      _hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: Brand.muted,
                    ),
                  ),
                ),
                validator: (v) =>
                    v == null || v.length < 8 ? l.passwordTooShort : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56),
                  shape: const StadiumBorder(),
                ),
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _register ? l.createAccount : l.signIn,
                        style: text(16, FontWeight.w600, Colors.white),
                      ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() => _register = !_register),
                child: Text(
                  _register ? l.haveAccount : l.noAccount,
                  style: text(14, FontWeight.w600, Brand.green),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
