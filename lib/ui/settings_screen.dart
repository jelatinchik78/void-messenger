import 'package:material_ui/material_ui.dart';

import '../core/prefs.dart';
import '../core/td_service.dart';
import '../theme/glass.dart';
import '../theme/void_theme.dart';
import 'theme_editor_screen.dart';
import 'widgets.dart';

class SettingsScreen extends StatefulWidget {
  final TdService service;
  final VoidThemeController themeController;
  final Future<void> Function(String apiId, String apiHash) onCredentialsChanged;

  const SettingsScreen({
    super.key,
    required this.service,
    required this.themeController,
    required this.onCredentialsChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _openEditor() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ThemeEditorScreen(controller: widget.themeController),
      ),
    );
  }

  Future<void> _editCredentials() async {
    final id = TextEditingController(text: await Prefs.getString(PrefsKeys.apiId) ?? '');
    final hash = TextEditingController(text: await Prefs.getString(PrefsKeys.apiHash) ?? '');
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ключи API'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: id, decoration: const InputDecoration(labelText: 'API ID')),
            const SizedBox(height: 12),
            TextField(controller: hash, decoration: const InputDecoration(labelText: 'API hash')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Сохранить')),
        ],
      ),
    );
    if (ok == true && int.tryParse(id.text) != null && hash.text.trim().isNotEmpty) {
      await widget.onCredentialsChanged(id.text.trim(), hash.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ключи сохранены. Перезапустите приложение.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.themeController.theme;
    return ListenableBuilder(
      listenable: widget.themeController,
      builder: (context, _) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 110),
            children: [
              GlassPanel(
                theme: theme,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/void_logo.jpg',
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VOID',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2,
                              ),
                        ),
                        Text(
                          'амолед · material 3 · жидкое стекло',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionTitle('Оформление', theme: theme),
              GlassPanel(
                theme: theme,
                useBlur: false,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.palette_outlined),
                      title: const Text('Редактор темы'),
                      subtitle: Text(theme.name),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openEditor,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.auto_awesome),
                      title: const Text('Пресеты'),
                      subtitle: const Text('Быстрый выбор'),
                      onTap: () => _presets(context, theme),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionTitle('Аккаунт', theme: theme),
              GlassPanel(
                theme: theme,
                useBlur: false,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.key_outlined),
                      title: const Text('Ключи Telegram API'),
                      subtitle: const Text('Изменить API ID и hash'),
                      onTap: _editCredentials,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.redAccent),
                      title: const Text(
                        'Выйти из аккаунта',
                        style: TextStyle(color: Colors.redAccent),
                      ),
                      onTap: () => _logout(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionTitle('О приложении', theme: theme),
              GlassPanel(
                theme: theme,
                useBlur: false,
                padding: const EdgeInsets.all(16),
                child: const Text(
                  'VOID — независимый клиент на Flutter и официальном TDLib. '
                  'Не является продуктом Telegram. Данные хранятся локально на устройстве. '
                  'По умолчанию используются публичные ключи официального Android-клиента; '
                  'свои можно ввести в разделе «Ключи Telegram API».',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _presets(BuildContext context, VoidTheme current) async {
    await showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: kVoidPresets.length,
          itemBuilder: (context, i) {
            final preset = kVoidPresets[i];
            return ListTile(
              leading: CircleAvatar(backgroundColor: preset.accentColor),
              title: Text(preset.name),
              subtitle: Text(
                preset.brightness == VoidBrightness.dark ? 'тёмная' : 'светлая',
              ),
              trailing: preset.name == current.name
                  ? Icon(Icons.check, color: current.accentColor)
                  : null,
              onTap: () {
                widget.themeController.apply(preset);
                Navigator.pop(context);
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выйти?'),
        content: const Text('Локальная база сообщений останется на устройстве.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Выйти')),
        ],
      ),
    );
    if (ok == true) await widget.service.logout();
  }
}
