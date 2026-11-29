import 'package:material_ui/material_ui.dart';

import '../core/td_service.dart';
import '../core/ui_models.dart';
import '../theme/glass.dart';
import '../theme/void_theme.dart';
import 'widgets.dart';

/// Диалог: живая история сообщений и отправка текста через TDLib.
class ChatScreen extends StatefulWidget {
  final TdService service;
  final VoidTheme theme;
  final UiChat chat;

  const ChatScreen({
    super.key,
    required this.service,
    required this.theme,
    required this.chat,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _opened = widget.service.openChatId == widget.chat.id;
    if (!_opened) {
      widget.service.openChat(widget.chat.id);
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    await widget.service.sendText(widget.chat.id, text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    return Scaffold(
      body: VoidBackdrop(
        theme: theme,
        child: ListenableBuilder(
          listenable: widget.service,
          builder: (context, _) {
            final messages = widget.service.messagesFor(widget.chat.id);
            if (messages.isNotEmpty) _scrollToBottom();
            return Column(
              children: [
                _appBar(context),
                Expanded(
                  child: messages.isEmpty
                      ? Center(
                          child: Text(
                            'Сообщений пока нет',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                          itemCount: messages.length,
                          itemBuilder: (context, i) => _bubble(messages[i], i, messages),
                        ),
                ),
                _composer(context),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _appBar(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: GlassPanel(
        theme: widget.theme,
        radius: 0,
        opacity: widget.theme.glassOpacity * 0.85,
        showBorder: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 4),
              VoidAvatar(chat: widget.chat, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.chat.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'online',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: widget.theme.accentColor,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bubble(UiMessage message, int index, List<UiMessage> all) {
    final theme = widget.theme;
    final time = '${message.date.hour.toString().padLeft(2, '0')}:${message.date.minute.toString().padLeft(2, '0')}';
    final isOut = message.outgoing;
    final showDay = index == 0 ||
        all[index - 1].date.day != message.date.day ||
        all[index - 1].date.month != message.date.month;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDay)
          Center(
            child: GlassChip(
              theme: theme,
              child: Text(
                _dayLabel(message.date),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        if (showDay) const SizedBox(height: 12),
        Align(
          alignment: isOut ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
            child: GlassPanel(
              theme: theme,
              radius: theme.radius.clamp(14, 26),
              opacity: theme.glassBubbles ? theme.glassOpacity * 1.25 : theme.glassOpacity * 2.2,
              useBlur: theme.glassBubbles,
              tint: isOut ? theme.accentColor : null,
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!isOut && message.senderName.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        message.senderName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: theme.accentColor,
                        ),
                      ),
                    ),
                  Text(message.text),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(time, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10)),
                      if (isOut)
                        Icon(Icons.done_all, size: 13, color: theme.accentColor),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _dayLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return 'Сегодня';
    if (d == today.subtract(const Duration(days: 1))) return 'Вчера';
    return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  Widget _composer(BuildContext context) {
    final theme = widget.theme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: GlassPanel(
          theme: theme,
          radius: theme.radius.clamp(18, 30),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () {},
              ),
              Expanded(
                child: TextField(
                  controller: _input,
                  maxLines: 4,
                  minLines: 1,
                  decoration: const InputDecoration(
                    hintText: 'Сообщение…',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              IconButton(
                icon: Icon(Icons.send_rounded, color: theme.accentColor),
                onPressed: _send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
