import 'dart:io';
import 'dart:ui' as ui;

import 'package:PiliPlus/common/garb.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('profile controls wrap without shrinking their icons or targets', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final width in [320.0, 390.0, 768.0]) {
      tester.view.physicalSize = Size(width, 300);
      for (final showBack in [false, true]) {
        var selected = -1;
        await tester.pumpWidget(
          MaterialApp(
            home: GarbBackground(
              child: Align(
                alignment: Alignment.topCenter,
                child: GarbHeaderActions(
                  leading: showBack ? BackButton(onPressed: () {}) : null,
                  actions: [
                    for (var index = 0; index < 7; index++)
                      IconButton(
                        key: ValueKey('profile-action-$index'),
                        onPressed: () => selected = index,
                        icon: const Icon(Icons.settings_outlined),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (var index = 0; index < 7; index++) {
          final button = find.byKey(ValueKey('profile-action-$index'));
          final bounds = tester.getRect(button);
          final icon = find.descendant(of: button, matching: find.byType(Icon));
          expect(bounds.size, const Size.square(48));
          expect(tester.getRect(icon).size, const Size.square(24));
          expect(bounds.left, greaterThanOrEqualTo(0));
          expect(bounds.right, lessThanOrEqualTo(width));
          await tester.tap(button);
          expect(selected, index);
        }
        if (width == 320) {
          expect(
            tester.getTopLeft(find.byKey(const ValueKey('profile-action-6'))).dy,
            greaterThan(
              tester.getTopLeft(find.byKey(const ValueKey('profile-action-0'))).dy,
            ),
          );
        }
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('ambient canvas fills phones and desktops in both themes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final brightness in Brightness.values) {
      for (final size in [const Size(320, 844), const Size(1052, 558)]) {
        tester.view.physicalSize = size;
        final captureKey = GlobalKey();
        var taps = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppGarb.primary,
                brightness: brightness,
              ),
            ),
            home: RepaintBoundary(
              key: captureKey,
              child: MediaQuery(
                data: const MediaQueryData(
                  viewPadding: EdgeInsets.fromLTRB(24, 32, 24, 0),
                ),
                child: GarbBackground(
                  child: ViewSafeArea(
                    top: true,
                    child: Center(
                      child: TextButton(
                        onPressed: () => taps++,
                        child: const Text('Touhou'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(
          () => precacheImage(
            const AssetImage(AppGarb.ambient),
            tester.element(find.byType(GarbBackground)),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Touhou'));
        await tester.pumpAndSettle();
        expect(taps, 1);
        expect(tester.takeException(), isNull);
        await tester.runAsync(() async {
          final boundary =
              captureKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1);
          try {
            final pixels = (await image.toByteData())!;
            Color pixelAt(int x, int y) {
              final offset = (y * image.width + x) * 4;
              expect(pixels.getUint8(offset + 3), 255);
              return Color.fromARGB(
                255,
                pixels.getUint8(offset),
                pixels.getUint8(offset + 1),
                pixels.getUint8(offset + 2),
              );
            }

            final corners = [
              pixelAt(0, 0),
              pixelAt(image.width - 1, 0),
              pixelAt(0, image.height - 1),
              pixelAt(image.width - 1, image.height - 1),
            ];
            // Catch an unloaded/covered texture and an unreadable theme tint.
            expect(corners.toSet().length, greaterThan(1));
            for (final color in corners) {
              expect(
                color.computeLuminance(),
                brightness == Brightness.dark
                    ? lessThan(0.15)
                    : greaterThan(0.4),
              );
            }
            final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
            final output = File(
              'build/garb-previews/ambient-${brightness.name}-'
              '${size.width.toInt()}.png',
            );
            await output.parent.create(recursive: true);
            await output.writeAsBytes(bytes!.buffer.asUint8List());
          } finally {
            image.dispose();
          }
        });
      }
    }
  });

  test('bundled garb images decode and the personal cover animates', () async {
    final assets = [
      AppGarb.header,
      AppGarb.headerTab,
      AppGarb.navigation,
      AppGarb.mine,
      AppGarb.mineAnimated,
      AppGarb.loading,
      AppGarb.ambient,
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
                decoration: AppGarb.navigationDecoration(context),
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

  testWidgets('profile header blends into the page in both themes', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final brightness in Brightness.values) {
      final captureKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppGarb.primary,
              brightness: brightness,
            ),
          ),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: RepaintBoundary(
              key: captureKey,
              child: GarbBackground(
                child: Builder(
                  builder: (context) => Scaffold(
                    backgroundColor: Colors.transparent,
                    body: ListView(
                      children: [
                        GarbProfileHeader(
                          actions: GarbHeaderActions(
                            actions: [
                              for (final icon in [
                                Icons.message_outlined,
                                Icons.visibility_off_outlined,
                                Icons.switch_account_outlined,
                                Icons.dark_mode_outlined,
                                Icons.settings_outlined,
                              ])
                                IconButton(
                                  onPressed: () {},
                                  icon: Icon(icon),
                                ),
                            ],
                          ),
                          profile: const Padding(
                            padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(radius: 27, child: Text('N')),
                                    SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Nuiio',
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          Text('硬币 55.8    经验 12660/28800'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 28),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    Text('52\n动态', textAlign: TextAlign.center),
                                    Text('58\n关注', textAlign: TextAlign.center),
                                    Text('486\n粉丝', textAlign: TextAlign.center),
                                  ],
                                ),
                                SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            '我的收藏',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                    bottomNavigationBar: DecoratedBox(
                      decoration: AppGarb.navigationDecoration(context),
                      child: NavigationBar(
                        backgroundColor: Colors.transparent,
                        surfaceTintColor: Colors.transparent,
                        elevation: 0,
                        indicatorColor: Colors.transparent,
                        selectedIndex: 2,
                        destinations: const [
                          NavigationDestination(
                            icon: GarbNavigationIcon('main'),
                            label: '首页',
                          ),
                          NavigationDestination(
                            icon: GarbNavigationIcon('dynamic'),
                            label: '动态',
                          ),
                          NavigationDestination(
                            icon: GarbNavigationIcon('myself', selected: true),
                            label: '我的',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final boundary =
            captureKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        try {
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final output = File('build/garb-previews/profile-${brightness.name}.png');
          await output.parent.create(recursive: true);
          await output.writeAsBytes(bytes!.buffer.asUint8List());
        } finally {
          image.dispose();
        }
      });
    }
  });
}
