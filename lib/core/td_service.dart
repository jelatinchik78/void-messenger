import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tdlib/td_runtime.dart' as td;

import 'ui_models.dart';

/// Один клиент TDLib = один аккаунт. Держит авторизацию, список чатов
/// и историю открытого чата; UI подписывается через [Listenable].
class TdService extends ChangeNotifier {
  td.TdRuntime? _runtime;
  td.TdClient? _client;

  AuthPhase _phase = AuthPhase.booting;
  String _error = '';
  String _hint = '';
  String _qrLink = '';
  bool _busy = false;

  final Map<int, td.Chat> _chats = {};
  final Map<int, String> _userNames = {};
  List<UiChat> _uiChats = [];
  final Map<int, List<td.Message>> _history = {};
  int? _openChatId;

  AuthPhase get phase => _phase;
  String get error => _error;
  String get hint => _hint;
  String get qrLink => _qrLink;
  bool get busy => _busy;
  List<UiChat> get chats => List.unmodifiable(_uiChats);
  int? get openChatId => _openChatId;

  final Map<String, String> _credentials = {};
  String? get apiHash => _credentials['hash'];

  /// Создаёт клиента. Вызывается один раз после ввода/загрузки креденшелов.
  Future<void> init({required String apiId, required String apiHash}) async {
    if (_client != null) return;
    _credentials
      ..['id'] = apiId
      ..['hash'] = apiHash;
    _setPhase(AuthPhase.booting);
    try {
      _runtime = await td.TdRuntime.start(
        defaultTimeout: const Duration(seconds: 90),
      );
      final client = _runtime!.createClient();
      _client = client;

      client.updates.listen(_onUpdate, onError: (Object e) => _fail('$e'));
      client.authorizationStates.listen(
        _onAuthState,
        onError: (Object e) => _fail('$e'),
      );
    } catch (e) {
      _fail('TDLib: $e');
    }
  }

  // ---------------------------------------------------------------- auth ----

  void _setPhase(AuthPhase phase, {String? error, String? hint}) {
    _phase = phase;
    _error = error ?? '';
    if (hint != null) _hint = hint;
    notifyListeners();
  }

  void _fail(String message) {
    _error = message;
    _busy = false;
    notifyListeners();
  }

  Future<void> _onAuthState(td.AuthorizationState state) async {
    debugPrint('VOID auth: ${state.getConstructor()}');
    if (state is td.AuthorizationStateWaitTdlibParameters) {
      await _setTdlibParameters();
    } else if (state is td.AuthorizationStateWaitPhoneNumber) {
      _setPhase(AuthPhase.phone);
    } else if (state is td.AuthorizationStateWaitCode) {
      final info = state.codeInfo;
      final type = info.type;
      _setPhase(
        AuthPhase.code,
        hint: type.getConstructor().replaceFirst('AuthenticationCodeType', ''),
      );
    } else if (state is td.AuthorizationStateWaitPassword) {
      _setPhase(AuthPhase.password, hint: state.passwordHint);
    } else if (state is td.AuthorizationStateWaitRegistration) {
      _setPhase(AuthPhase.registration);
    } else if (state is td.AuthorizationStateWaitOtherDeviceConfirmation) {
      _qrLink = state.link;
      _setPhase(AuthPhase.qr);
    } else if (state is td.AuthorizationStateReady) {
      _setPhase(AuthPhase.ready);
      await loadChats();
    } else if (state is td.AuthorizationStateLoggingOut) {
      _setPhase(AuthPhase.booting);
    }
  }

  Future<void> _setTdlibParameters() async {
    final client = _client;
    if (client == null) return;
    try {
      final dir = await getApplicationSupportDirectory();
      final id = int.tryParse(_credentials['id'] ?? '') ?? 0;
      await client.invoke(
        td.SetTdlibParameters(
          useTestDc: false,
          databaseDirectory: '${dir.path}/void_td',
          filesDirectory: '${dir.path}/void_files',
          databaseEncryptionKey: '',
          useFileDatabase: true,
          useChatInfoDatabase: true,
          useMessageDatabase: true,
          useSecretChats: false,
          apiId: id,
          apiHash: _credentials['hash'] ?? '',
          systemLanguageCode: 'en',
          deviceModel: 'VOID',
          systemVersion: '',
          applicationVersion: '0.1.0',
        ),
      );
    } catch (e) {
      _fail('TdlibParameters: $e');
    }
  }

  Future<bool> submitPhone(String phone) async {
    return _run(() async {
      await _client!.invoke(
        td.SetAuthenticationPhoneNumber(phoneNumber: phone.trim()),
      );
    });
  }

  Future<bool> submitCode(String code) async {
    return _run(() async {
      await _client!.invoke(td.CheckAuthenticationCode(code: code.trim()));
    });
  }

  Future<bool> submitPassword(String password) async {
    return _run(() async {
      await _client!.invoke(td.CheckAuthenticationPassword(password: password));
    });
  }

  Future<bool> register(String first, String last) async {
    return _run(() async {
      await _client!.invoke(
        td.RegisterUser(
          firstName: first.trim(),
          lastName: last.trim(),
          disableNotification: false,
        ),
      );
    });
  }

