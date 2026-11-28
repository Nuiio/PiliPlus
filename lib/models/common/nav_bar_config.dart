import 'package:PiliPlus/common/garb.dart';
import 'package:PiliPlus/models/common/enum_with_label.dart';
import 'package:PiliPlus/pages/dynamics/view.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/mine/view.dart';
import 'package:material_ui/material_ui.dart';

enum NavigationBarType implements EnumWithLabel {
  home(
    '首页',
    GarbNavigationIcon('main'),
    GarbNavigationIcon('main', selected: true),
    HomePage(),
  ),
  dynamics(
    '动态',
    GarbNavigationIcon('dynamic'),
    GarbNavigationIcon('dynamic', selected: true),
    DynamicsPage(),
  ),
  mine(
    '我的',
    GarbNavigationIcon('myself'),
    GarbNavigationIcon('myself', selected: true),
    MinePage(),
  ),
  ;

  @override
  final String label;
  final Widget icon;
  final Widget selectIcon;
  final Widget page;

  const NavigationBarType(this.label, this.icon, this.selectIcon, this.page);
}
