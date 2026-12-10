import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';

class AddCompanyScreen extends StatefulWidget {
  const AddCompanyScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<AddCompanyScreen> createState() => _AddCompanyScreenState();
}

class _AddCompanyScreenState extends State<AddCompanyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fields = <String, String>{};
  bool _saving = false;
  late Future<List<Option>> _categories = widget.api.categories();

  String? _language;

  /// The categories come from the server in the language of the app, so they
  /// are loaded again when the language changes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (_language != null && _language != language) {
      _categories = widget.api.categories();
    }
    _language = language;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final company = await widget.api.addCompany(_fields);
      if (mounted) navigator.pop(company);
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.status == 422 ? l.addressNotFound : l.loadError),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String? required(String? v) =>
        v == null || v.trim().isEmpty ? l.requiredField : null;
    Widget field(String name, String label, int max) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        decoration: InputDecoration(labelText: label, counterText: ''),
        maxLength: max,
        validator: required,
        onSaved: (v) => _fields[name] = v!.trim(),
      ),
    );
    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            title: l.addCompany,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Loader<List<Option>>(
              future: _categories,
              onRetry: () => setState(() {
                _categories = widget.api.categories();
              }),
              builder: (context, categories) => Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      field('name', l.companyName, 200),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(labelText: l.category),
                        items: [
                          for (final c in categories)
                            DropdownMenuItem(value: c.id, child: Text(c.label)),
                        ],
                        validator: required,
                        onChanged: (_) {},
                        onSaved: (v) => _fields['category'] = v!,
                      ),
                      const SizedBox(height: 14),
                      field('street', l.street, 200),
                      field('postalCode', l.postalCode, 20),
                      field('city', l.city, 100),
                      Text(
                        l.mapAttribution,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          PrimaryButton(label: l.addCompany, onPressed: _saving ? null : _save),
        ],
      ),
    );
  }
}
