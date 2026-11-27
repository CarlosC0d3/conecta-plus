import 'package:flutter/material.dart';
import '../../core/theme/mobile_theme.dart';
import '../../data/api_client.dart';

class ChatsTab extends StatefulWidget {
  const ChatsTab({
    super.key,
    required this.api,
    required this.onOpenChat,
    required this.active,
  });

  final ApiClient api;
  final ValueChanged<Map<String, dynamic>> onOpenChat;
  final bool active;

  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  Future<List<Map<String, dynamic>>> _conversationsFuture = Future.value([]);

  @override
  void initState() {
    super.initState();
    if (widget.active) _load();
  }

  @override
  void didUpdateWidget(covariant ChatsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active) _load();
  }

  void _load() {
    if (!mounted) return;
    setState(() {
      _conversationsFuture = widget.api.connections();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _conversationsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Não foi possível carregar as conversas.'),
                SizedBox(height: 12),
                FilledButton(onPressed: _load, child: Text('Tentar novamente')),
              ],
            ),
          );
        }

        final all = snapshot.data ?? [];
        final accepted = all.where((c) => c['status'] == 'ACCEPTED').toList();

        if (accepted.isEmpty) {
          return RefreshIndicator(
            onRefresh: () async => _load(),
            child: ListView(
              padding: EdgeInsets.all(24),
              children: [
                SizedBox(height: 80),
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded, size: 54, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      SizedBox(height: 14),
                      Text(
                        'Nenhuma conversa ainda',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Assim que você ou outro usuário aceitarem uma solicitação de conexão, a conversa aparecerá aqui para começarem a trocar saberes.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _load(),
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            itemCount: accepted.length,
            separatorBuilder: (_, _) => SizedBox(height: 8),
            itemBuilder: (ctx, i) {
              final item = accepted[i];
              final name = item['otherName'] ?? item['user']?['fullName'] ?? 'Pessoa';
              final lastMsg = item['lastMessage']?.toString() ?? 'Toque para iniciar a conversa';
              final unread = (item['unreadCount'] as num?)?.toInt() ?? 0;

              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Theme.of(context).colorScheme.outline),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
                    ),
                  ),
                  title: Text(
                    name,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  subtitle: Text(
                    lastMsg,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: unread > 0 ? MobileColors.ink : MobileColors.muted,
                      fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                  trailing: unread > 0
                      ? Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: MobileColors.orange,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$unread',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        )
                      : Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  onTap: () => widget.onOpenChat(item),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
