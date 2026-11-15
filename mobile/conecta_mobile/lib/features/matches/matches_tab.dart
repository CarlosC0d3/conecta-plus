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
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: MobileColors.danger, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'Não foi possível carregar as sugestões.',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final matches = snapshot.data ?? const [];

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
            children: [
              // Value proposition header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [MobileColors.deepTeal, MobileColors.teal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome_rounded, color: MobileColors.orange, size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Recomendações Inteligentes',
                            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      '"Eu sei. Eu preciso. A IA encontra. Nós nos conectamos."',
                      style: TextStyle(color: Colors.white, fontSize: 14, fontStyle: FontStyle.italic),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Analisamos seus saberes e necessidades para sugerir trocas reais e enriquecedoras em Sergipe.',
                      style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (matches.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                    child: Column(
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded, size: 54, color: MobileColors.muted),
                        const SizedBox(height: 14),
                        const Text(
                          'Ainda não há sugestões',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MobileColors.ink),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Certifique-se de preencher suas habilidades e necessidades no Perfil para que a IA encontre pessoas compatíveis com você.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: MobileColors.muted, height: 1.4),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _load,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Atualizar sugestões'),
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
                  final score = (m['compatibility'] as num?)?.toInt() ?? 75;
                  final explanation = m['explanation']?.toString() ?? '';
                  final skills = _extractList(m['skillsOffered'] ?? m['skills']);
                  final needs = _extractList(m['needs']);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: MobileColors.line),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: MobileColors.mint,
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: const TextStyle(fontWeight: FontWeight.w800, color: MobileColors.deepTeal, fontSize: 18),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$name, $age',
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: MobileColors.ink),
                                    ),
                                    const SizedBox(height: 2),
                                    Text('$city - $state', style: const TextStyle(color: MobileColors.muted, fontSize: 13)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: MobileColors.mint,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.auto_awesome_rounded, size: 14, color: MobileColors.teal),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$score%',
                                      style: const TextStyle(fontWeight: FontWeight.w800, color: MobileColors.deepTeal, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (explanation.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: MobileColors.paper,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.info_outline_rounded, size: 16, color: MobileColors.teal),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      explanation,
                                      style: const TextStyle(fontSize: 13, height: 1.35, color: MobileColors.ink),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (skills.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: skills.take(3).map((s) => Chip(
                                label: Text('Ensina: $s', style: const TextStyle(fontSize: 12)),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: MobileColors.mint,
                                side: BorderSide.none,
                              )).toList(),
                            ),
                          ],
                          if (needs.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: needs.take(3).map((n) => Chip(
                                label: Text('Busca: $n', style: const TextStyle(fontSize: 12)),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: MobileColors.orange.withAlpha(25),
                                side: BorderSide.none,
                              )).toList(),
                            ),
                          ],
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _openDetail(m),
                            icon: const Icon(Icons.person_search_rounded, size: 20),
                            label: const Text('Ver detalhes e conectar'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(46),
                              foregroundColor: MobileColors.teal,
                              side: const BorderSide(color: MobileColors.teal),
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
