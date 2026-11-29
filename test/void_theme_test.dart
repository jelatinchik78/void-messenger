import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:void_messenger/theme/void_theme.dart';

void main() {
  test('AMOLED — тема по умолчанию', () {
    final theme = kVoidPresets.first;
    expect(theme.name, 'VOID AMOLED');
    expect(theme.bgTop, 0xFF000000);
    expect(theme.brightness, VoidBrightness.dark);
  });

  test('тема сериализуется и восстанавливается без потерь', () {
    final original = kVoidPresets[1].copyWith(name: 'Моя тема', blur: 0, glassBubbles: false);
    final restored = VoidTheme.fromJsonString(original.toJsonString());
    expect(restored.name, original.name);
    expect(restored.blur, original.blur);
    expect(restored.glassBubbles, original.glassBubbles);
    expect(restored.seed, original.seed);
    expect(restored.bgBottom, original.bgBottom);
  });

  test('Material 3 используется всегда', () {
    for (final preset in kVoidPresets) {
      final data = preset.toMaterial(Brightness.dark);
      expect(data.useMaterial3, isTrue);
    }
  });
}
