import 'package:material_ui/material_ui.dart';

import '../theme/glass.dart';
import '../theme/void_theme.dart';
import 'widgets.dart';

/// Полный редактор оформления: всё меняется мгновенно и сохраняется.
class ThemeEditorScreen extends StatefulWidget {
  final VoidThemeController controller;

  const ThemeEditorScreen({super.key, required this.controller});

  @override
  State<ThemeEditorScreen> createState() => _ThemeEditorScreenState();
}

class _ThemeEditorScreenState extends State<ThemeEditorScreen> {
  VoidTheme get _theme => widget.controller.theme;

  Future<void> _update(VoidTheme theme) => widget.controller.apply(theme);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final theme = _theme;
        return Scaffold(
          body: VoidBackdrop(
            theme: theme,
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  floating: true,
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  title: Text(
                    'Редактор темы',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  actions: [
                    IconButton(
                      tooltip: 'Экспорт JSON',
                      icon: const Icon(Icons.ios_share),
                      onPressed: () => _export(context, theme),
                    ),
                    IconButton(
                      tooltip: 'Импорт JSON',
                      icon: const Icon(Icons.content_paste_go),
                      onPressed: () => _import(context),
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _preview(context, theme),
                        const SizedBox(height: 16),
                        SectionTitle('Пресеты', theme: theme),
                        _presetRow(theme),
                        SectionTitle('Цвета', theme: theme),
                        GlassPanel(
                          theme: theme,
                          useBlur: false,
                          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                          child: Column(
                            children: [
                              ColorField(
                                label: 'Основной цвет',
                                color: theme.seed,
                                onChanged: (c) => _update(theme.copyWith(seed: c)),
                              ),
                              ColorField(
                                label: 'Акцент (пусто = основной)',
                                color: theme.accent ?? theme.seed,
                                onChanged: (c) => _update(theme.copyWith(accent: c)),
                              ),
                              ColorField(
                                label: 'Фон: верх',
                                color: theme.bgTop,
                                onChanged: (c) => _update(theme.copyWith(bgTop: c)),
                              ),
                              ColorField(
                                label: 'Фон: низ',
                                color: theme.bgBottom,
                                onChanged: (c) => _update(theme.copyWith(bgBottom: c)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          icon: const Icon(Icons.restart_alt),
                          label: const Text('Акцент = основной'),
                          onPressed: () => _update(theme.copyWith(accent: null)),
                        ),
                        SectionTitle('Стекло', theme: theme),
                        GlassPanel(
                          theme: theme,
                          useBlur: false,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          child: Column(
                            children: [
                              VoidSlider(
                                label: 'Размытие',
                                value: theme.blur,
                                min: 0,
                                max: 40,
                                divisions: 40,
                                format: (v) => '${v.round()} px',
                                onChanged: (v) => _update(theme.copyWith(blur: v)),
                              ),
                              VoidSlider(
                                label: 'Прозрачность стекла',
                                value: theme.glassOpacity,
                                min: 0.02,
                                max: 0.8,
                                format: (v) => '${(v * 100).round()}%',
                                onChanged: (v) => _update(theme.copyWith(glassOpacity: v)),
                              ),
                              VoidSlider(
                                label: 'Яркость границы',
                                value: theme.borderOpacity,
                                min: 0,
                                max: 1,
                                format: (v) => '${(v * 100).round()}%',
                                onChanged: (v) => _update(theme.copyWith(borderOpacity: v)),
                              ),
                              const SizedBox(height: 4),
                              SwitchListTile(
                                title: const Text('Стеклянные сообщения'),
                                subtitle: const Text('Более дорого для GPU'),
                                value: theme.glassBubbles,
                                onChanged: (v) => _update(theme.copyWith(glassBubbles: v)),
                              ),
                              SwitchListTile(
                                title: const Text('Свечение фона'),
                                value: theme.glow,
                                onChanged: (v) => _update(theme.copyWith(glow: v)),
                              ),
                            ],
                          ),
                        ),
                        SectionTitle('Форма и текст', theme: theme),
                        GlassPanel(
                          theme: theme,
                          useBlur: false,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          child: Column(
                            children: [
                              VoidSlider(
                                label: 'Радиус скругления',
                                value: theme.radius,
                                min: 0,
                                max: 48,
                                divisions: 48,
                                format: (v) => '${v.round()} px',
                                onChanged: (v) => _update(theme.copyWith(radius: v)),
                              ),
                              VoidSlider(
                                label: 'Масштаб шрифта',
                                value: theme.fontScale,
                                min: 0.8,
                                max: 1.4,
                                divisions: 12,
                                format: (v) => '${(v * 100).round()}%',
                                onChanged: (v) => _update(theme.copyWith(fontScale: v)),
                              ),
                              const SizedBox(height: 8),
                              SegmentedButton<VoidBrightness>(
                                segments: const [
                                  ButtonSegment(value: VoidBrightness.light, label: Text('Светлая')),
                                  ButtonSegment(value: VoidBrightness.dark, label: Text('Тёмная')),
                                  ButtonSegment(value: VoidBrightness.system, label: Text('Система')),
                                ],
                                selected: {theme.brightness},
                                onSelectionChanged: (set) =>
                                    _update(theme.copyWith(brightness: set.first)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          decoration: const InputDecoration(
                            labelText: 'Название темы',
                            prefixIcon: Icon(Icons.edit_outlined),
                          ),
                          controller: TextEditingController(text: theme.name),
                          onSubmitted: (v) => _update(theme.copyWith(name: v)),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: () => widget.controller.reset(),
                          child: const Text('Сбросить до VOID AMOLED'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _preview(BuildContext context, VoidTheme theme) {
    return GlassPanel(
      theme: theme,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ПРЕДПРОСМОТР', style: Theme.of(context).textTheme.labelSmall?.copyWith(
                letterSpacing: 1.5,
                color: theme.accentColor,
              )),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: GlassPanel(
              theme: theme,
              opacity: theme.glassOpacity * 1.4,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: const Text('Привет из VOID 👋'),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: GlassPanel(
              theme: theme,
              opacity: theme.glassOpacity * 1.4,
              tint: theme.accentColor,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: const Text('Как выглядит стекло?'),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {},
            child: const Text('Кнопка'),
          ),
        ],
      ),
    );
  }

  Widget _presetRow(VoidTheme theme) {
    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kVoidPresets.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final preset = kVoidPresets[i];
          final active = preset.name == theme.name;
          return GestureDetector(
            onTap: () => _update(preset),
            child: GlassPanel(
              theme: theme,
              width: 116,
              opacity: active ? theme.glassOpacity * 2.2 : theme.glassOpacity,
              radius: 16,
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 11,
                    backgroundColor: preset.accentColor,
                  ),
                  const Spacer(),
                  Text(
                    preset.name,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _export(BuildContext context, VoidTheme theme) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Экспорт темы'),
        content: SingleChildScrollView(
          child: SelectableText(theme.toJsonString()),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('ОК')),
        ],
      ),
    );
  }

  Future<void> _import(BuildContext context) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Импорт темы'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Вставьте JSON темы'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Применить')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _update(VoidTheme.fromJsonString(controller.text));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось прочитать тему: $e')),
        );
      }
    }
  }
}
