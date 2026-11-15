import 'package:flutter/material.dart';
import '../../core/theme/mobile_theme.dart';
import '../../core/widgets/accessible_widgets.dart';
import '../../data/api_client.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.api,
    required this.textScale,
    required this.highContrast,
    required this.onTextScaleChanged,
    required this.onHighContrastChanged,
  });

  final ApiClient api;
  final double textScale;
  final bool highContrast;
  final ValueChanged<double> onTextScaleChanged;
  final ValueChanged<bool> onHighContrastChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _loading = true;
  bool _saving = false;
  bool _showInExplore = true;
  bool _receiveAiRecommendations = true;
  List<Map<String, dynamic>> _blockedUsers = [];

  @override
  void initState() {
    super.initState();
    _loadSettingsAndBlocks();
  }

  Future<void> _loadSettingsAndBlocks() async {
    setState(() => _loading = true);
    try {
      final settings = await widget.api.getSettings();
      final blocks = await widget.api.listBlocks();

      setState(() {
        _showInExplore = settings['showInExplore'] ?? true;
        _receiveAiRecommendations = settings['receiveAiRecommendations'] ?? true;
        _blockedUsers = blocks;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _savePrivacySettings() async {
    setState(() => _saving = true);
    try {
      await widget.api.updateSettings({
        'showInExplore': _showInExplore,
        'receiveAiRecommendations': _receiveAiRecommendations,
        'highContrast': widget.highContrast,
        'fontSizeScale': widget.textScale,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preferências salvas com sucesso!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao salvar preferências.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _unblock(String blockedUserId, String name) async {
    try {
      await widget.api.unblockUser(blockedUserId);
      setState(() {
        _blockedUsers.removeWhere(
          (b) => (b['blockedUserId']?.toString() ?? b['id']?.toString()) == blockedUserId,
        );
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$name foi desbloqueado(a).')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível desbloquear o usuário.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações & Acessibilidade'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Accessibility Section
                const AccessibleSectionTitle(
                  title: 'Acessibilidade Visual',
                  subtitle: 'Ajuste a visualização para seu maior conforto',
                  icon: Icons.accessibility_new_rounded,
                ),
                const SizedBox(height: 12),
                Card(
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
                            const Icon(Icons.format_size_rounded, color: MobileColors.teal),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Tamanho do Texto: ${(widget.textScale * 100).round()}%',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: widget.textScale,
                          min: 0.9,
                          max: 1.4,
                          divisions: 5,
                          label: '${(widget.textScale * 100).round()}%',
                          onChanged: widget.onTextScaleChanged,
                        ),
                        const Text(
                          'Exemplo: "O Conecta+ conecta saberes com facilidade."',
                          style: TextStyle(color: MobileColors.muted, fontStyle: FontStyle.italic),
                        ),
                        const Divider(height: 28),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Alto Contraste',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          subtitle: const Text(
                            'Aumenta o contraste para facilitar a leitura sob forte iluminação.',
                            style: TextStyle(color: MobileColors.muted),
                          ),
                          value: widget.highContrast,
                          onChanged: (val) {
                            widget.onHighContrastChanged(val);
                            _savePrivacySettings();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Privacy Section
                const AccessibleSectionTitle(
                  title: 'Privacidade & IA',
                  subtitle: 'Gerencie como suas informações e conexões funcionam',
                  icon: Icons.shield_outlined,
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: MobileColors.line),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Exibir meu perfil na busca',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          subtitle: const Text(
                            'Permite que outras pessoas 50+ encontrem você ao explorar Sergipe.',
                            style: TextStyle(color: MobileColors.muted),
                          ),
                          value: _showInExplore,
                          onChanged: _saving ? null : (val) {
                            setState(() => _showInExplore = val);
                            _savePrivacySettings();
                          },
                        ),
                        const Divider(height: 20),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Recomendações com Inteligência Artificial',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          subtitle: const Text(
                            'A IA analisa seus saberes e necessidades para sugerir trocas relevantes.',
                            style: TextStyle(color: MobileColors.muted),
                          ),
                          value: _receiveAiRecommendations,
                          onChanged: _saving ? null : (val) {
                            setState(() => _receiveAiRecommendations = val);
                            _savePrivacySettings();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Moderation & Blocked Users
                const AccessibleSectionTitle(
                  title: 'Pessoas Bloqueadas',
                  subtitle: 'Usuários com quem você optou por não interagir',
                  icon: Icons.block_rounded,
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: MobileColors.line),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _blockedUsers.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'Você não possui nenhum usuário bloqueado.',
                                style: TextStyle(color: MobileColors.muted),
                              ),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _blockedUsers.length,
                            separatorBuilder: (_, _) => const Divider(),
                            itemBuilder: (ctx, index) {
                              final item = _blockedUsers[index];
                              final bId = item['blockedUserId']?.toString() ?? item['id']?.toString() ?? '';
                              final name = item['blockedUserName'] ?? 'Usuário';

                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor: MobileColors.mint,
                                  child: Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: MobileColors.deepTeal),
                                  ),
                                ),
                                title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: const Text('Bloqueado', style: TextStyle(color: MobileColors.danger)),
                                trailing: TextButton(
                                  onPressed: () => _unblock(bId, name),
                                  child: const Text('Desbloquear'),
                                ),
                              );
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 24),

                // Institutional & LGPD Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: MobileColors.mint.withAlpha(80),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: MobileColors.teal.withAlpha(50)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Conecta+ Sergipe · Versão 1.0.0',
                        style: TextStyle(fontWeight: FontWeight.w800, color: MobileColors.deepTeal),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Plataforma inclusiva voltada à valorização de saberes e troca mútua entre pessoas com 50 anos ou mais. Seus dados são protegidos em conformidade com a LGPD e utilizados estritamente para a finalidade de conexões comunitárias.',
                        style: TextStyle(fontSize: 13, color: MobileColors.muted, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
    );
  }
}
