import 'package:material_ui/material_ui.dart';

import '../core/td_service.dart';
import '../core/ui_models.dart';
import '../theme/glass.dart';
import '../theme/void_theme.dart';

/// Единый экран авторизации для всех состояний TDLib.
class AuthScreen extends StatefulWidget {
  final TdService service;
  final VoidTheme theme;

  const AuthScreen({super.key, required this.service, required this.theme});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _password.dispose();
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final theme = widget.theme;

    return Scaffold(
      body: VoidBackdrop(
        theme: theme,
        child: SafeArea(
          child: ListenableBuilder(
            listenable: service,
            builder: (context, _) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: GlassPanel(
                    theme: theme,
                    padding: const EdgeInsets.all(28),
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _logo(context),
                        const SizedBox(height: 28),
                        _body(context, service),
                        if (service.error.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          GlassPanel(
                            theme: theme,
                            radius: 14,
                            padding: const EdgeInsets.all(12),
                            useBlur: false,
                            tint: Theme.of(context).colorScheme.error,
                            opacity: 0.14,
                            child: Text(
                              service.error,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _logo(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.theme.accentColor.withValues(alpha: 0.28),
                blurRadius: 34,
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/void_logo.jpg',
              fit: BoxFit.cover,
              width: 84,
              height: 84,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'VOID',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 8,
              ),
        ),
      ],
    );
  }

  Widget _body(BuildContext context, TdService service) {
    switch (service.phase) {
      case AuthPhase.booting:
        return const Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Подключение к TDLib…'),
          ],
        );
      case AuthPhase.phone:
        return _form(
          context,
          title: 'Введите номер телефона',
          hint: '+7 900 000-00-00',
          controller: _phone,
          keyboard: TextInputType.phone,
          button: 'Получить код',
          onSubmit: () => service.submitPhone(_phone.text),
        );
      case AuthPhase.code:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Код подтверждения',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              service.hint.isEmpty
                  ? 'Введите код, присланный Telegram'
                  : 'Код доставлен: ${service.hint}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            _form(
              context,
              title: '',
              hint: '00000',
              controller: _code,
              keyboard: TextInputType.number,
              button: 'Войти',
              onSubmit: () => service.submitCode(_code.text),
            ),
            TextButton(
              onPressed: () => service.resendCode(),
              child: const Text('Отправить код ещё раз'),
            ),
          ],
        );
      case AuthPhase.password:
        return _form(
          context,
          title: 'Пароль двухфакторной защиты',
          hint: service.hint.isEmpty ? 'Пароль' : service.hint,
          controller: _password,
          obscure: true,
          button: 'Войти',
          onSubmit: () => service.submitPassword(_password.text),
        );
      case AuthPhase.registration:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Регистрация', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(controller: _first, decoration: const InputDecoration(labelText: 'Имя')),
            const SizedBox(height: 12),
            TextField(controller: _last, decoration: const InputDecoration(labelText: 'Фамилия')),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => service.register(_first.text, _last.text),
              child: const Text('Создать аккаунт'),
            ),
          ],
        );
      case AuthPhase.qr:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Подтвердите вход', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            const Text('Отсканируйте QR-код другим устройством, где вы уже вошли в Telegram.'),
            const SizedBox(height: 16),
            SelectableText(
              service.qrLink,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
        );
      case AuthPhase.ready:
        return const CircularProgressIndicator();
      case AuthPhase.credentials:
        return const SizedBox.shrink();
    }
  }

  Widget _form(
    BuildContext context, {
    required String title,
    required String hint,
    required TextEditingController controller,
    required String button,
    required Future<bool> Function() onSubmit,
    TextInputType keyboard = TextInputType.text,
    bool obscure = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title.isNotEmpty)
          Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (title.isNotEmpty) const SizedBox(height: 16),
        TextField(
          controller: controller,
          keyboardType: keyboard,
          obscureText: obscure,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (_) => onSubmit(),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: serviceBusy(context) ? null : () => onSubmit(),
          child: serviceBusy(context)
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(button),
        ),
      ],
    );
  }

  bool serviceBusy(BuildContext context) => widget.service.busy;
}
