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
  Future<List<Map<String, dynamic>>> _connectionsFuture = Future.value(const []);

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
          const SnackBar(content: Text('Erro ao responder à solicitação.')),
        );
      }
    }
  }

  Future<void> _showReviewDialog(Map<String, dynamic> connection) async {
    int rating = 5;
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
              const Text('Como foi o compartilhamento de saberes?'),
              const SizedBox(height: 12),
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
              const SizedBox(height: 8),
              TextField(
                controller: commentController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Escreva um comentário sobre o aprendizado...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: busy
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
                            const SnackBar(content: Text('Avaliação enviada com sucesso!')),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => busy = false);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Não foi possível registrar a avaliação.')),
                          );
                        }
                      }
                    },
              child: busy
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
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
            tabs: const [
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
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Não foi possível carregar as conexões.'),
                      const SizedBox(height: 10),
                      FilledButton(onPressed: _load, child: const Text('Tentar novamente')),
                    ],
                  ),
                );
              }

              final all = snapshot.data ?? const [];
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
          padding: const EdgeInsets.all(24),
          children: const [
            SizedBox(height: 60),
            Center(
              child: Column(
                children: [
                  Icon(Icons.people_outline_rounded, size: 54, color: MobileColors.muted),
                  SizedBox(height: 12),
                  Text(
                    'Nenhuma conexão ativa',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MobileColors.ink),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Explore perfis ou veja as recomendações para começar a compartilhar saberes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: MobileColors.muted),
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
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final c = items[i];
          final name = c['otherName'] ?? c['user']?['fullName'] ?? 'Pessoa Conectada';
          final city = c['otherCity'] ?? c['user']?['city'] ?? 'Sergipe';

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: MobileColors.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: MobileColors.mint,
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: const TextStyle(fontWeight: FontWeight.w800, color: MobileColors.deepTeal),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 2),
                            Text(city, style: const TextStyle(color: MobileColors.muted, fontSize: 13)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Avaliar troca',
                        onPressed: () => _showReviewDialog(c),
                        icon: const Icon(Icons.star_rounded, color: MobileColors.orange),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => widget.onOpenChat(c),
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                    label: const Text('Abrir Conversa'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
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
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_outlined, size: 48, color: MobileColors.muted),
              SizedBox(height: 12),
              Text(
                'Nenhuma solicitação recebida',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              SizedBox(height: 4),
              Text(
                'Quando alguém quiser se conectar com você, o pedido aparecerá aqui.',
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
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final c = items[i];
          final name = c['otherName'] ?? c['fromUser']?['fullName'] ?? 'Pessoa';
          final message = c['message']?.toString() ?? '';

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: MobileColors.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: MobileColors.mint,
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: const TextStyle(fontWeight: FontWeight.w800, color: MobileColors.deepTeal),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '$name enviou uma solicitação',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  if (message.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: MobileColors.paper,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('"$message"', style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13)),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _respond(c['id'].toString(), 'REJECTED'),
                          child: const Text('Recusar'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _respond(c['id'].toString(), 'ACCEPTED'),
                          style: FilledButton.styleFrom(backgroundColor: MobileColors.teal),
                          child: const Text('Aceitar'),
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
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.send_outlined, size: 48, color: MobileColors.muted),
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
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final c = items[i];
          final name = c['otherName'] ?? c['user']?['fullName'] ?? 'Pessoa';

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: MobileColors.line),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: MobileColors.mint,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: MobileColors.deepTeal),
                ),
              ),
              title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Aguardando resposta do usuário', style: TextStyle(color: MobileColors.muted)),
              trailing: const Icon(Icons.hourglass_top_rounded, color: MobileColors.orange, size: 20),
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
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: const [
                SizedBox(height: 40),
                Icon(Icons.history_rounded, size: 48, color: MobileColors.muted),
                SizedBox(height: 12),
                Text(
                  'Nenhum histórico registrado ainda.\nConecte-se com novos membros para construir sua jornada!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: MobileColors.muted, fontSize: 16),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final title = item['title']?.toString() ?? 'Interação';
              final desc = item['description']?.toString() ?? '';
              final date = item['formattedDate']?.toString() ?? '';
              final type = item['type']?.toString() ?? '';
              final isAccepted = type == 'CONNECTION_ACCEPTED';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: MobileColors.line),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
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
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              desc,
                              style: const TextStyle(color: MobileColors.muted, fontSize: 14),
                            ),
                            if (date.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Data: $date',
                                style: const TextStyle(color: MobileColors.muted, fontSize: 12, fontWeight: FontWeight.w500),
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
