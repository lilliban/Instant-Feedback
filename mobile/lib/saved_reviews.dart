import 'package:flutter/foundation.dart';

import 'api.dart';

/// A review the user saved, with the place it belongs to.
class SavedReview {
  const SavedReview(this.companyId, this.companyName, this.entry);

  final String companyId;
  final String companyName;
  final FeedbackEntry entry;
}

/// Reviews saved on this device. Kept in memory only for now, like the
/// session: closing the app clears the list.
class SavedReviews extends ChangeNotifier {
  final _items = <String, SavedReview>{};

  /// Newest saved first.
  List<SavedReview> get all => _items.values.toList().reversed.toList();

  bool contains(String feedbackId) => _items.containsKey(feedbackId);

  void remove(String feedbackId) {
    if (_items.remove(feedbackId) != null) notifyListeners();
  }

  void toggle(Company company, FeedbackEntry entry) {
    if (_items.remove(entry.id) == null) {
      _items[entry.id] = SavedReview(company.id, company.name, entry);
    }
    notifyListeners();
  }
}
