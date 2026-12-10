import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../place_art.dart';
import '../theme.dart';
import 'common.dart';

/// Large card of one place: banner, initial, rating and stars to rate it.
/// The banner is the cover photo when the app has one, otherwise a colour per category.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.company,
    required this.rating,
    required this.onOpen,
    required this.onRate,
    this.meters,
  });

  final Company company;
  final Rating? rating;
  final double? meters;
  final VoidCallback onOpen;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (colors, glyph) = switch (company.category) {
      'SUPERMARKET' => (
        const [Color(0xFF0B5D4E), Color(0xFF7FBF5A)],
        Icons.shopping_cart_outlined,
      ),
      'RESTAURANT' => (
        const [Color(0xFFB8402A), Color(0xFFFF9A62)],
        Icons.restaurant,
      ),
      'HAIRDRESSER' => (
        const [Color(0xFF3B3A36), Color(0xFFC9A66B)],
        Icons.content_cut,
      ),
      'BANK' => (
        const [Color(0xFF1F3A5F), Color(0xFF5B8DB8)],
        Icons.account_balance_outlined,
      ),
      'PHARMACY' => (
        const [Color(0xFF7A2E5D), Color(0xFFD97BA6)],
        Icons.local_pharmacy_outlined,
      ),
      _ => (const [Brand.green, Color(0xFF3F8F7A)], Icons.storefront),
    };
    final art = placeArt(company.name);
    final distance = meters == null
        ? null
        : meters! < 1000
        ? '${meters!.round()} m'
        : '${(meters! / 1000).toStringAsFixed(1)} km';

    return SoftCardFrame(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 140,
            decoration: BoxDecoration(
              gradient: art == null
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: colors,
                    )
                  : null,
              image: art == null
                  ? null
                  : DecorationImage(
                      image: AssetImage(art.cover),
                      fit: BoxFit.cover,
                      colorFilter: const ColorFilter.mode(
                        Colors.black26,
                        BlendMode.darken,
                      ),
                    ),
            ),
            child: Stack(
              children: [
                if (art == null)
                  Positioned(
                    right: 24,
                    bottom: -18,
                    child: Icon(glyph, size: 110, color: Colors.white24),
                  ),
                Positioned(
                  left: 14,
                  bottom: 12,
                  child: CompanyLogo(company.name, color: colors.first),
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: Brand.coral,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          rating?.average.toStringAsFixed(1) ?? '–',
                          style: text(13, FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(company.name, style: text(16, FontWeight.w800)),
                Text(
                  [company.address, ?distance].join('  |  '),
                  style: text(12, FontWeight.w500, Brand.secondary),
                ),
                const Divider(height: 18, color: Brand.track),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.tapToRate,
                        style: text(12, FontWeight.w700, Brand.green),
                      ),
                    ),
                    SizedBox(
                      width: 190,
                      child: Stars(value: 0, size: 28, onChanged: onRate),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// White rounded card without padding, so a banner can reach its edges.
class SoftCardFrame extends StatelessWidget {
  const SoftCardFrame({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1F0F1721),
          offset: Offset(0, 3),
          blurRadius: 12,
        ),
      ],
    ),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    ),
  );
}
