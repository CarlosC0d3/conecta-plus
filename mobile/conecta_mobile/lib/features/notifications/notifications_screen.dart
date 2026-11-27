import 'package:flutter/material.dart';
import '../../core/theme/mobile_theme.dart';
import '../../data/api_client.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<Map<String, dynamic>>> _notificationsFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _notificationsFuture = widget.api.notifications();
    });
  }

  Future<void> _markRead(String id) async {
    try {
      await widget.api.markNotificationRead(id);
      _load();
    } catch (_) {}
  }

  Future<void> _markAllRead() async {
    try {
      await widget.api.markAllNotificationsRead();
      _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Todas as notificações foram marcadas como lidas.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao atualizar notificações.')),
        );
      }
    }
  }

  IconData _iconForType(String? type) {
    return switch (type) {
      'CONNECTION_REQUEST' => Icons.person_add_alt_1_rounded,
      'CONNECTION_ACCEPTED' => Icons.handshake_rounded,
      'NEW_MESSAGE' => Icons.chat_bubble_outline_rounded,
      _ => Icons.notifications_none_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notificações'),
        actions: [
          IconButton(
            tooltip: 'Marcar todas como lidas',
            icon: Icon(Icons.done_all_rounded),
            onPressed: _markAllRead,
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _notificationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Erro ao carregar notificações.'),
                  SizedBox(height: 12),
                  FilledButton(onPressed: _load, child: Text('Tentar novamente')),
                ],
              ),
            );
          }

          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_none_rounded, size: 54, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    SizedBox(height: 12),
                    Text(
                      'Nenhuma notificação',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Você será avisado sobre novas solicitações, mensagens e aceites.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _load(),
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: list.length,
              separatorBuilder: (_, _) => SizedBox(height: 8),
              itemBuilder: (ctx, i) {
                final item = list[i];
                final isRead = item['read'] == true || item['readAt'] != null;
                final type = item['type']?.toString();
                final message = item['message']?.toString() ?? '';

                return Card(
                  elevation: 0,
                  color: isRead ? Theme.of(context).colorScheme.surface : Theme.of(context).colorScheme.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isRead ? MobileColors.line : MobileColors.teal.withAlpha(80),
                      width: isRead ? 1 : 1.5,
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isRead ? MobileColors.mint : MobileColors.teal,
                      child: Icon(
                        _iconForType(type),
                        color: isRead ? MobileColors.teal : Colors.white,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      message,
                      style: TextStyle(
                        fontWeight: isRead ? FontWeight.normal : FontWeight.w700,
                        fontSize: 15,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    trailing: !isRead
                        ? IconButton(
                            tooltip: 'Marcar como lida',
                            icon: Icon(Icons.check_circle_outline_rounded, color: Theme.of(context).colorScheme.primary),
                            onPressed: () => _markRead(item['id'].toString()),
                          )
                        : null,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
