import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/prefs.dart';

/// Режим темы.
enum VoidBrightness { light, dark, system }

/// Полностью определяет внешний вид VOID.
///
/// Все числа — ARGB-целые (`0xAARRGGBB`), поэтому тема легко
/// сериализуется/экспортируется в JSON.
class VoidTheme {
  final String name;
  final int seed;
  final int? accent;
  final VoidBrightness brightness;
  final double blur;
  final double glassOpacity;
  final double borderOpacity;
  final double radius;
  final int bgTop;
  final int bgBottom;
  final double fontScale;
  final bool glassBubbles;
  final bool glow;

  const VoidTheme({
    required this.name,
    required this.seed,
    this.accent,
    this.brightness = VoidBrightness.dark,
    this.blur = 16,
    this.glassOpacity = 0.10,
    this.borderOpacity = 0.20,
    this.radius = 22,
    this.bgTop = 0xFF000000,
    this.bgBottom = 0xFF030204,
    this.fontScale = 1.0,
    this.glassBubbles = true,
    this.glow = true,
  });

  Color get seedColor => Color(seed);
  Color get accentColor => Color(accent ?? seed);
  Color get topColor => Color(bgTop);
  Color get bottomColor => Color(bgBottom);

  VoidTheme copyWith({
    String? name,
    int? seed,
    int? accent,
    VoidBrightness? brightness,
    double? blur,
    double? glassOpacity,
    double? borderOpacity,
    double? radius,
    int? bgTop,
    int? bgBottom,
    double? fontScale,
    bool? glassBubbles,
    bool? glow,
  }) {
    return VoidTheme(
      name: name ?? this.name,
      seed: seed ?? this.seed,
      accent: accent ?? this.accent,
      brightness: brightness ?? this.brightness,
      blur: blur ?? this.blur,
      glassOpacity: glassOpacity ?? this.glassOpacity,
      borderOpacity: borderOpacity ?? this.borderOpacity,
      radius: radius ?? this.radius,
      bgTop: bgTop ?? this.bgTop,
      bgBottom: bgBottom ?? this.bgBottom,
      fontScale: fontScale ?? this.fontScale,
      glassBubbles: glassBubbles ?? this.glassBubbles,
      glow: glow ?? this.glow,
    );
  }

  Map<String, dynamic> toJson() => {
        'v': 1,
        'name': name,
        'seed': seed,
        'accent': accent,
        'brightness': brightness.name,
        'blur': blur,
        'glassOpacity': glassOpacity,
        'borderOpacity': borderOpacity,
        'radius': radius,
        'bgTop': bgTop,
        'bgBottom': bgBottom,
        'fontScale': fontScale,
        'glassBubbles': glassBubbles,
        'glow': glow,
      };

  factory VoidTheme.fromJson(Map<String, dynamic> json) {
    int color(dynamic value, int fallback) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value.replaceAll('#', ''), radix: 16) ?? fallback;
      return fallback;
    }

    double readNum(dynamic value, double fallback) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? fallback;
      return fallback;
    }

    return VoidTheme(
      name: (json['name'] as String?) ?? 'Custom',
      seed: color(json['seed'], 0x9D7BFF),
      accent: json['accent'] == null ? null : color(json['accent'], 0xB19CFF),
      brightness: VoidBrightness.values.firstWhere(
        (b) => b.name == json['brightness'],
        orElse: () => VoidBrightness.dark,
      ),
      blur: readNum(json['blur'], 16).clamp(0, 40),
      glassOpacity: readNum(json['glassOpacity'], 0.10).clamp(0, 1),
      borderOpacity: readNum(json['borderOpacity'], 0.20).clamp(0, 1),
      radius: readNum(json['radius'], 22).clamp(0, 48),
      bgTop: color(json['bgTop'], 0xFF000000),
      bgBottom: color(json['bgBottom'], 0xFF030204),
      fontScale: readNum(json['fontScale'], 1.0).clamp(0.7, 1.6),
      glassBubbles: json['glassBubbles'] is bool ? json['glassBubbles'] as bool : true,
      glow: json['glow'] is bool ? json['glow'] as bool : true,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  static VoidTheme fromJsonString(String raw) => VoidTheme.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  ThemeMode get materialThemeMode => switch (brightness) {
        VoidBrightness.light => ThemeMode.light,
        VoidBrightness.dark => ThemeMode.dark,
        VoidBrightness.system => ThemeMode.system,
      };

  Brightness resolveBrightness(Brightness platform) => switch (brightness) {
        VoidBrightness.light => Brightness.light,
        VoidBrightness.dark => Brightness.dark,
        VoidBrightness.system => platform,
      };

  ThemeData toMaterial(Brightness platform) {
    final brightness = resolveBrightness(platform);
    final scheme = ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: brightness,
    );
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: topColor,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: isDark ? Colors.white : Colors.black87,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius.clamp(12, 28)),
        ),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.72),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: Colors.white.withValues(alpha: borderOpacity)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.clamp(12, 28)),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.clamp(12, 28)),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: borderOpacity)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.clamp(12, 28)),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius.clamp(12, 28))),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? const Color(0xFF1B1728) : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: isDark ? const Color(0xFF1B1728) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
        ),
      ),
      listTileTheme: const ListTileThemeData(shape: RoundedRectangleBorder()),
      textTheme: (isDark
              ? Typography.material2021().white
              : Typography.material2021().black)
          .apply(
        fontFamily: 'Roboto',
        decoration: null,
      ),
    );
  }
}

