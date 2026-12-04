import 'package:PiliPlus/common/theme/app_style_theme.dart';
import 'package:material_ui/material_ui.dart';

class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!AppStyleTheme.isMiuix(theme)) return child;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: theme.cardTheme.color,
        shape: theme.cardTheme.shape,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}
