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
        title: Text('Bloquear usuário'),
        content: Text('Tem certeza que deseja bloquear $name? As sugestões mútuas deixarão de ser exibidas.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: MobileColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Bloquear'),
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao bloquear usuário.')));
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
            Text('Motivo da denúncia:'),
            SizedBox(height: 8),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(hintText: 'Descreva a ocorrência...'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Enviar denúncia')),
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
          SnackBar(content: Text('Denúncia registrada com sucesso. Agradecemos a colaboração.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao registrar denúncia.')));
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
    final score = (widget.match['score'] as num?);
    final explanation = widget.match['explanation']?.toString() ?? 'Confira os atributos informados no perfil.';
    final skills = _extractList(widget.match['skillsOffered'] ?? widget.match['skills']);
    final needs = _extractList(widget.match['needs']);
    final interests = _extractList(widget.match['interests']);
    final experiences = _extractList(widget.match['experiences']);

    return Scaffold(
      appBar: AppBar(
        title: Text('Afinidade'),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded),
            onSelected: (val) {
              if (val == 'report') _reportUser();
              if (val == 'block') _blockUser();
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 20),
                    SizedBox(width: 8),
                    Text('Denunciar usuário'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'block',
                child: Row(
                  children: [
                    Icon(Icons.block_rounded, color: Theme.of(context).colorScheme.error, size: 20),
                    SizedBox(width: 8),
                    Text('Bloquear usuário', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        children: [
          SizedBox(height: 12),
          // Profile Header
          Center(
            child: CircleAvatar(
              radius: 46,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
          ),
          SizedBox(height: 12),
          Center(
            child: Text(
              '$name, $age anos',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
          SizedBox(height: 4),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: Theme.of(context).colorScheme.primary),
                SizedBox(width: 4),
                Text('$city, $state', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 15)),
              ],
            ),
          ),
          SizedBox(height: 16),

          // Compatibility Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).colorScheme.primary.withAlpha(40)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_awesome_rounded, color: Theme.of(context).colorScheme.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  score == null ? 'Índice indisponível' : 'Afinidade: ${(score * 100).round()}/100',
                  style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface, fontSize: 16),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),

          if (experiences.isNotEmpty) ...[
            Text('Experiências declaradas', style: TextStyle(fontWeight: FontWeight.w700)),
            Text(experiences.join(', ')),
            SizedBox(height: 12),
          ],

          // Explainability Box
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).colorScheme.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.psychology_alt_rounded, color: MobileColors.orange, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'O que vocês têm em comum?',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Theme.of(context).colorScheme.onSurface),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  explanation,
                  style: TextStyle(fontSize: 15, height: 1.5, color: Theme.of(context).colorScheme.onSurface),
                ),
              ],
            ),
          ),
          SizedBox(height: 18),

          // Skills & Needs
          if (skills.isNotEmpty) ...[
            Text('Pode ensinar ou compartilhar:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: skills.map((s) => Chip(
                label: Text(s),
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                side: BorderSide.none,
              )).toList(),
            ),
            SizedBox(height: 14),
          ],

          if (needs.isNotEmpty) ...[
            Text('Gostaria de aprender ou precisa:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: needs.map((n) => Chip(
                label: Text(n),
                backgroundColor: MobileColors.orange.withAlpha(25),
                side: BorderSide.none,
              )).toList(),
            ),
            SizedBox(height: 14),
          ],

          if (interests.isNotEmpty) ...[
            Text('Áreas de interesse:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: interests.map((i) => Chip(
                label: Text(i),
                backgroundColor: Theme.of(context).colorScheme.surface,
                side: BorderSide(color: Theme.of(context).colorScheme.outline),
              )).toList(),
            ),
            SizedBox(height: 20),
          ],

          // Personalized message input
          if (!_requestSent) ...[
            Text(
              'Enviar uma mensagem de apresentação (opcional):',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _messageController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Ex.: Olá! Vi que você sabe costurar e adoraria aprender...',
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _busy ? null : _sendRequest,
              icon: _busy
                  ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Icon(Icons.person_add_alt_1_rounded),
              label: Text(_busy ? 'Enviando...' : 'Solicitar Conexão'),
            ),
          ],

          if (_statusMessage != null) ...[
            SizedBox(height: 14),
            Container(
              padding: EdgeInsets.all(12),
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
          SizedBox(height: 24),
        ],
      ),
    );
  }
}
