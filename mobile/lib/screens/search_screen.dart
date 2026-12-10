import 'dart:async';

import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'add_company_screen.dart';
import 'common.dart';
import 'company_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.api, this.onExit});

  /// Leaves the tab when there is nothing to go back to inside it.
  final VoidCallback? onExit;

  final ApiClient api;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _field = TextEditingController();
  Timer? _debounce;
  Option? _category;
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

  Future<List<Company>>? _results;

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    super.dispose();
  }

  /// No text and no category shows the category grid, otherwise the results.
  void _search() => setState(() {
    final query = _field.text.trim();
    _results = query.isEmpty && _category == null
        ? null
        : widget.api.search(query, _category?.id);
  });

  void _reset() {
    _debounce?.cancel();
    _field.clear();
    _category = null;
    _search();
  }

  void _open(Company company) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => CompanyScreen(api: widget.api, company: company),
    ),
  );

  Future<void> _add() async {
    final created = await Navigator.of(context).push<Company>(
      MaterialPageRoute(builder: (_) => AddCompanyScreen(api: widget.api)),
    );
    if (created == null || !mounted) return;
    _search();
    _open(created);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: _results == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _reset();
      },
      child: Scaffold(
        body: Column(
          children: [
            BrandHeader(
              title: _category?.label ?? l.search,
              onBack: _results == null ? widget.onExit : _reset,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F0F1721),
                      offset: Offset(0, 8),
                      blurRadius: 24,
                      spreadRadius: -6,
                    ),
                  ],
                ),
                child: TextField(
                  controller: _field,
                  decoration: InputDecoration(
                    hintText: l.searchHint,
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 20, right: 12),
                      child: icon('search', size: 22),
                    ),
                    prefixIconConstraints: const BoxConstraints(),
                    contentPadding: const EdgeInsets.symmetric(vertical: 20),
                    border: _pill,
                    enabledBorder: _pill,
                    focusedBorder: _pill,
                  ),
                  onChanged: (_) {
                    _debounce?.cancel();
                    _debounce = Timer(
                      const Duration(milliseconds: 300),
                      _search,
                    );
                  },
                ),
              ),
            ),
            Expanded(child: _results == null ? _grid(l) : _list(l, _results!)),
          ],
        ),
      ),
    );
  }

  static const _pill = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(32)),
    borderSide: BorderSide.none,
  );

  Widget _grid(AppLocalizations l) => Loader<List<Option>>(
    future: _categories,
    onRetry: () => setState(() {
      _categories = widget.api.categories();
    }),
    builder: (context, categories) => ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          l.browseByCategory,
          style: text(
            11,
            FontWeight.w800,
            Brand.muted,
          ).copyWith(letterSpacing: 0.9),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, box) => Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final c in categories)
                SizedBox(
                  width: (box.maxWidth - 10) / 2,
                  child: SoftCard(
                    onTap: () {
                      _category = c;
                      _search();
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CategoryBadge(c.id),
                        const SizedBox(height: 10),
                        Text(c.label, style: text(15, FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _list(AppLocalizations l, Future<List<Company>> results) =>
      Loader<List<Company>>(
        future: results,
        onRetry: _search,
        builder: (context, companies) => companies.isEmpty
            ? Column(
                children: [
                  Expanded(
                    child: EmptyState(
                      asset: 'search',
                      mascot: 'okay',
                      title: l.noCompanies,
                      message: l.noCompaniesHint,
                    ),
                  ),
                  PrimaryButton(label: l.addCompany, onPressed: _add),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: companies.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => SoftCard(
                  onTap: () => _open(companies[i]),
                  child: Row(
                    children: [
                      CompanyLogo(
                        companies[i].name,
                        color: Brand.green,
                        radius: 22,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              companies[i].name,
                              style: text(15, FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              companies[i].address,
                              style: text(12, FontWeight.w400, Brand.secondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      );
}
