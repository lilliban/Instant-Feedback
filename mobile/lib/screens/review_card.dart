import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';

/// One public review: author, eye (name shown or anonymous), rating, comment,
/// and the actions save and report.
class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.entry,
    required this.saved,
    required this.onSave,
    this.companyName,
    this.onReport,
  });

  final FeedbackEntry entry;
  final bool saved;
  final VoidCallback onSave;

  /// Shown above the author when reviews of several places are listed.
  final String? companyName;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final low = entry.stars <= 2;
    final date = entry.createdAt;
    final named = entry.authorName != null;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (companyName != null) ...[
            Text(companyName!, style: text(12, FontWeight.w800, Brand.green)),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: named ? Brand.lime : Brand.track,
                child: named
                    ? Text(
                        entry.authorName!.characters.first.toUpperCase(),
                        style: text(14, FontWeight.w800, Brand.green),
                      )
                    : const Icon(
                        Icons.person_outline,
                        size: 18,
                        color: Brand.muted,
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.authorName ?? l.anonymous,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text(14, FontWeight.w700),
                    ),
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
              // Open eye: the author chose to show the name.
              Tooltip(
                message: named ? l.nameVisible : l.nameNotVisible,
                child: Icon(
                  named
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                  color: Brand.muted,
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                label: l.stars(entry.stars),
                excludeSemantics: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: low ? Brand.lowTint : Brand.tint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${entry.stars}.0',
                    style: text(
                      13,
                      FontWeight.w800,
                      low ? Brand.low : Brand.green,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (entry.comment != null && entry.comment!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              entry.comment!,
              style: text(13, FontWeight.w400, Brand.secondary),
            ),
          ],
          if (entry.viaVoice) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Brand.tint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.mic, size: 12, color: Brand.green),
                    const SizedBox(width: 4),
                    Text(
                      l.fromVoice,
                      style: text(10, FontWeight.w700, Brand.green),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onSave,
                style: TextButton.styleFrom(
                  foregroundColor: saved ? Brand.green : Brand.muted,
                  visualDensity: VisualDensity.compact,
                ),
                icon: Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  size: 20,
                ),
                label: Text(
                  saved ? l.savedReview : l.saveReview,
                  style: text(12, FontWeight.w700),
                ),
              ),
              if (onReport != null)
                IconButton(
                  tooltip: l.report,
                  visualDensity: VisualDensity.compact,
                  onPressed: onReport,
                  icon: const Icon(Icons.flag_outlined, color: Brand.muted),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
