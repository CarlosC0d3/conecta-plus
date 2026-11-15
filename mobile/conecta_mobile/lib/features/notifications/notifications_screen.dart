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
          const SnackBar(content: Text('Todas as notificações foram marcadas como lidas.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao atualizar notificações.')),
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
        title: const Text('Notificações'),
        actions: [
          IconButton(
            tooltip: 'Marcar todas como lidas',
            icon: const Icon(Icons.done_all_rounded),
            onPressed: _markAllRead,
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _notificationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Erro ao carregar notificações.'),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _load, child: const Text('Tentar novamente')),
                ],
              ),
            );
          }

          final list = snapshot.data ?? const [];
          if (list.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_none_rounded, size: 54, color: MobileColors.muted),
                    SizedBox(height: 12),
                    Text(
                      'Nenhuma notificação',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Você será avisado sobre novas solicitações, mensagens e aceites.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: MobileColors.muted),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _load(),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) {
                final item = list[i];
                final isRead = item['read'] == true || item['readAt'] != null;
                final type = item['type']?.toString();
                final message = item['message']?.toString() ?? '';

                return Card(
                  elevation: 0,
                  color: isRead ? Colors.white : MobileColors.mint.withAlpha(50),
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
                        color: MobileColors.ink,
                      ),
                    ),
                    trailing: !isRead
                        ? IconButton(
                            tooltip: 'Marcar como lida',
                            icon: const Icon(Icons.check_circle_outline_rounded, color: MobileColors.teal),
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
