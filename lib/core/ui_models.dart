import 'dart:convert';

/// Легковесные UI-модели: слой приложения не зависит от типов TDLib.
class UiChat {
  final int id;
  final String title;
  final String? avatarPath;
  final String preview;
  final DateTime? date;
  final int unreadCount;
  final bool pinned;
  final bool muted;
  final bool outgoing;
  final int colorSeed;

  const UiChat({
    required this.id,
    required this.title,
    this.avatarPath,
    required this.preview,
    this.date,
    this.unreadCount = 0,
    this.pinned = false,
    this.muted = false,
    this.outgoing = false,
    this.colorSeed = 0x7C6BFF,
  });
}

class UiMessage {
  final int id;
  final int chatId;
  final String text;
  final DateTime date;
  final bool outgoing;
  final String senderName;
  final int status; // 0 = sent, 1 = pending, 2 = failed

  const UiMessage({
    required this.id,
    required this.chatId,
    required this.text,
    required this.date,
    required this.outgoing,
    this.senderName = '',
    this.status = 0,
  });
}

enum AuthPhase {
  booting,
  credentials,
  phone,
  code,
  password,
  registration,
  qr,
  ready,
}

String encodeThemeJson(Map<String, dynamic> json) => jsonEncode(json);
