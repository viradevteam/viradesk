import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';

const maliDark = Color(0xFF063746);
const maliTeal = Color(0xFF087F78);
const maliGreen = Color(0xFF12DDB0);

/// Uses the supplied MaliDesk artwork, or draws a matching two-tone icon.
class MaliIcon extends StatelessWidget {
  final String? asset;
  final IconData? icon;
  final double size;
  final bool accent;

  const MaliIcon(this.asset, {Key? key, this.size = 24})
      : icon = null,
        accent = false,
        super(key: key);

  const MaliIcon.glyph(this.icon, {Key? key, this.size = 24, this.accent = false})
      : asset = null,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (asset != null) {
      final image = Image.asset(
        'assets/malidesk/icon-$asset.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
      if (!dark) return image;
      return Container(
        width: size + 4,
        height: size + 4,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF7F3),
          borderRadius: BorderRadius.circular(size * .28),
        ),
        child: image,
      );
    }
    final glyph = ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: accent
            ? const [maliGreen, Color(0xFF00BFA5)]
            : dark
                ? const [Color(0xFFB8F5E8), Color(0xFF36D8B8)]
                : const [Color(0xFF0B7180), maliDark, Color(0xFF087F78)],
      ).createShader(bounds),
      child: Icon(icon, size: size, color: Colors.white),
    );
    return SizedBox(width: size, height: size, child: Center(child: glyph));
  }
}

Widget maliTheme(BuildContext context, Widget child) {
  final base = Theme.of(context);
  final dark = base.brightness == Brightness.dark;
  final rtl = isRtlAppLocale();
  final theme = base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: 'Vazirmatn'),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Vazirmatn'),
    iconTheme: base.iconTheme.copyWith(
        color: dark ? const Color(0xFF7CE8D0) : maliDark),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: maliTeal,
        foregroundColor: Colors.white,
        elevation: 0,
        textStyle: const TextStyle(
            fontFamily: 'Vazirmatn', fontSize: 14, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: dark ? maliGreen : maliTeal,
        textStyle: const TextStyle(
            fontFamily: 'Vazirmatn', fontSize: 13, fontWeight: FontWeight.w500),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: dark ? Colors.white : maliDark,
        textStyle: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
  return Directionality(
    textDirection: rtl ? TextDirection.rtl : Directionality.of(context),
    child: Theme(
      data: theme,
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontFamily: 'Vazirmatn'),
        child: child,
      ),
    ),
  );
}

RenderBox? _maliOverlay(BuildContext context) {
  final overlay = Navigator.of(context).overlay?.context.findRenderObject();
  return overlay is RenderBox && overlay.hasSize ? overlay : null;
}

/// Overlay-relative popup position for a global pointer location.
RelativeRect maliMenuAt(BuildContext context, Offset global) {
  final overlay = _maliOverlay(context);
  if (overlay == null) {
    final size = MediaQuery.of(context).size;
    return RelativeRect.fromRect(global & Size.zero, Offset.zero & size);
  }
  return RelativeRect.fromRect(overlay.globalToLocal(global) & Size.zero,
      Offset.zero & overlay.size);
}

/// Overlay-relative popup position just below the widget of [anchor].
RelativeRect maliMenuBelow(BuildContext anchor) {
  final box = anchor.findRenderObject();
  final overlay = _maliOverlay(anchor);
  if (box is! RenderBox || !box.hasSize || overlay == null) {
    return maliMenuAt(anchor, Offset.zero);
  }
  final topLeft = box.localToGlobal(Offset.zero, ancestor: overlay);
  final rect = Rect.fromLTWH(
      topLeft.dx, topLeft.dy + box.size.height + 2, box.size.width, 0);
  return RelativeRect.fromRect(rect, Offset.zero & overlay.size);
}

TextDirection maliMenuDirection(BuildContext context) =>
    isRtlAppLocale() ? TextDirection.rtl : Directionality.of(context);

BoxDecoration maliCard(BuildContext context, {Color? color}) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: color ?? (dark ? const Color(0xFF22272D) : Colors.white),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
        color: dark ? const Color(0xFF343D42) : const Color(0xFFDCE8E4)),
    boxShadow: dark
        ? null
        : [
            BoxShadow(
              color: maliDark.withOpacity(.04),
              blurRadius: 12,
              offset: const Offset(0, 3),
            )
          ],
  );
}
