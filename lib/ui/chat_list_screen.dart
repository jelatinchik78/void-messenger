import 'package:material_ui/material_ui.dart';

import '../core/td_service.dart';
import '../core/ui_models.dart';
import '../theme/glass.dart';
import '../theme/void_theme.dart';
import 'chat_screen.dart';
import 'widgets.dart';

/// Главный экран: список чатов, поиск и нижняя навигация.
class ChatListScreen extends StatefulWidget {
  final TdService service;
  final VoidTheme theme;
  final VoidIndex index;
  final ValueChanged<VoidIndex> onIndexChanged;
  final Widget settings;

  const ChatListScreen({
    super.key,
    required this.service,
    required this.theme,
    required this.index,
    required this.onIndexChanged,
    required this.settings,
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

enum VoidIndex { chats, settings }

class _ChatListScreenState extends State<ChatListScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final body = widget.index == VoidIndex.chats ? _chatList(context) : widget.settings;

    return Scaffold(
      body: VoidBackdrop(
        theme: theme,
        child: Column(
          children: [
            Expanded(child: body),
            GlassPanel(
              theme: theme,
              radius: 0,
              opacity: theme.glassOpacity * 0.9,
              showBorder: false,
              child: NavigationBar(
                selectedIndex: widget.index.index,
                onDestinationSelected: (i) => widget.onIndexChanged(VoidIndex.values[i]),
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Чаты'),
                  NavigationDestination(icon: Icon(Icons.tune_outlined), selectedIcon: Icon(Icons.tune), label: 'Настройки'),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: widget.index == VoidIndex.chats
          ? FloatingActionButton(
              onPressed: _newChat,
              child: const Icon(Icons.edit_outlined),
            )
          : null,
    );
  }

  Widget _chatList(BuildContext context) {
    final theme = widget.theme;
    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final chats = widget.service.chats.where((chat) {
          if (_query.isEmpty) return true;
          return chat.title.toLowerCase().contains(_query.toLowerCase()) ||
              chat.preview.toLowerCase().contains(_query.toLowerCase());
        }).toList();

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: GlassPanel(
                    theme: theme,
                    radius: theme.radius.clamp(14, 28),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: TextField(
                      controller: _search,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      onSubmitted: (v) {
                        if (v.trim().startsWith('@')) _openUsername(v.trim());
                      },
                      decoration: const InputDecoration(
                        hintText: 'Поиск или @username',
                        prefixIcon: Icon(Icons.search),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ЧАТЫ',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            letterSpacing: 1.4,
                            color: theme.accentColor,
                          ),
                    ),
                    GlassChip(
                      theme: theme,
                      child: Text('${chats.length}'),
                    ),
                  ],
                ),
              ),
            ),
            if (chats.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.forum_outlined,
                        size: 54,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _query.isEmpty ? 'Загрузка чатов…' : 'Ничего не найдено',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
                sliver: SliverList.builder(
                  itemCount: chats.length,
                  itemBuilder: (context, i) => _chatTile(chats[i]),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _chatTile(UiChat chat) {
    final theme = widget.theme;
    final time = chat.date == null
        ? ''
        : '${chat.date!.hour.toString().padLeft(2, '0')}:${chat.date!.minute.toString().padLeft(2, '0')}';
    return GlassPanel(
      theme: theme,
      useBlur: false,
      radius: theme.radius.clamp(14, 24),
      opacity: theme.glassOpacity * 0.75,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: VoidAvatar(chat: chat),
        title: Row(
          children: [
            Expanded(
              child: Text(
                chat.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: chat.unreadCount > 0 ? FontWeight.w700 : FontWeight.w600),
              ),
            ),
            if (chat.pinned)
              Icon(Icons.push_pin, size: 13, color: theme.accentColor),
            const SizedBox(width: 4),
            Text(time, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        subtitle: Row(
          children: [
            if (chat.outgoing)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(Icons.done_all, size: 14, color: theme.accentColor),
              ),
            Expanded(
              child: Text(
                chat.preview,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (chat.unreadCount > 0)
              GlassChip(
                theme: theme,
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                child: Text(
                  '${chat.unreadCount}',
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.accentColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              service: widget.service,
              theme: theme,
              chat: chat,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _newChat() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новый чат'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '@username',
            prefixText: '@',
          ),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Открыть'),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      await _openUsername(result);
    }
  }

  Future<void> _openUsername(String username) async {
    await widget.service.openByUsername(username);
  }
}