/// Встроенные пресеты — можно использовать как основу для своих.
const List<VoidTheme> kVoidPresets = [
  VoidTheme(
    name: 'VOID AMOLED',
    seed: 0x9D7BFF,
    accent: 0xB19CFF,
    brightness: VoidBrightness.dark,
    blur: 18,
    glassOpacity: 0.10,
    borderOpacity: 0.22,
    radius: 24,
    bgTop: 0xFF000000,
    bgBottom: 0xFF030204,
    fontScale: 1.0,
    glow: false,
  ),
  VoidTheme(
    name: 'VOID Noir',
    seed: 0x9D7BFF,
    accent: 0xB19CFF,
    brightness: VoidBrightness.dark,
    blur: 18,
    glassOpacity: 0.10,
    borderOpacity: 0.22,
    radius: 24,
    bgTop: 0xFF090812,
    bgBottom: 0xFF171127,
    fontScale: 1.0,
  ),
  VoidTheme(
    name: 'Aurora Frost',
    seed: 0x4ED8C6,
    accent: 0x66E0D0,
    brightness: VoidBrightness.dark,
    blur: 24,
    glassOpacity: 0.12,
    borderOpacity: 0.28,
    radius: 28,
    bgTop: 0xFF05141B,
    bgBottom: 0xFF0A2A33,
    fontScale: 1.0,
  ),
  VoidTheme(
    name: 'Ultraviolet',
    seed: 0xFF5FA8,
    accent: 0xC08CFF,
    brightness: VoidBrightness.dark,
    blur: 14,
    glassOpacity: 0.14,
    borderOpacity: 0.25,
    radius: 20,
    bgTop: 0xFF140A20,
    bgBottom: 0xFF301050,
    fontScale: 1.0,
  ),
  VoidTheme(
    name: 'Ocean Glass',
    seed: 0x4A9EFF,
    accent: 0x6FB8FF,
    brightness: VoidBrightness.dark,
    blur: 20,
    glassOpacity: 0.09,
    borderOpacity: 0.20,
    radius: 26,
    bgTop: 0xFF04101E,
    bgBottom: 0xFF0C2440,
    fontScale: 1.0,
  ),
  VoidTheme(
    name: 'Ember',
    seed: 0xFF7A55,
    accent: 0xFF9A70,
    brightness: VoidBrightness.dark,
    blur: 12,
    glassOpacity: 0.10,
    borderOpacity: 0.18,
    radius: 18,
    bgTop: 0xFF160B08,
    bgBottom: 0xFF341208,
    fontScale: 1.0,
  ),
  VoidTheme(
    name: 'Paper',
    seed: 0x6750A4,
    accent: 0x6750A4,
    brightness: VoidBrightness.light,
    blur: 10,
    glassOpacity: 0.55,
    borderOpacity: 0.55,
    radius: 22,
    bgTop: 0xFFF7F3FF,
    bgBottom: 0xFFE8E4F5,
    fontScale: 1.0,
  ),
  VoidTheme(
    name: 'Mono',
    seed: 0xB0B0B0,
    accent: 0xE0E0E0,
    brightness: VoidBrightness.dark,
    blur: 0,
    glassOpacity: 0.06,
    borderOpacity: 0.12,
    radius: 10,
    bgTop: 0xFF080808,
    bgBottom: 0xFF131313,
    fontScale: 1.0,
  ),
];

/// Контроллер темы: загружает, сохраняет и уведомляет UI.
class VoidThemeController extends ChangeNotifier {
  VoidTheme _theme = kVoidPresets.first;

  VoidTheme get theme => _theme;

  Future<void> load() async {
    final raw = await Prefs.getString(PrefsKeys.theme);
    if (raw != null && raw.isNotEmpty) {
      try {
        _theme = VoidTheme.fromJsonString(raw);
      } catch (_) {
        _theme = kVoidPresets.first;
      }
    }
    notifyListeners();
  }

  Future<void> apply(VoidTheme theme) async {
    _theme = theme;
    await Prefs.setString(PrefsKeys.theme, theme.toJsonString());
    notifyListeners();
  }

  Future<void> reset() => apply(kVoidPresets.first);
}
