import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';

/// The feedback the user sent. Signed in, the eye shows or hides the name on
/// each one. A guest sees what this phone sent.
class MyFeedbackScreen extends StatefulWidget {
  const MyFeedbackScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<MyFeedbackScreen> createState() => _MyFeedbackScreenState();
}

class _MyFeedbackScreenState extends State<MyFeedbackScreen> {
  late Future<List<MyFeedback>> _items = widget.api.myFeedbacks();

  void _reload() => setState(() {
    _items = widget.api.myFeedbacks();
  });

  Future<void> _toggle(MyFeedback item) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.api.setFeedbackNameVisible(item.id, !item.showName);
      if (mounted) _reload();
    } on ApiException {
      messenger.showSnackBar(SnackBar(content: Text(l.loadError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            title: l.myFeedback,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          if (!widget.api.signedIn)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Text(
                l.historyOnPhone,
                style: text(12, FontWeight.w400, Brand.muted),
              ),
            ),
          Expanded(
            child: Loader<List<MyFeedback>>(
              future: _items,
              onRetry: _reload,
              builder: (context, items) => items.isEmpty
                  ? EmptyState(
                      asset: 'bubble',
                      title: l.noMyFeedback,
                      message: l.noMyFeedbackHint,
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        for (final item in items) ...[
                          _card(context, l, item),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, AppLocalizations l, MyFeedback item) {
    final date = item.createdAt;
    final note = switch (item.status) {
      'REJECTED' => l.statusRejected,
      'UNDER_REVIEW' => l.statusUnderReview,
      _ => null,
    };
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.companyName, style: text(15, FontWeight.w700)),
                    if (date != null)
                      Text(
                        MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(date.toLocal()),
                        style: text(11, FontWeight.w400, Brand.muted),
                      ),
                  ],
                ),
              ),
              Stars(value: item.stars, size: 18),
            ],
          ),
          if (item.comment != null) ...[
            const SizedBox(height: 8),
            Text(
              item.comment!,
              style: text(13, FontWeight.w400, Brand.secondary),
            ),
          ],
          if (note != null) ...[
            const SizedBox(height: 8),
            Text(note, style: text(12, FontWeight.w600, Brand.low)),
          ] else if (item.points > 0) ...[
            const SizedBox(height: 8),
            Text(
              l.pointsOnThis(item.points),
              style: text(12, FontWeight.w700, Brand.green),
            ),
          ],
          // A guest is always anonymous, so there is nothing to switch.
          if (widget.api.signedIn)
            Align(
              alignment: Alignment.centerLeft,
              child: Tooltip(
                message: item.showName ? l.nameOnThis : l.anonymousOnThis,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Brand.green,
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () => _toggle(item),
                  icon: Icon(
                    item.showName
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 18,
                  ),
                  label: Text(
                    item.showName ? l.reviewNameShown : l.reviewNameHidden,
                    style: text(12, FontWeight.w600, Brand.green),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
