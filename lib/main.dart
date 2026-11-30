import 'package:material_ui/material_ui.dart';

import 'core/app_credentials.dart';
import 'core/prefs.dart';
import 'core/td_service.dart';
import 'core/ui_models.dart';
import 'theme/void_theme.dart';
import 'ui/auth_screen.dart';
import 'ui/chat_list_screen.dart';
import 'ui/credentials_screen.dart';
import 'ui/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeController = VoidThemeController();
  await themeController.load();

  final apiId = await Prefs.getString(PrefsKeys.apiId);
  final apiHash = await Prefs.getString(PrefsKeys.apiHash);

  // Позволяет передать ключи при сборке без экрана ввода:
  // flutter run --dart-define=API_ID=… --dart-define=API_HASH=…
  final envId = const String.fromEnvironment('API_ID');
  final envHash = const String.fromEnvironment('API_HASH');
  var resolvedId = (apiId?.isNotEmpty ?? false) ? apiId! : (envId.isNotEmpty ? envId : null);
  var resolvedHash = (apiHash?.isNotEmpty ?? false) ? apiHash! : (envHash.isNotEmpty ? envHash : null);

  // Если своих ключей нет — используем публичные ключи официального
  // Android-клиента, чтобы приложение работало сразу после установки.
  if (resolvedId == null || resolvedHash == null) {
    resolvedId ??= fallbackApiId.toString();
    resolvedHash ??= fallbackApiHash;
  }

  runApp(
    VoidApp(
      themeController: themeController,
      initialApiId: resolvedId,
      initialApiHash: resolvedHash,
    ),
  );
}

class VoidApp extends StatefulWidget {
  final VoidThemeController themeController;
  final String? initialApiId;
  final String? initialApiHash;

  const VoidApp({
    super.key,
    required this.themeController,
    this.initialApiId,
    this.initialApiHash,
  });

  @override
  State<VoidApp> createState() => _VoidAppState();
}

class _VoidAppState extends State<VoidApp> {
  late final TdService _service;
  late String? _apiId;
  late String? _apiHash;
  bool _credentialsReady = false;

  @override
  void initState() {
    super.initState();
    _apiId = widget.initialApiId;
    _apiHash = widget.initialApiHash;
    _service = TdService();
    _credentialsReady = _apiId != null && _apiHash != null;
    if (_credentialsReady) _connect();
  }

  Future<void> _connect() async {
    await _service.init(apiId: _apiId!, apiHash: _apiHash!);
  }

  Future<void> _saveCredentials(String id, String hash) async {
    await Prefs.setString(PrefsKeys.apiId, id);
    await Prefs.setString(PrefsKeys.apiHash, hash);
    setState(() {
      _apiId = id;
      _apiHash = hash;
      _credentialsReady = true;
    });
    await _connect();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.themeController,
      builder: (context, _) {
        final theme = widget.themeController.theme;
        return MaterialApp(
          title: 'VOID',
          debugShowCheckedModeBanner: false,
          themeMode: theme.materialThemeMode,
          theme: theme.toMaterial(Brightness.light),
          darkTheme: theme.toMaterial(Brightness.dark),
          builder: (context, child) {
            final scaled = MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(theme.fontScale),
            );
            return MediaQuery(data: scaled, child: child ?? const SizedBox.shrink());
          },
          home: _home(theme),
        );
      },
    );
  }

  Widget _home(VoidTheme theme) {
    if (!_credentialsReady) {
      return CredentialsScreen(
        theme: theme,
        initialId: _apiId,
        initialHash: _apiHash,
        onSave: _saveCredentials,
      );
    }

    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        if (_service.phase == AuthPhase.ready) {
          return MainShell(
            service: _service,
            themeController: widget.themeController,
            onCredentialsChanged: (id, hash) async {
              await Prefs.setString(PrefsKeys.apiId, id);
              await Prefs.setString(PrefsKeys.apiHash, hash);
              setState(() {
                _apiId = id;
                _apiHash = hash;
              });
            },
          );
        }
        return AuthScreen(service: _service, theme: theme);
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final TdService service;
  final VoidThemeController themeController;
  final Future<void> Function(String apiId, String apiHash) onCredentialsChanged;

  const MainShell({
    super.key,
    required this.service,
    required this.themeController,
    required this.onCredentialsChanged,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  VoidIndex _index = VoidIndex.chats;

  @override
  Widget build(BuildContext context) {
    return ChatListScreen(
      service: widget.service,
      theme: widget.themeController.theme,
      index: _index,
      onIndexChanged: (index) => setState(() => _index = index),
      settings: SettingsScreen(
        service: widget.service,
        themeController: widget.themeController,
        onCredentialsChanged: widget.onCredentialsChanged,
      ),
    );
  }
}
