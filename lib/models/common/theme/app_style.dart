import 'package:PiliPlus/models/common/enum_with_label.dart';

enum AppStyle implements EnumWithLabel {
  material('Material', '原有 Material 风格'),
  miuix('Miuix（小米风格）', '简洁留白、圆角卡片与轻量控件');

  @override
  final String label;
  final String description;

  const AppStyle(this.label, this.description);

  static AppStyle fromStorage(Object? value) => switch (value) {
    'miuix' => miuix,
    _ => material,
  };
}
