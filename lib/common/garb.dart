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
  static const primary = Color(0xFFCB400E);

  static String navigationIcon(String name, {bool selected = false}) =>
      '$root/tail_icon_${selected ? 'selected_' : ''}$name.png';

  static BoxDecoration decoration(
    BuildContext context,
    String asset, {
    BoxFit fit = BoxFit.cover,
    Alignment alignment = Alignment.center,
  }) {
    final colors = ColorScheme.of(context);
    return BoxDecoration(
      color: colors.surface,
      image: DecorationImage(
        image: AssetImage(asset),
        fit: fit,
        alignment: alignment,
        colorFilter: colors.brightness == Brightness.dark
            ? const ColorFilter.mode(Color(0x88000000), BlendMode.srcATop)
            : null,
      ),
    );
  }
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
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            MediaQuery.disableAnimationsOf(context)
                ? AppGarb.mine
                : AppGarb.mineAnimated,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            gaplessPlayback: true,
            color: colors.brightness == Brightness.dark
                ? const Color(0x99000000)
                : null,
            colorBlendMode: BlendMode.srcATop,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.surface.withValues(alpha: 0.06),
                  colors.surface.withValues(alpha: 0.15),
                  colors.surface,
                ],
                stops: const [0, 0.6, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
