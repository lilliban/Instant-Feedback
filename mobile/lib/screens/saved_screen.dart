import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';
import 'review_card.dart';

/// Reviews the user saved from the place pages.
class SavedReviewsScreen extends StatelessWidget {
  const SavedReviewsScreen({super.key, required this.api});

  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            title: l.savedReviews,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: api.saved,
              builder: (context, _) {
                final items = api.saved.all;
                if (items.isEmpty) {
                  return EmptyState(
                    asset: 'bubble',
                    mascot: 'okay',
                    title: l.noSavedReviews,
                    message: l.noSavedReviewsHint,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => ReviewCard(
                    entry: items[i].entry,
                    companyName: items[i].companyName,
                    saved: true,
                    onSave: () => api.saved.remove(items[i].entry.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
