import 'package:flutter/material.dart';
import '../../core/theme/mobile_theme.dart';
import '../../data/api_client.dart';
import 'match_detail_screen.dart';

class MatchesTab extends StatefulWidget {
  const MatchesTab({
    super.key,
    required this.api,
    required this.interests,
  });

  final ApiClient api;
  final List<String> interests;

  @override
  State<MatchesTab> createState() => _MatchesTabState();
}

class _MatchesTabState extends State<MatchesTab> {
  late Future<List<Map<String, dynamic>>> _matches;

  @override
  void initState() {
    super.initState();
    _matches = widget.api.matches();
  }

  void _load() {
    setState(() {
      _matches = widget.api.matches();
    });
  }

  List<String> _extractList(dynamic value) {
    if (value is List) return value.whereType<String>().toList();
    if (value is String && value.isNotEmpty) {
      return value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    return [];
  }

  void _openDetail(Map<String, dynamic> match) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MatchDetailScreen(api: widget.api, match: match),
      ),
    );
    if (result == true) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _load(),
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _matches,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline_rounded, color: Theme.of(context).colorScheme.error, size: 48),
                    SizedBox(height: 12),
                    Text(
                      'Não foi possível carregar as sugestões.',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _load,
                      icon: Icon(Icons.refresh_rounded),
                      label: Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final matches = snapshot.data ?? [];

          return ListView(
            padding: EdgeInsets.fromLTRB(18, 14, 18, 24),
            children: [
              Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(20)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Toda experiência tem valor.', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, height: 1.2, color: Theme.of(context).colorScheme.onPrimary)),
                  SizedBox(height: 10),
                  Text('Compartilhe seus saberes e descubra novas possibilidades de conexão.', style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onPrimary)),
                ]),
              ),
              SizedBox(height: 18),
              Text('Recomendações para você', style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 12),
              if (matches.isEmpty)
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                    child: Column(
                      children: [
                        Icon(Icons.lightbulb_outline_rounded, size: 54, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        SizedBox(height: 14),
                        Text(
                          'Ainda não há sugestões',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Certifique-se de preencher suas habilidades e necessidades no Perfil para encontrar pessoas com afinidades.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.4),
                        ),
                        SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _load,
                          icon: Icon(Icons.refresh_rounded),
                          label: Text('Atualizar sugestões'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...matches.map((m) {
                  final name = m['fullName'] ?? m['name'] ?? 'Pessoa';
                  final age = m['age'] ?? 55;
                  final city = m['city'] ?? 'Aracaju';
                  final state = m['state'] ?? 'SE';
                  final score = (m['score'] as num?);
                  final explanation = m['explanation']?.toString() ?? '';
                  final skills = _extractList(m['skillsOffered'] ?? m['skills']);
                  final needs = _extractList(m['needs']);

                  return Card(
                    margin: EdgeInsets.only(bottom: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Theme.of(context).colorScheme.outline),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface, fontSize: 18),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$name, $age',
                                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Theme.of(context).colorScheme.onSurface),
                                    ),
                                    SizedBox(height: 2),
                                    Text('$city - $state', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.auto_awesome_rounded, size: 14, color: Theme.of(context).colorScheme.primary),
                                    SizedBox(width: 4),
                                    Text(
                                      score == null ? 'Sem índice' : '${(score * 100).round()}/100',
                                      style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (explanation.isNotEmpty) ...[
                            SizedBox(height: 12),
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: MobileColors.paper,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.info_outline_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
                                  SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      explanation,
                                      style: TextStyle(fontSize: 13, height: 1.35, color: Theme.of(context).colorScheme.onSurface),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (skills.isNotEmpty) ...[
                            SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: skills.take(3).map((s) => Chip(
                                label: Text('Ensina: $s', style: TextStyle(fontSize: 12)),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                                side: BorderSide.none,
                              )).toList(),
                            ),
                          ],
                          if (needs.isNotEmpty) ...[
                            SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: needs.take(3).map((n) => Chip(
                                label: Text('Busca: $n', style: TextStyle(fontSize: 12)),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: MobileColors.orange.withAlpha(25),
                                side: BorderSide.none,
                              )).toList(),
                            ),
                          ],
                          SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _openDetail(m),
                            icon: Icon(Icons.person_search_rounded, size: 20),
                            label: Text('Ver detalhes e conectar'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: Size.fromHeight(46),
                              foregroundColor: MobileColors.teal,
                              side: BorderSide(color: Theme.of(context).colorScheme.primary),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