  Future<bool> resendCode() async {
    return _run(() async {
      await _client!.invoke(const td.ResendAuthenticationCode());
    });
  }

  Future<void> logout() async {
    try {
      await _client?.invoke(const td.LogOut());
    } catch (_) {}
    _chats.clear();
    _uiChats = [];
    _history.clear();
    _openChatId = null;
    _setPhase(AuthPhase.phone);
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = '';
    notifyListeners();
    try {
      await action();
      _busy = false;
      notifyListeners();
      return true;
    } catch (e) {
      _fail(_prettyError(e));
      return false;
    }
  }

  String _prettyError(Object e) {
    if (e is TimeoutException) {
      return 'TDLib не смог связаться с Telegram. Проверьте интернет и VPN, '
          'затем попробуйте ещё раз.';
    }
    final raw = e.toString();
    if (raw.contains('API_ID_PUBLISHED_FLOOD')) {
      return 'Этот API ID публичный и заблокирован Telegram. '
          'Создайте свои ключи на my.telegram.org/apps и введите их в приложении.';
    }
    final s = raw;
    final m = RegExp(r'message:\s*([^\n}]+)').firstMatch(s);
    if (m != null) return m.group(1)!.trim();
    return s.replaceFirst(RegExp(r'^.*?: '), '').trim();
  }

  // --------------------------------------------------------------- chats ----

  Future<void> loadChats() async {
    final client = _client;
    if (client == null) return;
    try {
      final result = await client.invoke(
        const td.GetChats(chatList: td.ChatListMain(), limit: 150),
      );
      for (final id in result.chatIds) {
        await _refreshChat(id);
      }
      _publishChats();
    } catch (e) {
      _fail('Chats: $e');
    }
  }

  Future<void> _refreshChat(int id) async {
    final client = _client;
    if (client == null) return;
    try {
      final chat = await client.invoke(td.GetChat(chatId: id));
      _chats[id] = chat;
      final photo = chat.photo;
      final small = photo?.small;
      if (small != null && small.local.canBeDownloaded && small.local.path.isEmpty) {
        client.send(
          td.DownloadFile(
            fileId: small.id,
            priority: 2,
            offset: 0,
            limit: 0,
            synchronous: false,
          ),
        );
      }
    } catch (_) {}
  }

