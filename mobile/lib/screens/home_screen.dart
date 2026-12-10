import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'company_screen.dart';
import 'feedback_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'rewards_screen.dart';
import 'scan_sheet.dart';
import 'search_screen.dart';

/// Bottom navigation with four tabs and a central button to give feedback.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api, this.initialTab = 0});

  final ApiClient api;
  final int initialTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _map = GlobalKey<MapScreenState>();
  final _rewards = GlobalKey<RewardsScreenState>();
  final _profile = GlobalKey<ProfileScreenState>();
  late int _tab = widget.initialTab;

  @override
  void initState() {
    super.initState();
    // Whoever got here needs no welcome screen at the next start.
    widget.api.markWelcomeSeen();
  }

  void _refresh() {
    _map.currentState?.reload();
    _rewards.currentState?.reload();
    _profile.currentState?.reload();
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) _refresh();
  }

  void _rate(String companyId, [int stars = 0]) => _push(
    FeedbackScreen(api: widget.api, companyId: companyId, initialStars: stars),
  );

  Future<void> _scan() async {
    final id = await showScanSheet(context);
    if (id != null && mounted) _rate(id);
  }

  void _select(int tab) {
    setState(() => _tab = tab);
    if (tab == 0) _map.currentState?.reload();
    if (tab == 2) _rewards.currentState?.reload();
    if (tab == 3) _profile.currentState?.reload();
  }

  Future<void> _choose() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (sheet) {
      final l = AppLocalizations.of(sheet);
      Widget option(IconData glyph, String label, VoidCallback action) =>
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Brand.tint,
              child: Icon(glyph, color: Brand.green),
            ),
            title: Text(label, style: text(15, FontWeight.w700)),
            onTap: () {
              Navigator.of(sheet).pop();
              action();
            },
          );
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            option(Icons.nfc, l.scanTag, _scan),
            option(Icons.search, l.findPlace, () => _select(1)),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget item(int tab, IconData glyph, String label) {
      final color = _tab == tab ? Brand.green : Brand.muted;
      return Expanded(
        child: InkWell(
          onTap: () => _select(tab),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(glyph, color: color),
              Text(label, style: text(11, FontWeight.w700, color)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: IndexedStack(
        index: _tab,
        children: [
          MapScreen(
            key: _map,
            api: widget.api,
            onSearch: () => _select(1),
            onScan: _scan,
            onOpen: (c) => _push(CompanyScreen(api: widget.api, company: c)),
            onRate: (c, stars) => _rate(c.id, stars),
          ),
          SearchScreen(api: widget.api, onExit: () => _select(0)),
          RewardsScreen(
            key: _rewards,
            api: widget.api,
            onSignIn: () => _select(3),
            onBack: () => _select(0),
          ),
          ProfileScreen(
            key: _profile,
            api: widget.api,
            onChanged: _refresh,
            onRewards: () => _select(2),
            onBack: () => _select(0),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        tooltip: l.newFeedback,
        shape: const CircleBorder(),
        backgroundColor: Brand.green,
        foregroundColor: Colors.white,
        onPressed: _choose,
        child: const Icon(Icons.add, size: 30),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        height: 68,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            item(0, Icons.location_on_outlined, l.nearby),
            item(1, Icons.search, l.search),
            const SizedBox(width: 72),
            item(2, Icons.emoji_events_outlined, l.rewards),
            item(3, Icons.person_outline, l.profile),
          ],
        ),
      ),
    );
  }
}
