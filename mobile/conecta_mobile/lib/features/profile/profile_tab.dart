import 'package:flutter/material.dart';
import '../../core/theme/mobile_theme.dart';
import '../../data/api_client.dart';
import '../settings/settings_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({
    super.key,
    required this.api,
    required this.profile,
    required this.textScale,
    required this.highContrast,
    required this.onTextScaleChanged,
    required this.onHighContrastChanged,
    required this.onProfileChanged,
    required this.onSignOut,
  });

  final ApiClient api;
  final Map<String, dynamic> profile;
  final double textScale;
  final bool highContrast;
  final ValueChanged<double> onTextScaleChanged;
  final ValueChanged<bool> onHighContrastChanged;
  final ValueChanged<Map<String, dynamic>> onProfileChanged;
  final VoidCallback onSignOut;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  static const _topics = [
    'Costura', 'Culinária', 'Informática & Celular', 'Artesanato', 'Música',
    'Jardinagem & Plantas', 'Reparos Domésticos', 'Idiomas', 'Fotografia', 'Leitura & Escrita',
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _cityController;
  late final TextEditingController _bioController;
  final _newSkillController = TextEditingController();
  final _newNeedController = TextEditingController();

  late Set<String> _skills;
  late Set<String> _needs;
  late Set<String> _interests;
  late String _connectionGoal;

  bool _busy = false;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile['fullName']?.toString() ?? widget.profile['name']?.toString() ?? '');
    _emailController = TextEditingController(text: widget.profile['email']?.toString() ?? '');
    _cityController = TextEditingController(text: widget.profile['city']?.toString() ?? 'Aracaju');
    _bioController = TextEditingController(text: widget.profile['bio']?.toString() ?? '');

    _skills = {..._extractList(widget.profile['skillsOffered'] ?? widget.profile['skills'])};
    _needs = {..._extractList(widget.profile['needs'])};
    _interests = {..._extractList(widget.profile['interests'])};
    _connectionGoal = widget.profile['connectionGoal']?.toString() ?? 'BOTH';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    _newSkillController.dispose();
    _newNeedController.dispose();
    super.dispose();
  }

  List<String> _extractList(dynamic value) {
    if (value is List) return value.whereType<String>().toList();
    if (value is String && value.isNotEmpty) {
      return value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    return [];
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _feedback = null;
    });

    try {
      final updated = await widget.api.updateProfile({
        'fullName': _nameController.text.trim(),
        'birthDate': widget.profile['birthDate'],
        'city': _cityController.text.trim(),
        'state': widget.profile['state'] ?? 'SE',
        'bio': _bioController.text.trim(),
        'connectionGoal': _connectionGoal,
        'skillsOffered': _skills.toList(),
        'needs': _needs.toList(),
        'interests': _interests.toList(),
      });
      widget.onProfileChanged(updated);
      setState(() => _feedback = 'Perfil salvo com sucesso!');
    } on ApiException catch (e) {
      setState(() => _feedback = e.message);
    } catch (_) {
      setState(() => _feedback = 'Erro ao salvar o perfil. Tente novamente.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _addSkill() {
    final text = _newSkillController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _skills.add(text);
        _newSkillController.clear();
      });
    }
  }

  void _addNeed() {
    final text = _newNeedController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _needs.add(text);
        _newNeedController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _nameController.text;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        // Profile Avatar & Header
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
        const SizedBox(height: 10),
        Center(
          child: Text(
            name.isNotEmpty ? name : 'Seu Perfil',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: MobileColors.ink),
          ),
        ),
        Center(
          child: Text(
            '${_cityController.text} - ${widget.profile['state'] ?? 'SE'}',
            style: const TextStyle(color: MobileColors.muted, fontSize: 14),
          ),
        ),
        const SizedBox(height: 20),

        // Settings Shortcut Button
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SettingsScreen(
                  api: widget.api,
                  textScale: widget.textScale,
                  highContrast: widget.highContrast,
                  onTextScaleChanged: widget.onTextScaleChanged,
                  onHighContrastChanged: widget.onHighContrastChanged,
                ),
              ),
            );
          },
          icon: const Icon(Icons.settings_outlined, color: MobileColors.teal),
          label: const Text('Configurações & Acessibilidade'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            side: const BorderSide(color: MobileColors.line),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 24),

        // Personal Information Section
        const Text('Dados Pessoais', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MobileColors.ink)),
        const SizedBox(height: 12),
        const Text('Nome Completo', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Seu nome completo'),
        ),
        const SizedBox(height: 14),

        const Text('E-mail', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        TextField(
          controller: _emailController,
          readOnly: true,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.email_outlined, color: MobileColors.muted),
          ),
        ),
        const SizedBox(height: 14),

        const Text('Cidade em Sergipe', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        TextField(
          controller: _cityController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Ex.: Aracaju, Lagarto, Itabaiana...'),
        ),
        const SizedBox(height: 24),

        // Connection Goal
        const Text('Objetivo na Comunidade', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MobileColors.ink)),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'LEARN', label: Text('Aprender')),
            ButtonSegment(value: 'TEACH', label: Text('Ensinar')),
            ButtonSegment(value: 'BOTH', label: Text('Trocar Saberes')),
          ],
          selected: {_connectionGoal},
          onSelectionChanged: (val) => setState(() => _connectionGoal = val.first),
        ),
        const SizedBox(height: 24),

        // Skills Offered
        const Text('O que você sabe e pode ensinar?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MobileColors.ink)),
        const SizedBox(height: 6),
        const Text('Habilidades, ofícios ou experiências que você gosta de compartilhar:', style: TextStyle(color: MobileColors.muted, fontSize: 13)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newSkillController,
                decoration: const InputDecoration(hintText: 'Ex: conserto de celular, crochê...'),
                onSubmitted: (_) => _addSkill(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _addSkill,
              style: IconButton.styleFrom(backgroundColor: MobileColors.teal),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _skills.map((s) => Chip(
            label: Text(s),
            backgroundColor: MobileColors.mint,
            deleteIcon: const Icon(Icons.close_rounded, size: 16),
            onDeleted: () => setState(() => _skills.remove(s)),
            side: BorderSide.none,
          )).toList(),
        ),
        const SizedBox(height: 24),

        // Needs / What to learn
        const Text('O que você quer aprender ou precisa?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MobileColors.ink)),
        const SizedBox(height: 6),
        const Text('Conhecimentos que você gostaria que alguém lhe ensinasse:', style: TextStyle(color: MobileColors.muted, fontSize: 13)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newNeedController,
                decoration: const InputDecoration(hintText: 'Ex: usar aplicativo do banco, culinária...'),
                onSubmitted: (_) => _addNeed(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _addNeed,
              style: IconButton.styleFrom(backgroundColor: MobileColors.orange),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _needs.map((n) => Chip(
            label: Text(n),
            backgroundColor: MobileColors.orange.withAlpha(25),
            deleteIcon: const Icon(Icons.close_rounded, size: 16),
            onDeleted: () => setState(() => _needs.remove(n)),
            side: BorderSide.none,
          )).toList(),
        ),
        const SizedBox(height: 24),

        // Interests Topics
        const Text('Áreas de Interesse Geral', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MobileColors.ink)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _topics.map((t) {
            final selected = _interests.contains(t);
            return FilterChip(
              label: Text(t),
              selected: selected,
              showCheckmark: false,
              selectedColor: MobileColors.teal,
              labelStyle: TextStyle(
                color: selected ? Colors.white : MobileColors.ink,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (val) {
                setState(() {
                  if (val) {
                    _interests.add(t);
                  } else {
                    _interests.remove(t);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 24),

        // Bio
        const Text('Sobre Você (Apresentação)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MobileColors.ink)),
        const SizedBox(height: 8),
        TextField(
          controller: _bioController,
          maxLines: 3,
          maxLength: 500,
          decoration: const InputDecoration(hintText: 'Conte um pouco sobre sua trajetória e o que você gosta...'),
        ),
        const SizedBox(height: 12),

        if (_feedback != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: MobileColors.mint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _feedback!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: MobileColors.deepTeal, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Save Button
        ElevatedButton(
          onPressed: _busy ? null : _save,
          child: _busy
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Salvar Alterações'),
        ),
        const SizedBox(height: 14),

        // Sign Out Button
        OutlinedButton.icon(
          onPressed: widget.onSignOut,
          icon: const Icon(Icons.logout_rounded, color: MobileColors.danger),
          label: const Text('Sair da Conta', style: TextStyle(color: MobileColors.danger)),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            side: const BorderSide(color: MobileColors.danger),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
