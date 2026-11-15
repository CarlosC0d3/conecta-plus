import 'package:flutter/material.dart';
import '../../core/theme/mobile_theme.dart';
import '../../data/api_client.dart';

class MatchDetailScreen extends StatefulWidget {
  const MatchDetailScreen({super.key, required this.api, required this.match});

  final ApiClient api;
  final Map<String, dynamic> match;

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  final _messageController = TextEditingController();
  bool _busy = false;
  String? _statusMessage;
  bool _requestSent = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    final userId = widget.match['userId']?.toString() ?? widget.match['id']?.toString() ?? '';
    setState(() {
      _busy = true;
      _statusMessage = null;
    });

    try {
      await widget.api.requestConnection(
        userId,
        message: _messageController.text.trim().isEmpty ? null : _messageController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _requestSent = true;
        _statusMessage = 'Solicitação de conexão enviada com sucesso!';
      });
    } on ApiException catch (error) {
      setState(() => _statusMessage = error.message);
    } catch (_) {
      setState(() => _statusMessage = 'Não foi possível enviar a solicitação. Tente novamente.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _blockUser() async {
    final userId = widget.match['userId']?.toString() ?? widget.match['id']?.toString() ?? '';
    final name = widget.match['fullName'] ?? widget.match['name'] ?? 'Usuário';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bloquear usuário'),
        content: Text('Tem certeza que deseja bloquear $name? As sugestões mútuas deixarão de ser exibidas.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: MobileColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Bloquear'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await widget.api.blockUser(userId);
      if (mounted) {
        Navigator.pop(context, true); // return indicating blocked
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$name foi bloqueado.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro ao bloquear usuário.')));
      }
    }
  }

  Future<void> _reportUser() async {
    final userId = widget.match['userId']?.toString() ?? widget.match['id']?.toString() ?? '';
    final name = widget.match['fullName'] ?? widget.match['name'] ?? 'Usuário';
    final reasonController = TextEditingController();

    final submit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Denunciar $name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Motivo da denúncia:'),
            const SizedBox(height: 8),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Descreva a ocorrência...'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Enviar denúncia')),
        ],
      ),
    );

    if (submit != true || reasonController.text.trim().isEmpty) return;

    try {
      await widget.api.reportUser(
        reportedUserId: userId,
        reason: reasonController.text.trim(),
        details: 'Denúncia originada da tela de sugestões do app Mobile Conecta+',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Denúncia registrada com sucesso. Agradecemos a colaboração.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro ao registrar denúncia.')));
      }
    }
  }

  List<String> _extractList(dynamic value) {
    if (value is List) return value.whereType<String>().toList();
    if (value is String && value.isNotEmpty) {
      return value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.match['fullName'] ?? widget.match['name'] ?? 'Pessoa';
    final age = widget.match['age'] ?? 55;
    final city = widget.match['city'] ?? 'Aracaju';
    final state = widget.match['state'] ?? 'SE';
    final compatibility = (widget.match['compatibility'] as num?)?.toInt() ?? 80;
    final explanation = widget.match['explanation']?.toString() ?? 'Possui interesses complementares aos seus saberes.';
    final skills = _extractList(widget.match['skillsOffered'] ?? widget.match['skills']);
    final needs = _extractList(widget.match['needs']);
    final interests = _extractList(widget.match['interests']);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recomendação de IA'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (val) {
              if (val == 'report') _reportUser();
              if (val == 'block') _blockUser();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, color: MobileColors.muted, size: 20),
                    SizedBox(width: 8),
                    Text('Denunciar usuário'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'block',
                child: Row(
                  children: [
                    Icon(Icons.block_rounded, color: MobileColors.danger, size: 20),
                    SizedBox(width: 8),
                    Text('Bloquear usuário', style: TextStyle(color: MobileColors.danger)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        children: [
          // Profile Header
          Center(
            child: CircleAvatar(
              radius: 46,
              backgroundColor: MobileColors.mint,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: MobileColors.deepTeal),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              '$name, $age anos',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: MobileColors.ink),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: MobileColors.teal),
                const SizedBox(width: 4),
                Text('$city, $state', style: const TextStyle(color: MobileColors.muted, fontSize: 15)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Compatibility Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: MobileColors.mint,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: MobileColors.teal.withAlpha(40)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.auto_awesome_rounded, color: MobileColors.teal, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Compatibilidade calculada: $compatibility%',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: MobileColors.deepTeal, fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Explainability Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: MobileColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.psychology_alt_rounded, color: MobileColors.orange, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Por que a IA recomenda esta conexão?',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: MobileColors.ink),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  explanation,
                  style: const TextStyle(fontSize: 15, height: 1.5, color: MobileColors.ink),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Skills & Needs
          if (skills.isNotEmpty) ...[
            const Text('Pode ensinar ou compartilhar:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: skills.map((s) => Chip(
                label: Text(s),
                backgroundColor: MobileColors.mint,
                side: BorderSide.none,
              )).toList(),
            ),
            const SizedBox(height: 14),
          ],

          if (needs.isNotEmpty) ...[
            const Text('Gostaria de aprender ou precisa:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: needs.map((n) => Chip(
                label: Text(n),
                backgroundColor: MobileColors.orange.withAlpha(25),
                side: BorderSide.none,
              )).toList(),
            ),
            const SizedBox(height: 14),
          ],

          if (interests.isNotEmpty) ...[
            const Text('Áreas de interesse:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: interests.map((i) => Chip(
                label: Text(i),
                backgroundColor: Colors.white,
                side: const BorderSide(color: MobileColors.line),
              )).toList(),
            ),
            const SizedBox(height: 20),
          ],

          // Personalized message input
          if (!_requestSent) ...[
            const Text(
              'Enviar uma mensagem de apresentação (opcional):',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _messageController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Ex.: Olá! Vi que você sabe costurar e adoraria aprender...',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _busy ? null : _sendRequest,
              icon: _busy
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.person_add_alt_1_rounded),
              label: Text(_busy ? 'Enviando...' : 'Solicitar Conexão'),
            ),
          ],

          if (_statusMessage != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _requestSent ? MobileColors.mint : MobileColors.danger.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _statusMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _requestSent ? MobileColors.deepTeal : MobileColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
