import 'package:material_ui/material_ui.dart';

/// Bundled artwork from the local 东方收藏集·浮生若梦 garb export.
abstract final class AppGarb {
  static const name = '东方收藏集·浮生若梦';
  static const root = 'assets/garb/touhou';
  static const header = '$root/head_bg.png';
  static const headerTab = '$root/head_tab_bg.png';
  static const mine = '$root/head_myself_squared_bg.png';
  static const mineAnimated = '$root/head_myself_animated.webp';
  static const navigation = '$root/tail_bg.png';
  static const loading = '$root/loading.webp';
  static const ambient = '$root/ambient_bg.webp';
  static const primary = Color(0xFFCB400E);

  static String navigationIcon(String name, {bool selected = false}) =>
      '$root/tail_icon_${selected ? 'selected_' : ''}$name.png';

  static BoxDecoration backgroundDecoration(BuildContext context) {
    final colors = ColorScheme.of(context);
    return BoxDecoration(
      color: colors.surface,
      image: DecorationImage(
        image: const AssetImage(ambient),
        // This texture is already blurred: stretch the color fields so both
        // portrait phones and wide desktop windows retain the full palette.
        fit: BoxFit.fill,
        colorFilter: ColorFilter.mode(
          colors.surface.withValues(
            alpha: colors.brightness == Brightness.dark ? 0.86 : 0.38,
          ),
          BlendMode.srcATop,
        ),
      ),
    );
  }

  static BoxDecoration navigationDecoration(BuildContext context) {
    final colors = ColorScheme.of(context);
    return BoxDecoration(
      color: colors.surfaceContainer.withValues(alpha: 0.72),
      border: Border(
        top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.2)),
      ),
    );
  }
}

/// A continuous ambient canvas behind the content and both navigation layouts.
class GarbBackground extends StatelessWidget {
  const GarbBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: AppGarb.backgroundDecoration(context),
    child: Material(type: MaterialType.transparency, child: child),
  );
}

class GarbNavigationIcon extends StatelessWidget {
  const GarbNavigationIcon(this.name, {super.key, this.selected = false});

  final String name;
  final bool selected;

  @override
  Widget build(BuildContext context) => Image.asset(
    AppGarb.navigationIcon(name, selected: selected),
    width: 48,
    height: 36,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    gaplessPlayback: true,
  );
}

/// Uses an image animation so the decoration does not open a second player.
class GarbMineCover extends StatelessWidget {
  const GarbMineCover({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.of(context);
    return ExcludeSemantics(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Color(0xEBFFFFFF),
            Color(0xE6FFFFFF),
            Color(0x1FFFFFFF),
            Colors.transparent,
            Colors.transparent,
          ],
          stops: [0, 0.17, 0.4, 0.68, 0.86, 1],
        ).createShader(bounds),
        child: Image.asset(
          MediaQuery.disableAnimationsOf(context)
              ? AppGarb.mine
              : AppGarb.mineAnimated,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          gaplessPlayback: true,
          color: colors.brightness == Brightness.dark
              ? const Color(0x22000000)
              : null,
          colorBlendMode: BlendMode.srcATop,
        ),
      ),
    );
  }
}

/// Keeps profile controls at their normal size, wrapping on narrow screens.
class GarbHeaderActions extends StatelessWidget {
  const GarbHeaderActions({super.key, this.leading, required this.actions});

  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => IconButtonTheme(
    data: IconButtonThemeData(
      style: IconButton.styleFrom(
        iconSize: 24,
        fixedSize: const Size.square(48),
        padding: const EdgeInsets.all(12),
        visualDensity: VisualDensity.standard,
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ?leading,
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 4,
              runSpacing: 4,
              children: actions,
            ),
          ),
        ],
      ),
    ),
  );
}

class GarbProfileHeader extends StatelessWidget {
  const GarbProfileHeader({
    super.key,
    required this.actions,
    required this.profile,
  });

  final Widget actions;
  final Widget profile;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Stack(
      children: [
        const Positioned.fill(
          child: RepaintBoundary(child: GarbMineCover()),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: actions,
            ),
            SizedBox(
              height: (constraints.maxWidth * 0.46).clamp(160.0, 260.0).toDouble(),
            ),
            profile,
            const SizedBox(height: 12),
          ],
        ),
      ],
    ),
  );
}
