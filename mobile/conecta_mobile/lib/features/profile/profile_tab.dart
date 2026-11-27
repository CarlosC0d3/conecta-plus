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
  late final TextEditingController _neighborhoodController;
  late final TextEditingController _bioController;
  late final TextEditingController _experienceController;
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
    _neighborhoodController = TextEditingController(text: widget.profile['neighborhood']?.toString() ?? '');
    _experienceController = TextEditingController(text: _extractList(widget.profile['experiences']).join('\n'));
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
    _neighborhoodController.dispose();
    _bioController.dispose();
    _experienceController.dispose();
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
        'neighborhood': _neighborhoodController.text.trim(),
        'state': widget.profile['state'] ?? 'SE',
        'bio': _bioController.text.trim(),
        'connectionGoal': _connectionGoal,
        'skillsOffered': _skills.toList(),
        'needs': _needs.toList(),
        'interests': _interests.toList(),
        'experiences': _experienceController.text.split('\n').map((x)=>x.trim()).where((x)=>x.isNotEmpty).take(30).map((x)=>x.length>160?x.substring(0,160):x).toList(),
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
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        // Profile Avatar & Header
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
        SizedBox(height: 10),
        Center(
          child: Text(
            name.isNotEmpty ? name : 'Seu Perfil',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
        Center(
          child: Text(
            '${_cityController.text} - ${widget.profile['state'] ?? 'SE'}',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14),
          ),
        ),
        SizedBox(height: 20),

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
          icon: Icon(Icons.settings_outlined, color: Theme.of(context).colorScheme.primary),
          label: Text('Configurações & Acessibilidade'),
          style: OutlinedButton.styleFrom(
            minimumSize: Size.fromHeight(48),
            side: BorderSide(color: Theme.of(context).colorScheme.outline),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        SizedBox(height: 24),

        // Personal Information Section
        Text('Dados Pessoais', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
        SizedBox(height: 12),
        Text('Nome Completo', style: TextStyle(fontWeight: FontWeight.w700)),
        SizedBox(height: 6),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: 'Seu nome completo'),
        ),
        SizedBox(height: 14),

        Text('E-mail', style: TextStyle(fontWeight: FontWeight.w700)),
        SizedBox(height: 6),
        TextField(
          controller: _emailController,
          readOnly: true,
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.email_outlined, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
        SizedBox(height: 14),

        Text('Bairro ou povoado', style: TextStyle(fontWeight: FontWeight.w700)),
        SizedBox(height: 6),
        TextField(controller: _neighborhoodController, maxLength: 100, decoration: InputDecoration(hintText: 'Seu bairro ou povoado')),
        SizedBox(height: 14),
        Text('Cidade em Sergipe', style: TextStyle(fontWeight: FontWeight.w700)),
        SizedBox(height: 6),
        TextField(
          controller: _cityController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: 'Ex.: Aracaju, Lagarto, Itabaiana...'),
        ),
        SizedBox(height: 24),

        // Connection Goal
        Text('Objetivo na Comunidade', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
        SizedBox(height: 10),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'LEARN', label: Text('Aprender')),
            ButtonSegment(value: 'TEACH', label: Text('Ensinar')),
            ButtonSegment(value: 'BOTH', label: Text('Trocar Saberes')),
          ],
          selected: {_connectionGoal},
          onSelectionChanged: (val) => setState(() => _connectionGoal = val.first),
        ),
        SizedBox(height: 24),

        // Skills Offered
        Text('O que você sabe e pode ensinar?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
        SizedBox(height: 6),
        Text('Habilidades, ofícios ou experiências que você gosta de compartilhar:', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newSkillController,
                decoration: InputDecoration(hintText: 'Ex: conserto de celular, crochê...'),
                onSubmitted: (_) => _addSkill(),
              ),
            ),
            SizedBox(width: 8),
            IconButton.filled(
              onPressed: _addSkill,
              style: IconButton.styleFrom(backgroundColor: MobileColors.teal),
              icon: Icon(Icons.add_rounded, color: Colors.white),
            ),
          ],
        ),
        SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _skills.map((s) => Chip(
            label: Text(s),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            deleteIcon: Icon(Icons.close_rounded, size: 16),
            onDeleted: () => setState(() => _skills.remove(s)),
            side: BorderSide.none,
          )).toList(),
        ),
        SizedBox(height: 24),

        // Needs / What to learn
        Text('O que você quer aprender ou precisa?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
        SizedBox(height: 6),
        Text('Conhecimentos que você gostaria que alguém lhe ensinasse:', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newNeedController,
                decoration: InputDecoration(hintText: 'Ex: usar aplicativo do banco, culinária...'),
                onSubmitted: (_) => _addNeed(),
              ),
            ),
            SizedBox(width: 8),
            IconButton.filled(
              onPressed: _addNeed,
              style: IconButton.styleFrom(backgroundColor: MobileColors.orange),
              icon: Icon(Icons.add_rounded, color: Colors.white),
            ),
          ],
        ),
        SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _needs.map((n) => Chip(
            label: Text(n),
            backgroundColor: MobileColors.orange.withAlpha(25),
            deleteIcon: Icon(Icons.close_rounded, size: 16),
            onDeleted: () => setState(() => _needs.remove(n)),
            side: BorderSide.none,
          )).toList(),
        ),
        SizedBox(height: 24),

        // Interests Topics
        Text('Áreas de Interesse Geral', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
        SizedBox(height: 10),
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
        SizedBox(height: 24),

        Text('Experiências para compartilhar (uma por linha)'),
        TextField(controller: _experienceController, maxLines: 3, maxLength: 4800, decoration: InputDecoration(hintText: 'Conhecimentos práticos, sem contatos ou dados sensíveis')),
        SizedBox(height: 16),
        // Bio
        Text('Sobre Você (Apresentação)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
        SizedBox(height: 8),
        TextField(
          controller: _bioController,
          maxLines: 3,
          maxLength: 500,
          decoration: InputDecoration(hintText: 'Conte um pouco sobre sua trajetória e o que você gosta...'),
        ),
        SizedBox(height: 12),

        if (_feedback != null) ...[
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _feedback!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(height: 14),
        ],

        // Save Button
        ElevatedButton(
          onPressed: _busy ? null : _save,
          child: _busy
              ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text('Salvar Alterações'),
        ),
        SizedBox(height: 14),

        // Sign Out Button
        OutlinedButton.icon(
          onPressed: widget.onSignOut,
          icon: Icon(Icons.logout_rounded, color: Theme.of(context).colorScheme.error),
          label: Text('Sair da Conta', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          style: OutlinedButton.styleFrom(
            minimumSize: Size.fromHeight(50),
            side: BorderSide(color: Theme.of(context).colorScheme.error),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        SizedBox(height: 32),
      ],
    );
  }
}
