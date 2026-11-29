import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'void_theme.dart';

/// Фон с градиентом и (опционально) мягкими «жидкими» пятнами свечения.
class VoidBackdrop extends StatelessWidget {
  final VoidTheme theme;
  final Widget child;

  const VoidBackdrop({super.key, required this.theme, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.topColor, theme.bottomColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          if (theme.glow) ...[
            Positioned(
              top: -140,
              right: -100,
              child: _GlowBlob(color: theme.accentColor, size: 340, alpha: 0.16),
            ),
            Positioned(
              bottom: -180,
              left: -130,
              child: _GlowBlob(color: theme.seedColor, size: 420, alpha: 0.12),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final Color color;
  final double size;
  final double alpha;

  const _GlowBlob({required this.color, required this.size, required this.alpha});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }
}

/// Панель «жидкого стекла».
///
/// При `blur == 0` `BackdropFilter` не создаётся — экономия GPU/батареи.
class GlassPanel extends StatelessWidget {
  final VoidTheme theme;
  final Widget child;
  final double? radius;
  final double? opacity;
  final Color? tint;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BoxConstraints? constraints;
  final double? width;
  final double? height;
  final bool showBorder;

  /// Отключает BackdropFilter для больших списков (экономия GPU).
  final bool useBlur;

  const GlassPanel({
    super.key,
    required this.theme,
    required this.child,
    this.radius,
    this.opacity,
    this.tint,
    this.borderColor,
    this.padding,
    this.margin,
    this.constraints,
    this.width,
    this.height,
    this.showBorder = true,
    this.useBlur = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = tint ?? (isDark ? Colors.white : Colors.black);
    final r = radius ?? theme.radius;
    final o = opacity ?? theme.glassOpacity;

    Widget panel = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      constraints: constraints,
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: base.withValues(alpha: o),
        borderRadius: BorderRadius.circular(r),
        border: showBorder
            ? Border.all(
                color: (borderColor ?? Colors.white).withValues(alpha: theme.borderOpacity),
                width: 1,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );

    if (theme.blur > 0 && useBlur) {
      panel = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: theme.blur, sigmaY: theme.blur),
        child: panel,
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: panel,
      ),
    );
  }
}

/// Стеклянная «таблетка» для мелких элементов (чипы, индикаторы).
class GlassChip extends StatelessWidget {
  final VoidTheme theme;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassChip({
    super.key,
    required this.theme,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      theme: theme,
      radius: 100,
      padding: padding,
      opacity: theme.glassOpacity * 1.4,
      child: child,
    );
  }
}
