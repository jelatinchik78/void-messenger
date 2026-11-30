import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/glass.dart';
import '../theme/void_theme.dart';

/// Первый запуск: просит API ID / API hash из https://my.telegram.org/apps
class CredentialsScreen extends StatefulWidget {
  final VoidTheme theme;
  final String? initialId;
  final String? initialHash;
  final Future<void> Function(String apiId, String apiHash) onSave;

  const CredentialsScreen({
    super.key,
    required this.theme,
    this.initialId,
    this.initialHash,
    required this.onSave,
  });

  @override
  State<CredentialsScreen> createState() => _CredentialsScreenState();
}

class _CredentialsScreenState extends State<CredentialsScreen> {
  final _id = TextEditingController();
  final _hash = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _id.text = widget.initialId ?? '';
    _hash.text = widget.initialHash ?? '';
  }

  Future<void> _submit() async {
    final id = _id.text.trim();
    final hash = _hash.text.trim();
    if (int.tryParse(id) == null) {
      setState(() => _error = 'API ID должен быть числом');
      return;
    }
    if (hash.length < 20) {
      setState(() => _error = 'API hash выглядит слишком коротким');
      return;
    }
    setState(() => _error = null);
    await widget.onSave(id, hash);
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    return Scaffold(
      body: VoidBackdrop(
        theme: theme,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: GlassPanel(
                theme: theme,
                padding: const EdgeInsets.all(28),
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'VOID',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 6,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ключи Telegram API',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Для входа через TDLib нужны свои ключи. Telegram блокирует '
                      'публичные ключи из интернета (ошибка API_ID_PUBLISHED_FLOOD), '
                      'поэтому создайте приложение на my.telegram.org/apps.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Если сайт пишет «Too many attempts»: подождите 2–24 часа, '
                      'зайдите через мобильный интернет без VPN (IP должен '
                      'совпадать со страной номера), откройте сайт в '
                      'incognito и не нажимайте «Create application» повторно.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 18),
                    TextButton.icon(
                      onPressed: () => launchUrl(
                        Uri.parse('https://my.telegram.org/apps'),
                        mode: LaunchMode.externalApplication,
                      ),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Открыть my.telegram.org'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _id,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'API ID'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _hash,
                      autocorrect: false,
                      decoration: const InputDecoration(labelText: 'API hash'),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ],
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _submit,
                      child: const Text('Продолжить'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
