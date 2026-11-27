import 'package:flutter/material.dart';
import '../../core/theme/mobile_theme.dart';
import '../../data/api_client.dart';

class ConnectionsTab extends StatefulWidget {
  const ConnectionsTab({
    super.key,
    required this.api,
    required this.onOpenChat,
    required this.active,
  });

  final ApiClient api;
  final ValueChanged<Map<String, dynamic>> onOpenChat;
  final bool active;

  @override
  State<ConnectionsTab> createState() => _ConnectionsTabState();
}

class _ConnectionsTabState extends State<ConnectionsTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Future<List<Map<String, dynamic>>> _connectionsFuture = Future.value([]);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    if (widget.active) _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ConnectionsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active) _load();
  }

  void _load() {
    if (!mounted) return;
    setState(() {
      _connectionsFuture = widget.api.connections();
    });
  }

  Future<void> _respond(String id, String status) async {
    try {
      await widget.api.respondToConnection(id, status);
      _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(status == 'ACCEPTED' ? 'Conexão aceita! Já podem conversar.' : 'Solicitação recusada.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao responder à solicitação.')),
        );
      }
    }
  }

  Future<void> _showReviewDialog(Map<String, dynamic> connection) async {
    int rating = 0;
    final commentController = TextEditingController();
    bool busy = false;
    final otherName = connection['otherName'] ?? connection['user']?['fullName'] ?? 'esta conexão';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Avaliar troca com $otherName'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quanto essa troca ajudou você? Escolha de 1 (pouco útil) a 5 (muito útil).'),
              SizedBox(height: 12),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(5, (index) {
                    final starIndex = index + 1;
                    return IconButton(
                      icon: Icon(
                        starIndex <= rating ? Icons.star_rounded : Icons.star_border_rounded,
                        color: MobileColors.orange,
                        size: 32,
                      ),
                      onPressed: () => setDialogState(() => rating = starIndex),
                    );
                  }),
                ),
              ),
              SizedBox(height: 8),
              TextField(
                controller: commentController,
                maxLines: 2,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: 'Escreva um comentário sobre o aprendizado...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(ctx),
              child: Text('Cancelar'),
            ),
            FilledButton(
              onPressed: busy || rating < 1
                  ? null
                  : () async {
                      setDialogState(() => busy = true);
                      try {
                        await widget.api.review(
                          connectionId: connection['id'].toString(),
                          rating: rating,
                          comment: commentController.text.trim(),
                        );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Avaliação enviada com sucesso!')),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => busy = false);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Não foi possível registrar a avaliação.')),
                          );
                        }
                      }
                    },
              child: busy
                  ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    commentController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            labelColor: MobileColors.teal,
            unselectedLabelColor: MobileColors.muted,
            indicatorColor: MobileColors.teal,
            tabs: [
              Tab(text: 'Conectados'),
              Tab(text: 'Recebidas'),
              Tab(text: 'Enviadas'),
              Tab(text: 'Histórico'),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _connectionsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Não foi possível carregar as conexões.'),
                      SizedBox(height: 10),
                      FilledButton(onPressed: _load, child: Text('Tentar novamente')),
                    ],
                  ),
                );
              }

              final all = snapshot.data ?? [];
              final accepted = all.where((c) => c['status'] == 'ACCEPTED').toList();
              final received = all.where((c) => c['status'] == 'PENDING' && c['incoming'] == true).toList();
              final sent = all.where((c) => c['status'] == 'PENDING' && c['incoming'] != true).toList();

              return TabBarView(
                controller: _tabController,
                children: [
                  _buildAcceptedList(accepted),
                  _buildReceivedList(received),
                  _buildSentList(sent),
                  _buildHistoryTab(),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAcceptedList(List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => _load(),
        child: ListView(
          padding: EdgeInsets.all(24),
          children: [
            SizedBox(height: 60),
            Center(
              child: Column(
                children: [
                  Icon(Icons.people_outline_rounded, size: 54, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  SizedBox(height: 12),
                  Text(
                    'Nenhuma conexão ativa',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Explore perfis ou veja as recomendações para começar a compartilhar saberes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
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
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final c = items[i];
          final name = c['otherName'] ?? c['user']?['fullName'] ?? 'Pessoa Conectada';
          final city = c['otherCity'] ?? c['user']?['city'] ?? 'Sergipe';

          return Card(
            margin: EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Theme.of(context).colorScheme.outline),
            ),
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            SizedBox(height: 2),
                            Text(city, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Avaliar troca',
                        onPressed: () => _showReviewDialog(c),
                        icon: Icon(Icons.star_rounded, color: MobileColors.orange),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => widget.onOpenChat(c),
                    icon: Icon(Icons.chat_bubble_outline_rounded, size: 18),
                    label: Text('Abrir Conversa'),
                    style: FilledButton.styleFrom(
                      minimumSize: Size.fromHeight(44),
                      backgroundColor: MobileColors.teal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReceivedList(List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_outlined, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
              SizedBox(height: 12),
              Text(
                'Nenhuma solicitação recebida',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              SizedBox(height: 4),
              Text(
                'Quando alguém quiser se conectar com você, o pedido aparecerá aqui.',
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
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final c = items[i];
          final name = c['otherName'] ?? c['fromUser']?['fullName'] ?? 'Pessoa';
          final message = c['message']?.toString() ?? '';

          return Card(
            margin: EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Theme.of(context).colorScheme.outline),
            ),
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '$name enviou uma solicitação',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  if (message.isNotEmpty) ...[
                    SizedBox(height: 10),
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: MobileColors.paper,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('"$message"', style: TextStyle(fontStyle: FontStyle.italic, fontSize: 13)),
                    ),
                  ],
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _respond(c['id'].toString(), 'REJECTED'),
                          child: Text('Recusar'),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _respond(c['id'].toString(), 'ACCEPTED'),
                          style: FilledButton.styleFrom(backgroundColor: MobileColors.teal),
                          child: Text('Aceitar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSentList(List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.send_outlined, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
              SizedBox(height: 12),
              Text(
                'Nenhuma solicitação enviada pendente',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _load(),
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final c = items[i];
          final name = c['otherName'] ?? c['user']?['fullName'] ?? 'Pessoa';

          return Card(
            margin: EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Theme.of(context).colorScheme.outline),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                ),
              ),
              title: Text(name, style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Aguardando resposta do usuário', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              trailing: Icon(Icons.hourglass_top_rounded, color: MobileColors.orange, size: 20),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: widget.api.interactionHistory(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: ListView(
              padding: EdgeInsets.all(24),
              children: [
                SizedBox(height: 40),
                Icon(Icons.history_rounded, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
                SizedBox(height: 12),
                Text(
                  'Nenhum histórico registrado ainda.\nConecte-se com novos membros para construir sua jornada!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 16),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final title = item['title']?.toString() ?? 'Interação';
              final desc = item['description']?.toString() ?? '';
              final date = item['formattedDate']?.toString() ?? '';
              final type = item['type']?.toString() ?? '';
              final isAccepted = type == 'CONNECTION_ACCEPTED';

              return Card(
                margin: EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Theme.of(context).colorScheme.outline),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: isAccepted ? MobileColors.mint : MobileColors.line.withAlpha(80),
                        child: Icon(
                          isAccepted ? Icons.handshake_rounded : Icons.history_edu_rounded,
                          color: isAccepted ? MobileColors.deepTeal : MobileColors.teal,
                          size: 22,
                        ),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            SizedBox(height: 4),
                            Text(
                              desc,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14),
                            ),
                            if (date.isNotEmpty) ...[
                              SizedBox(height: 6),
                              Text(
                                'Data: $date',
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
