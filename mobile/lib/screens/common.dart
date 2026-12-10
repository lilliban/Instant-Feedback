import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/app_localizations.dart';
import '../language.dart';
import '../place_art.dart';
import '../theme.dart';

Widget icon(String name, {double? size}) =>
    SvgPicture.asset('assets/icons/$name.svg', width: size, height: size);

/// Green block with rounded bottom corners, as on every Figma screen.
class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    this.title,
    this.onBack,
    this.child,
    this.centered = false,
    this.trailing,
  });

  final String? title;
  final VoidCallback? onBack;
  final Widget? child;
  final bool centered;

  /// Widget at the right end of the title row, for example the language.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Brand.green,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
        ),
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + 8,
          16,
          20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (onBack != null)
                  BackIcon(onPressed: onBack!)
                else
                  const SizedBox(width: 8, height: 48),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title ?? '',
                    textAlign: centered ? TextAlign.center : TextAlign.start,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text(18, FontWeight.w700, Colors.white),
                  ),
                ),
                if (trailing != null)
                  trailing!
                else if (centered && onBack != null)
                  const SizedBox(width: 52),
              ],
            ),
            if (child != null) ...[const SizedBox(height: 8), child!],
          ],
        ),
      ),
    );
  }
}

/// Globe that opens the list of languages.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key, this.color = Colors.white});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<Locale>(
      tooltip: AppLocalizations.of(context).language,
      icon: Icon(Icons.language, color: color),
      onSelected: (locale) => appLanguage.value = locale,
      itemBuilder: (_) => [
        for (final entry in languages.entries)
          CheckedPopupMenuItem<Locale>(
            value: entry.key,
            checked: entry.key.languageCode == current,
            child: Text(entry.value),
          ),
      ],
    );
  }
}

/// The one back arrow of the app, in the colour of the screen it is on.
class BackIcon extends StatelessWidget {
  const BackIcon({
    super.key,
    required this.onPressed,
    this.color = Colors.white,
  });

  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: onPressed,
    icon: SvgPicture.asset(
      'assets/icons/back_light.svg',
      width: 26,
      height: 26,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    ),
  );
}

/// Full width call to action at the bottom of a screen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Brand.green,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Brand.track,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: text(
            16,
            FontWeight.w600,
            onPressed == null ? Brand.muted : Colors.white,
          ),
        ),
      ),
    ),
  );
}

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      boxShadow: Brand.cardShadow,
    ),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(18), child: child),
      ),
    ),
  );
}

/// Tinted circle with an icon, title and short explanation.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.asset,
    required this.title,
    required this.message,
    this.mascot,
  });

  final String asset;
  final String title;
  final String message;

  /// Name of a mascot picture (assets/mascot). It replaces the round icon.
  final String? mascot;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          if (mascot != null)
            Image.asset(
              'assets/mascot/$mascot.png',
              height: 130,
              excludeFromSemantics: true,
            )
          else
            Container(
              width: 104,
              height: 104,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Brand.tint,
                shape: BoxShape.circle,
              ),
              child: icon(asset, size: 40),
            ),
          const SizedBox(height: 28),
          Text(
            title,
            textAlign: TextAlign.center,
            style: text(20, FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: text(15, FontWeight.w400, Brand.secondary),
          ),
        ],
      ),
    ),
  );
}

/// Five stars. With no [onChanged] it only shows a value.
class Stars extends StatelessWidget {
  const Stars({super.key, required this.value, this.onChanged, this.size = 56});

  final int value;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget star(int i) => AnimatedScale(
      scale: onChanged != null && i <= value ? 1.12 : 1,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      child: Icon(
        i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
        size: size,
        color: i <= value ? Brand.coral : Brand.muted,
      ),
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            if (onChanged == null)
              star(i)
            else
              Tooltip(
                message: l.stars(i),
                child: InkResponse(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged!(i);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: star(i),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// Loading, error with retry, or content.
class Loader<T> extends StatelessWidget {
  const Loader({
    super.key,
    required this.future,
    required this.onRetry,
    required this.builder,
  });

  final Future<T> future;
  final VoidCallback onRetry;
  final Widget Function(BuildContext, T) builder;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.loadError, textAlign: TextAlign.center),
                TextButton(onPressed: onRetry, child: Text(l.retry)),
              ],
            ),
          );
        }
        return builder(context, snapshot.data as T);
      },
    );
  }
}

/// Round icon of a company category, also used as map marker.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge(this.category, {super.key, this.marker = false});

  final String category;
  final bool marker;

  @override
  Widget build(BuildContext context) {
    final glyph = switch (category) {
      'SHOP' => Icons.shopping_bag_outlined,
      'SUPERMARKET' => Icons.shopping_cart_outlined,
      'BANK' => Icons.account_balance_outlined,
      'PHARMACY' => Icons.local_pharmacy_outlined,
      'RESTAURANT' => Icons.restaurant,
      'HAIRDRESSER' => Icons.content_cut,
      _ => Icons.storefront,
    };
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: marker ? Brand.green : Brand.tint,
        shape: BoxShape.circle,
        border: marker ? Border.all(color: Colors.white, width: 3) : null,
        boxShadow: marker ? Brand.cardShadow : null,
      ),
      child: Icon(glyph, size: 22, color: marker ? Colors.white : Brand.green),
    );
  }
}

/// Open eye: the name is shown. Crossed-out eye: the review is anonymous.
class NameSwitch extends StatelessWidget {
  const NameSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(
        value ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: Brand.green,
      ),
      title: Text(l.showName, style: text(15, FontWeight.w700)),
      subtitle: Text(
        value ? l.nameShown : l.nameHidden,
        style: text(12, FontWeight.w500, Brand.muted),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// Logo of a known place or chain, otherwise the first letter of the name.
class CompanyLogo extends StatelessWidget {
  const CompanyLogo(
    this.name, {
    super.key,
    required this.color,
    this.radius = 26,
  });

  final String name;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final art = placeArt(name);
    if (art != null) {
      return Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          image: DecorationImage(
            image: AssetImage(art.logo),
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    final lower = name.toLowerCase();
    final logo = lower.startsWith('migros')
        ? 'migros'
        : lower.startsWith('coop')
        ? 'coop'
        : null;
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white,
      child: logo == null
          ? Text(
              name.characters.first.toUpperCase(),
              style: text(22, FontWeight.w800, color),
            )
          : Padding(
              padding: const EdgeInsets.all(7),
              child: SvgPicture.asset('assets/logos/$logo.svg'),
            ),
    );
  }
}
