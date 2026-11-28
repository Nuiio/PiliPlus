import 'dart:ui' as ui;

import 'package:PiliPlus/common/garb.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled garb images decode and the personal cover animates', () async {
    final assets = [
      AppGarb.header,
      AppGarb.headerTab,
      AppGarb.navigation,
      AppGarb.mine,
      AppGarb.mineAnimated,
      AppGarb.loading,
      for (final name in ['main', 'dynamic', 'myself', 'pub_btn_bg']) ...[
        AppGarb.navigationIcon(name),
        AppGarb.navigationIcon(name, selected: true),
      ],
    ];
    for (final asset in assets) {
      final bytes = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
      try {
        if (asset == AppGarb.mineAnimated) {
          expect(codec.frameCount, greaterThan(1));
        }
        final frame = await codec.getNextFrame();
        expect(frame.image.width, greaterThan(0), reason: asset);
        expect(frame.image.height, greaterThan(0), reason: asset);
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
    }
  });

  testWidgets('navigation fits small screens and switches selected artwork', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final width in [320.0, 390.0, 768.0]) {
      tester.view.physicalSize = Size(width, 844);
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              bottomNavigationBar: DecoratedBox(
                decoration: AppGarb.decoration(context, AppGarb.navigation),
                child: NavigationBar(
                  selectedIndex: selected,
                  onDestinationSelected: (value) =>
                      setState(() => selected = value),
                  destinations: const [
                    NavigationDestination(
                      icon: GarbNavigationIcon('main'),
                      selectedIcon: GarbNavigationIcon('main', selected: true),
                      label: '首页',
                    ),
                    NavigationDestination(
                      icon: GarbNavigationIcon('dynamic'),
                      selectedIcon: GarbNavigationIcon('dynamic', selected: true),
                      label: '动态',
                    ),
                    NavigationDestination(
                      icon: GarbNavigationIcon('myself'),
                      selectedIcon: GarbNavigationIcon('myself', selected: true),
                      label: '我的',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('动态'));
      await tester.pumpAndSettle();
      expect(selected, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('reduced animation uses the still cover in both themes', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: SizedBox(width: 390, height: 300, child: GarbMineCover()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, AppGarb.mine);
      expect(tester.takeException(), isNull);
    }
  });
}
