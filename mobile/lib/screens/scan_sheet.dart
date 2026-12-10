import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../nfc.dart';
import '../theme.dart';

/// Bottom sheet that reads an NFC tag. Returns the company id, or null.
Future<String?> showScanSheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => const _ScanSheet(),
    );

class _ScanSheet extends StatefulWidget {
  const _ScanSheet();

  @override
  State<_ScanSheet> createState() => _ScanSheetState();
}

class _ScanSheetState extends State<_ScanSheet>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool? _available;
  bool _foreign = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final available = await nfcAvailable();
    if (!mounted) return;
    setState(() => _available = available);
    if (!available) return;
    _pulse.repeat();
    await startScan((id) {
      if (!mounted || _done) return;
      if (id == null) {
        setState(() => _foreign = true);
      } else {
        _done = true;
        Navigator.of(context).pop(id);
      }
    });
  }

  @override
  void dispose() {
    stopScan();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final message = _available == false
        ? l.nfcUnavailable
        : _foreign
        ? l.nfcUnknownTag
        : l.scanHint;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 8, 28, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 140,
              height: 140,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, child) => Stack(
                  alignment: Alignment.center,
                  children: [
                    Opacity(
                      opacity: 1 - _pulse.value,
                      child: Container(
                        width: 80 + 60 * _pulse.value,
                        height: 80 + 60 * _pulse.value,
                        decoration: const BoxDecoration(
                          color: Brand.tint,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    child!,
                  ],
                ),
                child: const CircleAvatar(
                  radius: 40,
                  backgroundColor: Brand.green,
                  child: Icon(Icons.nfc, size: 42, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l.scanTitle,
              textAlign: TextAlign.center,
              style: text(20, FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text(14, FontWeight.w400, Brand.secondary),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.cancel),
            ),
          ],
        ),
      ),
    );
  }
}
