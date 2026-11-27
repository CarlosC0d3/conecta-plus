import 'package:flutter/material.dart';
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
  late bool _highContrast;
  late double _textScale;
  bool _loading = true;
  bool _saving = false;
  bool _showInExplore = true;
  bool _learningConsent = false;
  bool _receiveAiRecommendations = true;
  List<Map<String, dynamic>> _blockedUsers = [];

  @override
  void initState() {
    super.initState();
    _highContrast = widget.highContrast;
    _textScale = widget.textScale;
    _loadSettingsAndBlocks();
  }

  Future<void> _loadSettingsAndBlocks() async {
    setState(() => _loading = true);
    try {
      final settings = await widget.api.getSettings();
      final blocks = await widget.api.listBlocks();

      if (!mounted) return;
      setState(() {
        _highContrast = settings['highContrast'] as bool? ?? _highContrast;
        _textScale = (settings['fontSizeScale'] as num?)?.toDouble() ?? _textScale;
        _showInExplore = settings['showInExplore'] ?? true;
        _learningConsent = settings['learningConsent'] == true;
        _receiveAiRecommendations = settings['receiveAiRecommendations'] ?? true;
        _blockedUsers = blocks;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _savePrivacySettings() async {
    setState(() => _saving = true);
    try {
      await widget.api.updateSettings({
        'showInExplore': _showInExplore,
        'learningConsent': _learningConsent,
        'receiveAiRecommendations': _receiveAiRecommendations,
        'highContrast': _highContrast,
        'fontSizeScale': _textScale,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Preferências salvas com sucesso!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar preferências.')),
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
          SnackBar(content: Text('Não foi possível desbloquear o usuário.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Configurações', softWrap: true, maxLines: 2),
        toolbarHeight: 80 * MediaQuery.textScalerOf(context).scale(1),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Accessibility Section
                AccessibleSectionTitle(
                  title: 'Acessibilidade Visual',
                  subtitle: 'Ajuste a visualização para seu maior conforto',
                  icon: Icons.accessibility_new_rounded,
                ),
                SizedBox(height: 12),
                Card(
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
                            Icon(Icons.format_size_rounded, color: Theme.of(context).colorScheme.primary),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Tamanho do Texto: ${(_textScale * 100).round()}%',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _textScale,
                          min: 0.9,
                          max: 1.4,
                          divisions: 5,
                          label: '${(_textScale * 100).round()}%',
                          onChanged: _saving ? null : (value) {
                            setState(() => _textScale = value);
                            widget.onTextScaleChanged(value);
                          },
                          onChangeEnd: (_) => _savePrivacySettings(),
                        ),
                        Text(
                          'Exemplo: "O Conecta+ conecta saberes com facilidade."',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontStyle: FontStyle.italic),
                        ),
                        Divider(height: 28),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Alto Contraste',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          subtitle: Text(
                            'Aumenta o contraste para facilitar a leitura sob forte iluminação.',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                          value: _highContrast,
                          onChanged: _saving ? null : (val) {
                            setState(() => _highContrast = val);
                            widget.onHighContrastChanged(val);
                            _savePrivacySettings();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 24),

                // Privacy Section
                AccessibleSectionTitle(
                  title: 'Privacidade e sugestões',
                  subtitle: 'Gerencie como suas informações e conexões funcionam',
                  icon: Icons.shield_outlined,
                ),
                SizedBox(height: 12),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Theme.of(context).colorScheme.outline),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Exibir meu perfil na busca',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          subtitle: Text(
                            'Permite que outras pessoas 50+ encontrem você ao explorar Sergipe.',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                          value: _showInExplore,
                          onChanged: _saving ? null : (val) {
                            setState(() => _showInExplore = val);
                            _savePrivacySettings();
                          },
                        ),
                        Divider(height: 20),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Sugestões por afinidade',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          subtitle: Text(
                            'Seus saberes e necessidades ajudam a encontrar trocas relevantes.',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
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
                SizedBox(height: 24),

                SwitchListTile(
                  title: Text('Ajudar a melhorar as sugestões'),
                  subtitle: Text('Opcional: usar avaliações, saberes e interesses, sem nome, contato ou mensagens. Só coletamos com autorização das duas pessoas. Desativar exclui os registros de aprendizado mantidos na plataforma.'),
                  value: _learningConsent,
                  onChanged: _saving ? null : (value) { setState(() => _learningConsent=value); _savePrivacySettings(); },
                ),
                // Moderation & Blocked Users
                AccessibleSectionTitle(
                  title: 'Pessoas Bloqueadas',
                  subtitle: 'Usuários com quem você optou por não interagir',
                  icon: Icons.block_rounded,
                ),
                SizedBox(height: 12),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Theme.of(context).colorScheme.outline),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: _blockedUsers.isEmpty
                        ? Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'Você não possui nenhum usuário bloqueado.',
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                              ),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: _blockedUsers.length,
                            separatorBuilder: (_, _) => Divider(),
                            itemBuilder: (ctx, index) {
                              final item = _blockedUsers[index];
                              final bId = item['blockedUserId']?.toString() ?? item['id']?.toString() ?? '';
                              final name = item['blockedUserName'] ?? 'Usuário';

                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                                  child: Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                                  ),
                                ),
                                title: Text(name, style: TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('Bloqueado', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                                trailing: TextButton(
                                  onPressed: () => _unblock(bId, name),
                                  child: Text('Desbloquear'),
                                ),
                              );
                            },
                          ),
                  ),
                ),
                SizedBox(height: 24),

                // Institutional & LGPD Section
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Theme.of(context).colorScheme.primary.withAlpha(50)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Conecta+ Sergipe · Versão 1.0.0',
                        style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Plataforma inclusiva voltada à valorização de saberes e troca mútua entre pessoas com 50 anos ou mais. Seus dados são protegidos em conformidade com a LGPD e utilizados estritamente para a finalidade de conexões comunitárias.',
                        style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.4),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32),
              ],
            ),
    );
  }
}
