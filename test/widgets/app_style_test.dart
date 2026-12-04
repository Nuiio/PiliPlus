import 'dart:io';

import 'package:PiliPlus/common/theme/app_style_theme.dart';
import 'package:PiliPlus/main.dart';
import 'package:PiliPlus/models/common/theme/app_style.dart';
import 'package:PiliPlus/pages/setting/models/app_style_setting.dart';
import 'package:PiliPlus/pages/setting/widgets/settings_card.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

ThemeData _theme(Brightness brightness) => ThemeUtils.getThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFFCB400E),
    brightness: brightness,
  ),
  isDynamic: false,
  isDark: brightness == Brightness.dark,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('piliplus-style-test-');
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting');
    GStorage.video = await Hive.openBox('video');
    GStorage.localCache = await Hive.openBox('localCache');
  });

  setUp(() async {
    await GStorage.setting.clear();
    Get.testMode = true;
  });

  tearDownAll(() async {
    await Get.reset();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('existing and unknown settings fall back to Material', () async {
    expect(Pref.appStyle, AppStyle.material);
    for (final value in ['unknown', -1, true]) {
      await GStorage.setting.put(SettingBoxKey.appStyle, value);
      expect(Pref.appStyle, AppStyle.material);
    }
  });

  test('saved style is applied to both themes and preserves accent colors', () async {
    final light = _theme(Brightness.light);
    final dark = _theme(Brightness.dark);
    await GStorage.setting.put(SettingBoxKey.appStyle, AppStyle.miuix.name);

    final miuixLight = _theme(Brightness.light);
    final miuixDark = _theme(Brightness.dark);
    expect(Pref.appStyle, AppStyle.miuix);
    expect(AppStyleTheme.isMiuix(miuixLight), isTrue);
    expect(AppStyleTheme.isMiuix(miuixDark), isTrue);
    expect(miuixLight.scaffoldBackgroundColor, const Color(0xFFF7F7F7));
    expect(miuixLight.cardTheme.color, Colors.white);
    expect(miuixDark.scaffoldBackgroundColor, Colors.black);
    expect(miuixDark.cardTheme.color, const Color(0xFF242424));
    expect(miuixLight.colorScheme.primary, light.colorScheme.primary);
    expect(miuixDark.colorScheme.primary, dark.colorScheme.primary);

    await GStorage.setting.put(SettingBoxKey.appStyle, AppStyle.material.name);
    final restored = _theme(Brightness.light);
    expect(AppStyleTheme.isMiuix(restored), isFalse);
    expect(restored.scaffoldBackgroundColor, light.scaffoldBackgroundColor);
    expect(restored.switchTheme.thumbIcon, light.switchTheme.thumbIcon);
  });

  test('pure black mode preserves the selected style', () async {
    await GStorage.setting.put(SettingBoxKey.isPureBlackTheme, true);
    for (final style in AppStyle.values) {
      await GStorage.setting.put(SettingBoxKey.appStyle, style.name);
      final theme = _theme(Brightness.dark);
      expect(theme.scaffoldBackgroundColor, Colors.black);
      expect(theme.extension<AppStyleTheme>()?.style, style);
    }
  });

  testWidgets('settings switch styles immediately and allow switching back', (
    tester,
  ) async {
    final (light, dark) = MyApp.getAllTheme();
    await tester.pumpWidget(
      GetMaterialApp(
        theme: light,
        darkTheme: dark,
        themeMode: ThemeMode.light,
        home: Scaffold(
          body: SettingsCard(child: appStyleSetting.widget),
        ),
      ),
    );

    for (final style in [AppStyle.miuix, AppStyle.material]) {
      await tester.tap(find.text('界面风格'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(style.label));
      await tester.pumpAndSettle();
      await tester.runAsync(() => GStorage.setting.flush());
      await tester.pumpAndSettle();

      expect(Pref.appStyle, style);
      final theme = Theme.of(tester.element(find.text('界面风格')));
      expect(AppStyleTheme.isMiuix(theme), style == AppStyle.miuix);
      expect(find.text('当前：${style.label} · Material / Miuix'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.text('界面风格'));
    await tester.pumpAndSettle();
    Get.back<void>();
    await tester.pumpAndSettle();
    expect(Pref.appStyle, AppStyle.material);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
