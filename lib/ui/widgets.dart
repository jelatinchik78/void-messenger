import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../core/ui_models.dart';
import '../theme/void_theme.dart';

String hexFromColor(int argb) => (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

int colorFromHex(String hex, {int fallback = 0xFF000000}) {
  var s = hex.trim().replaceAll('#', '').replaceAll('0x', '');
  if (s.length == 6) s = 'FF$s';
  if (s.length != 8) return fallback;
  return int.tryParse(s, radix: 16) ?? fallback;
}

/// Аватар с градиентным фолбэком на инициалах.
class VoidAvatar extends StatelessWidget {
  final UiChat chat;
  final double size;

  const VoidAvatar({super.key, required this.chat, this.size = 52});

  @override
  Widget build(BuildContext context) {
    final radius = Radius.circular(size / 2);
    final initials = chat.title.trim().isEmpty
        ? '?'
        : chat.title.trim().split(RegExp(r'\s+')).take(2).map((w) => w[0]).join().toUpperCase();
    final base = Color(0xFF000000 | chat.colorSeed);

    Widget fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(radius),
        gradient: LinearGradient(
          colors: [base, Color.lerp(base, Colors.white, 0.35)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );

    final path = chat.avatarPath;
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.all(radius),
          child: Image.file(
            file,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          ),
        );
      }
    }
    return ClipRRect(borderRadius: BorderRadius.all(radius), child: fallback);
  }
}

/// Строка-слайдер с подписью и форматированным значением.
class VoidSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String Function(double value)? format;
  final ValueChanged<double> onChanged;

  const VoidSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions = 100,
    this.format,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            Text(
              format?.call(value) ?? value.toStringAsFixed(2),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Поле ввода цвета: HEX + кнопка, открывающая HSV-пикер.
class ColorField extends StatelessWidget {
  final String label;
  final int color;
  final ValueChanged<int> onChanged;

  const ColorField({super.key, required this.label, required this.color, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(text: hexFromColor(color));
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Color(color),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
      ),
      title: Text(label),
      subtitle: TextField(
        controller: controller,
        onSubmitted: (v) {
          final parsed = colorFromHex(v, fallback: color);
          onChanged(parsed);
          controller.text = hexFromColor(parsed);
        },
        style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
        decoration: const InputDecoration(
          hintText: 'RRGGBB',
          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        ),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.palette_outlined),
        onPressed: () async {
          final picked = await showDialog<int>(
            context: context,
            builder: (_) => ColorPickerDialog(initial: Color(color)),
          );
          if (picked != null) onChanged(picked);
        },
      ),
    );
  }
}

/// Компактный HSV-пикер без внешних зависимостей.
class ColorPickerDialog extends StatefulWidget {
  final Color initial;

  const ColorPickerDialog({super.key, required this.initial});

  @override
  State<ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<ColorPickerDialog> {
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);
  final _hex = TextEditingController();

  @override
  void initState() {
    super.initState();
    _hex.text = hexFromColor(widget.initial.toARGB32());
  }

  Color get _color => _hsv.toColor();

  void _applyHex(String value) {
    final parsed = colorFromHex(value, fallback: _color.toARGB32());
    setState(() {
      _hsv = HSVColor.fromColor(Color(parsed));
      _hex.text = hexFromColor(parsed);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Выбор цвета'),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 56,
              decoration: BoxDecoration(
                color: _color,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hex,
              onSubmitted: _applyHex,
              decoration: const InputDecoration(
                labelText: 'HEX',
                prefixText: '#',
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 12),
            Text('Оттенок ${(_hsv.hue).round()}°'),
            Slider(
              value: _hsv.hue,
              min: 0,
              max: 360,
              divisions: 360,
              activeColor: HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor(),
              onChanged: (v) => setState(() {
                _hsv = _hsv.withHue(v);
                _hex.text = hexFromColor(_color.toARGB32());
              }),
            ),
            Text('Насыщенность ${(_hsv.saturation * 100).round()}%'),
            Slider(
              value: _hsv.saturation,
              onChanged: (v) => setState(() {
                _hsv = _hsv.withSaturation(v);
                _hex.text = hexFromColor(_color.toARGB32());
              }),
            ),
            Text('Яркость ${(_hsv.value * 100).round()}%'),
            Slider(
              value: _hsv.value,
              onChanged: (v) => setState(() {
                _hsv = _hsv.withValue(v);
                _hex.text = hexFromColor(_color.toARGB32());
              }),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final c in kVoidPresets.take(5))
                  GestureDetector(
                    onTap: () => _applyHex(hexFromColor(c.seed)),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: c.seedColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _color.toARGB32()),
          child: const Text('ОК'),
        ),
      ],
    );
  }
}

/// Стеклянный заголовок секции.
class SectionTitle extends StatelessWidget {
  final String text;
  final VoidTheme theme;

  const SectionTitle(this.text, {super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              letterSpacing: 1.3,
              color: theme.accentColor,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
