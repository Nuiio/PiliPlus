import 'package:PiliPlus/models/common/theme/app_style.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

NormalModel get appStyleSetting => NormalModel(
  title: '界面风格',
  leading: const Icon(Icons.dashboard_customize_outlined),
  getSubtitle: () => '当前：${Pref.appStyle.label} · Material / Miuix',
  onTap: _showAppStyleDialog,
);

Future<void> _showAppStyleDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final current = Pref.appStyle;
  final result = await showDialog<AppStyle>(
    context: context,
    builder: (context) => SelectDialog<AppStyle>(
      title: '界面风格',
      value: current,
      values: AppStyle.values.map((style) => (style, style.label)).toList(),
      subtitleBuilder: (context, index, style) => Text(style.description),
    ),
  );
  if (result == null || result == current) return;

  await GStorage.setting.put(SettingBoxKey.appStyle, result.name);
  Get.updateMyAppTheme();
  setState();
}
