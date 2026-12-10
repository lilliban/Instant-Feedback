import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../place_art.dart';
import '../theme.dart';
import 'common.dart';
import 'feedback_screen.dart';
import 'map_view.dart';
import 'review_card.dart';

/// Public company page: data and feedback, readable without login.
class CompanyScreen extends StatefulWidget {
  const CompanyScreen({super.key, required this.api, required this.company});

  final ApiClient api;
  final Company company;

  @override
  State<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  /// 0 = written reviews, 1 = voice comments (prototype).
  int _tab = 0;

  late Future<List<FeedbackEntry>> _feedbacks = widget.api.feedbacks(
    widget.company.id,
  );

  void _reload() => setState(() {
    _feedbacks = widget.api.feedbacks(widget.company.id);
  });

  Future<void> _give() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            FeedbackScreen(api: widget.api, companyId: widget.company.id),
      ),
    );
    if (mounted) _reload();
  }

  /// Asks for a reason, then reports the review. Works without an account.
  Future<void> _report(FeedbackEntry entry) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final reasons = {
      ReportReason.spam: l.reportSpam,
      ReportReason.offensive: l.reportOffensive,
      ReportReason.falseContent: l.reportFalse,
      ReportReason.other: l.reportOther,
    };
    final reason = await showModalBottomSheet<ReportReason>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l.reportTitle, style: text(16, FontWeight.w800)),
            ),
            for (final r in reasons.entries)
              ListTile(
                title: Text(r.value),
                onTap: () => Navigator.of(context).pop(r.key),
              ),
          ],
        ),
      ),
    );
    if (reason == null) return;
    try {
      await widget.api.report(entry.id, reason);
      messenger.showSnackBar(SnackBar(content: Text(l.reportThanks)));
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.status == 422 ? l.reportOwn : l.loadError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            title: widget.company.name,
            centered: true,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Loader<List<FeedbackEntry>>(
              future: _feedbacks,
              onRetry: _reload,
              builder: (context, entries) => ListView(
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  _hero(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Text(
                      widget.company.address,
                      textAlign: TextAlign.center,
                      style: text(13, FontWeight.w400, Brand.secondary),
                    ),
                  ),
                  if (widget.company.latitude != null &&
                      widget.company.longitude != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          height: 130,
                          child: MapView(
                            center: LatLng(
                              widget.company.latitude!,
                              widget.company.longitude!,
                            ),
                            companies: [widget.company],
                            zoom: 16,
                            interactive: false,
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: _tabs(l),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: _tab == 1
                        ? _voiceList(l, [
                            for (final e in entries)
                              if (e.viaVoice) e,
                          ])
                        : entries.isEmpty
                        ? SizedBox(
                            height: 300,
                            child: EmptyState(
                              asset: 'bubble',
                              mascot: 'okay',
                              title: l.noFeedback,
                              message: l.noFeedbackHint,
                            ),
                          )
                        : _list(context, l, entries),
                  ),
                ],
              ),
            ),
          ),
          PrimaryButton(label: l.giveFeedback, onPressed: _give),
        ],
      ),
    );
  }

  /// Cover photo with the logo on its lower edge, when the app has them.
  Widget _hero() {
    final art = placeArt(widget.company.name);
    if (art == null) return const SizedBox(height: 4);
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 160,
            margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              image: DecorationImage(
                image: AssetImage(art.cover),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            left: 36,
            bottom: -30,
            child: CompanyLogo(
              widget.company.name,
              color: Brand.green,
              radius: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs(AppLocalizations l) {
    Widget tab(String label, int index) => Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _tab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _tab == index ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            label,
            style: text(
              13,
              FontWeight.w700,
              _tab == index ? Brand.green : Brand.secondary,
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Brand.track,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(children: [tab(l.reviewsTab, 0), tab(l.voiceTab, 1)]),
    );
  }

  Widget _list(
    BuildContext context,
    AppLocalizations l,
    List<FeedbackEntry> entries,
  ) {
    final average = entries.fold(0, (sum, e) => sum + e.stars) / entries.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(average.toStringAsFixed(1), style: text(40, FontWeight.w800)),
            const SizedBox(width: 14),
            Stars(value: average.round(), size: 22),
          ],
        ),
        Text(
          l.ratings(entries.length),
          style: text(12, FontWeight.w500, Brand.secondary),
        ),
        const SizedBox(height: 10),
        for (var stars = 5; stars >= 1; stars--)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 16,
                  child: Text('$stars', style: text(11, FontWeight.w700)),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value:
                          entries.where((e) => e.stars == stars).length /
                          entries.length,
                      minHeight: 7,
                      backgroundColor: Brand.track,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ..._cards(entries),
      ],
    );
  }

  /// Spoken comments, shown as the text made from them. There is no audio.
  Widget _voiceList(AppLocalizations l, List<FeedbackEntry> entries) {
    if (entries.isEmpty) {
      return SizedBox(
        height: 300,
        child: EmptyState(
          asset: 'bubble',
          mascot: 'okay',
          title: l.noVoice,
          message: l.noVoiceHint,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.voiceCount(entries.length),
          style: text(12, FontWeight.w500, Brand.secondary),
        ),
        ..._cards(entries),
      ],
    );
  }

  List<Widget> _cards(List<FeedbackEntry> entries) => [
    for (final e in entries) ...[
      const SizedBox(height: 12),
      ListenableBuilder(
        listenable: widget.api.saved,
        builder: (context, _) => ReviewCard(
          entry: e,
          saved: widget.api.saved.contains(e.id),
          onSave: () => widget.api.saved.toggle(widget.company, e),
          onReport: () => _report(e),
        ),
      ),
    ],
  ];
}
