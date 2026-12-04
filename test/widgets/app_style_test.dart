import 'package:PiliPlus/common/theme/app_style_theme.dart';
import 'package:PiliPlus/main.dart';
import 'package:PiliPlus/models/common/theme/app_style.dart';
import 'package:PiliPlus/pages/setting/models/app_style_setting.dart';
import 'package:PiliPlus/pages/setting/widgets/settings_card.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

// Real disk writes can leave futures waiting on the widget test's fake clock.
// Keep the actual setting callbacks and use memory for their storage boundary.
// Real Hive settings and theme generation are covered in app_style_storage_test.
class _MemoryBox implements Box<dynamic> {
  final _values = <dynamic, dynamic>{};

  @override
  dynamic get(dynamic key, {dynamic defaultValue}) =>
      _values.containsKey(key) ? _values[key] : defaultValue;

  @override
  Future<void> put(dynamic key, dynamic value) async {
    _values[key] = value;
  }

  @override
  Future<int> clear() async {
    final count = _values.length;
    _values.clear();
    return count;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GStorage.setting = _MemoryBox();
    GStorage.video = _MemoryBox();
    GStorage.localCache = _MemoryBox();
    Get.testMode = true;
  });

  tearDownAll(() {
    Get.reset();
  });

  testWidgets(
    'settings switch styles immediately and allow switching back',
    (tester) async {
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

        expect(Pref.appStyle, style);
        expect(GStorage.setting.get(SettingBoxKey.appStyle), style.name);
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
    },
    timeout: const Timeout(Duration(seconds: 45)),
  );
}
