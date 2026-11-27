import 'package:flutter/material.dart';
import '../../core/theme/mobile_theme.dart';
import '../../core/widgets/accessible_widgets.dart';
import '../../data/api_client.dart';

class ExploreTab extends StatefulWidget {
  const ExploreTab({
    super.key,
    required this.api,
    required this.onRequestConnection,
    this.active = true,
  });

  final ApiClient api;
  final ValueChanged<Map<String, dynamic>> onRequestConnection;
  final bool active;

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final _searchController = TextEditingController();
  String _selectedCity = 'all';
  final String _selectedRole = 'all';
  Future<List<Map<String, dynamic>>>? _usersFuture;
  final Set<String> _sentRequests = {};

  final List<String> _cities = [
    'all',
    'Aracaju',
    'São Cristóvão',
    'Nossa Senhora do Socorro',
    'Lagarto',
    'Itabaiana',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.active) {
      _fetch();
    }
  }

  @override
  void didUpdateWidget(covariant ExploreTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active && _usersFuture == null) {
      _load();
    }
  }

  void _fetch() {
    _usersFuture = widget.api.users(
      query: _searchController.text.trim(),
      city: _selectedCity,
      role: _selectedRole,
    );
  }

  void _load() {
    setState(() {
      _fetch();
    });
  }

  Future<void> _sendRequest(Map<String, dynamic> user) async {
    final userId = user['id']?.toString() ?? user['userId']?.toString() ?? '';
    try {
      await widget.api.requestConnection(userId);
      setState(() {
        _sentRequests.add(userId);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Solicitação enviada para ${user['name'] ?? user['fullName']}!')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _blockUser(Map<String, dynamic> user) async {
    final userId = user['id']?.toString() ?? user['userId']?.toString() ?? '';
    final name = user['name'] ?? user['fullName'] ?? 'Usuário';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Bloquear usuário'),
        content: Text('Tem certeza que deseja bloquear $name? Você não verá mais suas informações nem mensagens.'),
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
      _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$name foi bloqueado.')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _reportUser(Map<String, dynamic> user) async {
    final userId = user['id']?.toString() ?? user['userId']?.toString() ?? '';
    final name = user['name'] ?? user['fullName'] ?? 'Usuário';
    final reasonController = TextEditingController();

    final submit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Denunciar $name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Informe o motivo da denúncia para a equipe de moderação:'),
            SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Ex: Perfil ofensivo, comportamento inadequado...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Enviar denúncia'),
          ),
        ],
      ),
    );

    if (submit != true || reasonController.text.trim().isEmpty) return;

    try {
      await widget.api.reportUser(
        reportedUserId: userId,
        reason: reasonController.text.trim(),
        details: 'Denúncia realizada pelo app Mobile Conecta+',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Denúncia registrada com sucesso. Ela será analisada.')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  void _showDetails(Map<String, dynamic> user) {
    final userId = user['id']?.toString() ?? user['userId']?.toString() ?? '';
    final isSent = _sentRequests.contains(userId);
    final name = user['name'] ?? user['fullName'] ?? '';
    final age = user['age'] ?? 55;
    final city = user['city'] ?? 'Aracaju';
    final state = user['state'] ?? 'SE';
    final bio = user['bio']?.toString() ?? '';
    final skills = _extractList(user['skillsOffered'] ?? user['skills']);
    final needs = _extractList(user['needs']);
    final interests = _extractList(user['interests']);
    final avatar = user['avatar'] ?? user['avatarUrl'];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outline,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 18),
              Row(
                children: [
                  InitialAvatar(name: name, size: 68, imageUrl: avatar?.toString()),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$name, $age anos', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 16, color: Theme.of(context).colorScheme.primary),
                            SizedBox(width: 4),
                            Text('$city - $state', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (bio.isNotEmpty) ...[
                SizedBox(height: 16),
                Text('Sobre', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                SizedBox(height: 4),
                Text(bio, style: TextStyle(height: 1.45, color: Theme.of(context).colorScheme.onSurface)),
              ],
              SizedBox(height: 16),
              ValueTags(label: 'O que sabe ensinar (Habilidades)', values: skills),
              ValueTags(label: 'O que procura aprender', values: needs),
              ValueTags(label: 'Interesses', values: interests),
              SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: isSent ? null : () {
                  Navigator.pop(ctx);
                  _sendRequest(user);
                },
                icon: Icon(isSent ? Icons.check_circle_outline : Icons.favorite_border_rounded),
                label: Text(isSent ? 'Solicitação Já Enviada' : 'Solicitar Conexão'),
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _reportUser(user);
                      },
                      icon: Icon(Icons.shield_outlined, size: 18),
                      label: Text('Denunciar'),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _blockUser(user);
                      },
                      style: OutlinedButton.styleFrom(foregroundColor: MobileColors.danger),
                      icon: Icon(Icons.block_rounded, size: 18),
                      label: Text('Bloquear'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _extractList(dynamic value) {
    if (value is List) return value.whereType<String>().toList();
    if (value is Set) return value.whereType<String>().toList();
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Barra de Busca e Filtros
        Container(
          color: Colors.white,
          padding: EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _load(),
                decoration: InputDecoration(
                  hintText: 'Buscar por saberes ou nome...',
                  prefixIcon: Icon(Icons.search_rounded, color: Theme.of(context).colorScheme.primary),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.arrow_forward_rounded),
                    onPressed: _load,
                  ),
                ),
              ),
              SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _cities.map((city) {
                    final isSelected = _selectedCity == city;
                    return Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(city == 'all' ? 'Todas as Cidades' : city),
                        selected: isSelected,
                        showCheckmark: false,
                        onSelected: (_) {
                          setState(() => _selectedCity = city);
                          _load();
                        },
                        selectedColor: MobileColors.teal,
                        backgroundColor: MobileColors.paper,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : MobileColors.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        // Lista de Usuários
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _load(),
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _usersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return LoadingList();
                }
                if (snapshot.hasError) {
                  return ScrollableMessage(
                    icon: Icons.error_outline_rounded,
                    title: 'Erro ao carregar',
                    message: snapshot.error is ApiException
                        ? (snapshot.error as ApiException).message
                        : 'Não foi possível buscar participantes.',
                    action: FilledButton(onPressed: _load, child: Text('Tentar novamente')),
                  );
                }

                final users = snapshot.data ?? [];
                if (users.isEmpty) {
                  return ScrollableMessage(
                    icon: Icons.search_off_rounded,
                    title: 'Ninguém encontrado',
                    message: 'Tente buscar com outros termos ou selecione outra cidade.',
                    action: OutlinedButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _selectedCity = 'all');
                        _load();
                      },
                      child: Text('Limpar filtros'),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final userId = user['id']?.toString() ?? user['userId']?.toString() ?? '';
                    final isSent = _sentRequests.contains(userId);
                    final name = user['name'] ?? user['fullName'] ?? 'Pessoa';
                    final age = user['age'] ?? 55;
                    final city = user['city'] ?? 'Aracaju';
                    final state = user['state'] ?? 'SE';
                    final bio = user['bio']?.toString() ?? '';
                    final skills = _extractList(user['skillsOffered'] ?? user['skills']);

                    return Container(
                      margin: EdgeInsets.only(bottom: 14),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Theme.of(context).colorScheme.outline),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(8),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              InitialAvatar(name: name, size: 54, imageUrl: user['avatar']?.toString()),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('$name, $age anos', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                                    SizedBox(height: 2),
                                    Text('$city - $state', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (bio.isNotEmpty) ...[
                            SizedBox(height: 10),
                            Text(bio, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, height: 1.4)),
                          ],
                          SizedBox(height: 10),
                          TextButton.icon(
                            icon: Icon(Icons.bookmark_add_outlined),
                            label: Text('Salvar nos favoritos'),
                            onPressed: () async {
                              try {
                                await widget.api.addFavorite('${user['id'] ?? user['userId']}');
                                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Perfil salvo nos favoritos.')));
                              } catch (e) {
                                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                              }
                            },
                          ),
                          ValueTags(label: 'Habilidades', values: skills),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _showDetails(user),
                                  child: Text('Ver Detalhes'),
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: isSent ? null : () => _sendRequest(user),
                                  child: Text(isSent ? 'Enviado' : 'Conectar'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