  void _publishChats() {
    final items = _chats.values.where((c) {
      return c.positions.any((p) => p.list is td.ChatListMain);
    }).map(_mapChat).toList();

    items.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      final ad = a.date?.millisecondsSinceEpoch ?? 0;
      final bd = b.date?.millisecondsSinceEpoch ?? 0;
      return bd.compareTo(ad);
    });
    _uiChats = items;
    notifyListeners();
  }

  UiChat _mapChat(td.Chat chat) {
    final position = chat.positions.firstWhere(
      (p) => p.list is td.ChatListMain,
      orElse: () => chat.positions.first,
    );
    final last = chat.lastMessage;
    final photoPath = chat.photo?.small.local.path;
    return UiChat(
      id: chat.id,
      title: chat.title,
      avatarPath: (photoPath != null && photoPath.isNotEmpty) ? photoPath : null,
      preview: last == null ? 'Нет сообщений' : _messagePreview(last.content),
      date: last == null ? null : DateTime.fromMillisecondsSinceEpoch(last.date * 1000),
      unreadCount: chat.unreadCount,
      pinned: position.isPinned,
      muted: chat.defaultDisableNotification,
      outgoing: last?.isOutgoing ?? false,
      colorSeed: chat.id.abs(),
    );
  }

  // ------------------------------------------------------------ messages ----

  Future<void> openChat(int chatId) async {
    _openChatId = chatId;
    notifyListeners();
    await loadHistory(chatId);
  }

  Future<void> loadHistory(int chatId, {int? fromMessageId}) async {
    final client = _client;
    if (client == null) return;
    try {
      final result = await client.invoke(
        td.GetChatHistory(
          chatId: chatId,
          fromMessageId: fromMessageId ?? 0,
          offset: 0,
          limit: 60,
          onlyLocal: false,
        ),
      );
      final messages = result.messages;
      final ids = <int>{};
      for (final m in messages) {
        final sender = m.senderId;
        if (sender is td.MessageSenderUser) ids.add(sender.userId);
      }
      await Future.wait(ids.where((id) => !_userNames.containsKey(id)).map(_loadUser));

      final mapped = messages.reversed.toList();
      final previous = _history[chatId] ?? <td.Message>[];
      _history[chatId] = [...previous, ...mapped];
      notifyListeners();
    } catch (e) {
      _fail('History: $e');
    }
  }

  Future<void> _loadUser(int userId) async {
    try {
      final user = await _client!.invoke(td.GetUser(userId: userId));
      _userNames[userId] = '${user.firstName} ${user.lastName}'.trim();
    } catch (_) {}
  }

  UiMessage _mapMessage(td.Message message) {
    final sender = message.senderId;
    String senderName = '';
    if (sender is td.MessageSenderUser) {
      senderName = _userNames[sender.userId] ?? '';
    }
    return UiMessage(
      id: message.id,
      chatId: message.chatId,
      text: _messagePreview(message.content),
      date: DateTime.fromMillisecondsSinceEpoch(message.date * 1000),
      outgoing: message.isOutgoing,
      senderName: senderName,
    );
  }

  List<UiMessage> messagesFor(int chatId) =>
      (_history[chatId] ?? const <td.Message>[]).map(_mapMessage).toList();

  Future<bool> sendText(int chatId, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    return _run(() async {
      await _client!.invoke(
        td.SendMessage(
          chatId: chatId,
          inputMessageContent: td.InputMessageText(
            text: td.FormattedText(text: trimmed, entities: const []),
            clearDraft: true,
          ),
        ),
      );
    });
  }

  /// Поиск по публичным юзернеймам (@username) и открытие чата.
  Future<int?> openByUsername(String username) async {
    final clean = username.trim().replaceAll('@', '');
    if (clean.isEmpty) return null;
    try {
      final chat = await _client!.invoke(td.SearchPublicChat(username: clean));
      await _client!.invoke(td.OpenChat(chatId: chat.id));
      await _refreshChat(chat.id);
      _publishChats();
      await openChat(chat.id);
      return chat.id;
    } catch (e) {
      _fail(_prettyError(e));
      return null;
    }
  }

  // -------------------------------------------------------------- updates ----

  void _onUpdate(td.TdObject update) {
    if (update is td.UpdateNewChat) {
      _chats[update.chat.id] = update.chat;
      _publishChats();
    } else if (update is td.UpdateChatTitle ||
        update is td.UpdateChatLastMessage ||
        update is td.UpdateChatReadInbox ||
        update is td.UpdateChatPosition ||
        update is td.UpdateChatPhoto) {
      // У TDLib-объектов нет copyWith — перезапрашиваем чат, дёшево и надёжно.
      final id = switch (update) {
        td.UpdateChatTitle() => update.chatId,
        td.UpdateChatLastMessage() => update.chatId,
        td.UpdateChatReadInbox() => update.chatId,
        td.UpdateChatPosition() => update.chatId,
        td.UpdateChatPhoto() => update.chatId,
        _ => 0,
      };
      if (id != 0) unawaited(_refreshChat(id).then((_) => _publishChats()));
    } else if (update is td.UpdateNewMessage) {
      final message = update.message;
      if (_openChatId == message.chatId) {
        final list = _history.putIfAbsent(message.chatId, () => <td.Message>[]);
        if (!list.any((m) => m.id == message.id)) {
          list.add(message);
          notifyListeners();
        }
      }
      unawaited(_refreshChat(message.chatId).then((_) => _publishChats()));
    } else if (update is td.UpdateMessageEdited) {
      _patchMessage(update.chatId, update.messageId);
    } else if (update is td.UpdateDeleteMessages) {
      final list = _history[update.chatId];
      if (list != null) {
        list.removeWhere((m) => update.messageIds.contains(m.id));
        notifyListeners();
      }
      unawaited(_refreshChat(update.chatId).then((_) => _publishChats()));
    }
  }

  Future<void> _patchMessage(int chatId, int messageId) async {
    try {
      final message = await _client!.invoke(td.GetMessage(chatId: chatId, messageId: messageId));
      final list = _history[chatId];
      final index = list?.indexWhere((m) => m.id == messageId) ?? -1;
      if (list != null && index >= 0) {
        list[index] = message;
        notifyListeners();
      }
    } catch (_) {}
  }

  String _messagePreview(td.MessageContent content) {
    if (content is td.MessageText) {
      final text = content.text.text.replaceAll('\n', ' ').trim();
      return text.isEmpty ? 'Сообщение' : text;
    }
    if (content is td.MessagePhoto) {
      final caption = content.caption.text.trim();
      return caption.isEmpty ? '📷 Фото' : '📷 $caption';
    }
    if (content is td.MessageVideo) {
      final caption = content.caption.text.trim();
      return caption.isEmpty ? '🎬 Видео' : '🎬 $caption';
    }
    if (content is td.MessageAnimation) return '🎞 GIF';
    if (content is td.MessageSticker) return '✨ Стикер';
    if (content is td.MessageDocument) {
      final name = content.document.fileName;
      return name.isEmpty ? '📎 Файл' : '📎 $name';
    }
    if (content is td.MessageVoiceNote) return '🎤 Голосовое сообщение';
    if (content is td.MessageLocation) return '📍 Геолокация';
    if (content is td.MessagePoll) return '📊 Опрос';
    if (content is td.MessageChatJoinByLink) return 'войшёл по ссылке';
    if (content is td.MessageChatAddMembers) return 'добавил участников';
    if (content is td.MessageChatDeleteMember) return 'удалил участника';
    final name = content.getConstructor().replaceFirst('Message', '');
    return name.isEmpty ? 'Сообщение' : '• $name';
  }

  @override
  void dispose() {
    unawaited(_runtime?.close());
    super.dispose();
  }
}
