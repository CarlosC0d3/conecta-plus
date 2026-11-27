import 'features/favorites/favorites_screen.dart';
import 'dart:async';
import 'package:flutter/material.dart';

import 'core/theme/mobile_theme.dart';
import 'core/widgets/accessible_widgets.dart';
import 'core/widgets/brand_widgets.dart';
import 'data/api_client.dart';
import 'features/chat/chat_screen.dart';
import 'features/chat/chats_tab.dart';
import 'features/connections/connections_tab.dart';
import 'features/explore/explore_tab.dart';
import 'features/matches/matches_tab.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/profile/profile_tab.dart';
import 'features/settings/settings_screen.dart';

class ConectaMobileApp extends StatefulWidget {
  const ConectaMobileApp({super.key, this.apiClient});

  final ApiClient? apiClient;

  @override
  State<ConectaMobileApp> createState() => _ConectaMobileAppState();
}

class _ConectaMobileAppState extends State<ConectaMobileApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final ApiClient _api = widget.apiClient ?? ApiClient();
  bool _restoring = true;
  Map<String, dynamic>? _profile;
  double _textScale = 1.0;
  bool _highContrast = false;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      if (await _api.hasSession()) {
        final response = await _api.currentProfile();
        _profile = response;
        try {
          final settings = await _api.getSettings();
          if (settings['fontSizeScale'] != null) {
            _textScale = (settings['fontSizeScale'] as num).toDouble();
          }
          if (settings['highContrast'] != null) {
            _highContrast = settings['highContrast'] as bool;
          }
        } catch (_) {}
      }
    } catch (_) {
      // Keep stored token in case of temporary offline status
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _activate(Map<String, dynamic> profile) async {
    try {
      final settings = await _api.getSettings();
      _textScale = (settings['fontSizeScale'] as num?)?.toDouble() ?? 1.0;
      _highContrast = settings['highContrast'] as bool? ?? false;
    } catch (_) {
      _textScale = 1.0;
      _highContrast = false;
    }
    if (!mounted) return;
    setState(() => _profile = profile);
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => DashboardScreen(
          api: _api,
          profile: profile,
          textScale: _textScale,
          highContrast: _highContrast,
          onTextScaleChanged: (value) => setState(() => _textScale = value),
          onHighContrastChanged: (value) => setState(() => _highContrast = value),
          onProfileChanged: (value) => setState(() => _profile = value),
          onSignOut: _signOut,
        ),
      ),
      (_) => false,
    );
  }

  Future<void> _signOut() async {
    await _api.logout();
    if (!mounted) return;
    setState(() { _profile = null; _textScale = 1.0; _highContrast = false; });
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => WelcomeScreen(api: _api, onSignedIn: _activate),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Conecta+',
      debugShowCheckedModeBanner: false,
      theme: _highContrast ? MobileTheme.highContrastTheme() : MobileTheme.lightTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(_textScale),
        ),
        child: child ?? SizedBox.shrink(),
      ),
      home: _restoring
          ? Scaffold(body: Center(child: CircularProgressIndicator()))
          : _profile == null
              ? WelcomeScreen(api: _api, onSignedIn: _activate)
              : DashboardScreen(
                  api: _api,
                  profile: _profile!,
                  textScale: _textScale,
                  highContrast: _highContrast,
                  onTextScaleChanged: (value) => setState(() => _textScale = value),
                  onHighContrastChanged: (value) => setState(() => _highContrast = value),
                  onProfileChanged: (value) => setState(() => _profile = value),
                  onSignOut: _signOut,
                ),
    );
  }
}

// ---------------------------------------------------------------------------
// WELCOME SCREEN
// ---------------------------------------------------------------------------
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.api,
    required this.onSignedIn,
  });

  final ApiClient api;
  final ValueChanged<Map<String, dynamic>> onSignedIn;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          BrandMark(size: 80),
                          SizedBox(height: 14),
                          BrandWordmark(fontSize: 36),
                          SizedBox(height: 24),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.asset('assets/design/02-boas-vindas.jpg', height: 270, width: double.infinity, fit: BoxFit.cover, alignment: Alignment(0, -0.55), semanticLabel: 'Pessoa usando um celular, fotografia ilustrativa'),
                          ),
                          SizedBox(height: 20),
                          Text('Novas conexões. Novas possibilidades.', textAlign: TextAlign.center, style: TextStyle(fontSize: 30, height: 1.15, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
                          SizedBox(height: 20),
                          Text(
                            'Conexões de conhecimento, troca mútua e amizade entre pessoas 50+ em Sergipe.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontSize: 16,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          ElevatedButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RegisterScreen(
                                  api: api,
                                  onSignedIn: onSignedIn,
                                ),
                              ),
                            ),
                            child: Text('Criar minha conta'),
                          ),
                          SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => LoginScreen(
                                  api: api,
                                  onSignedIn: onSignedIn,
                                ),
                              ),
                            ),
                            icon: Icon(Icons.login_rounded),
                            label: Text('Já tenho uma conta'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: Size.fromHeight(52),
                              foregroundColor: MobileColors.teal,
                              side: BorderSide(color: Theme.of(context).colorScheme.primary),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

// ---------------------------------------------------------------------------
// REGISTER SCREEN
// ---------------------------------------------------------------------------
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.api,
    required this.onSignedIn,
  });

  final ApiClient api;
  final ValueChanged<Map<String, dynamic>> onSignedIn;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _city = TextEditingController(text: 'Aracaju');
  DateTime? _birthDate;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 55, now.month, now.day),
      firstDate: DateTime(1920),
      lastDate: DateTime(now.year - 50, now.month, now.day),
      helpText: 'O Conecta+ é dedicado a pessoas com 50 anos ou mais',
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate() || _birthDate == null) {
      setState(() => _error = _birthDate == null ? 'Informe sua data de nascimento (mínimo 50 anos).' : null);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await widget.api.register(
        email: _email.text.trim(),
        password: _password.text,
        fullName: _name.text.trim(),
        birthDate: _birthDate!,
        city: _city.text.trim(),
      );
      final profile = response['profile'] is Map<String, dynamic>
          ? response['profile'] as Map<String, dynamic>
          : <String, dynamic>{};
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ProfileSetupScreen(
            api: widget.api,
            initialProfile: profile,
            onCompleted: widget.onSignedIn,
          ),
        ),
      );
    } on ApiException catch (error) {
      setState(() => _error = error.message);
    } catch (_) {
      setState(() => _error = 'Não foi possível completar o cadastro. Tente novamente.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Criar conta')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(22),
            children: [
              StepLabel('Etapa 1 de 2 · Seus dados pessoais'),
              SizedBox(height: 20),
              Text('Nome completo', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(hintText: 'Como podemos chamar você?'),
                validator: (val) => val == null || val.trim().isEmpty ? 'Informe seu nome.' : null,
              ),
              SizedBox(height: 14),
              Text('E-mail', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(hintText: 'seu@email.com'),
                validator: (val) => val == null || !val.contains('@') ? 'Informe um e-mail válido.' : null,
              ),
              SizedBox(height: 14),
              Text('Senha', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(hintText: 'Mínimo de 8 caracteres'),
                validator: (val) => val == null || val.length < 6 ? 'Mínimo de 8 caracteres.' : null,
              ),
              SizedBox(height: 14),
              Text('Data de nascimento', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: _pickBirthDate,
                icon: Icon(Icons.calendar_month_outlined),
                label: Text(_birthDate == null
                    ? 'Selecionar data'
                    : '${_birthDate!.day.toString().padLeft(2, '0')}/${_birthDate!.month.toString().padLeft(2, '0')}/${_birthDate!.year}'),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size.fromHeight(50),
                  side: BorderSide(color: Theme.of(context).colorScheme.outline),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              SizedBox(height: 14),
              Text('Cidade em Sergipe', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              TextFormField(
                controller: _city,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(hintText: 'Ex.: Aracaju, São Cristóvão...'),
                validator: (val) => val == null || val.trim().isEmpty ? 'Informe sua cidade.' : null,
              ),
              if (_error != null) ...[
                SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600)),
              ],
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _busy ? null : _register,
                child: _busy
                    ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text('Continuar para o perfil'),
              ),
            ],
          ),
        ),
      );
}

// ---------------------------------------------------------------------------
// LOGIN SCREEN
// ---------------------------------------------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.api,
    required this.onSignedIn,
  });

  final ApiClient api;
  final ValueChanged<Map<String, dynamic>> onSignedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _showForgotPasswordSheet() async {
    final emailController = TextEditingController(text: _email.text.trim());
    final codeController = TextEditingController();
    final newPassController = TextEditingController();
    int step = 1;
    String? localError;
    String? localMsg;
    bool localBusy = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recuperação de Senha',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                step == 1
                    ? 'Informe seu e-mail cadastrado para gerar o código de redefinição.'
                    : 'Insira o código recebido por e-mail e defina sua nova senha.',
                style: TextStyle(fontSize: 15, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              if (localError != null) ...[
                SizedBox(height: 12),
                Text(localError!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600)),
              ],
              if (localMsg != null) ...[
                SizedBox(height: 12),
                Text(localMsg!, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
              ],
              SizedBox(height: 16),
              if (step == 1) ...[
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'E-mail cadastrado',
                    hintText: 'seu@email.com',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: localBusy
                      ? null
                      : () async {
                          if (!emailController.text.contains('@')) {
                            setModalState(() => localError = 'Informe um e-mail válido.');
                            return;
                          }
                          setModalState(() {
                            localBusy = true;
                            localError = null;
                          });
                          try {
                            final res = await widget.api.forgotPassword(emailController.text.trim());
                            setModalState(() {
                              step = 2;
                              localMsg = res['message']?.toString() ?? 'Código gerado com sucesso.';
                            });
                          } catch (e) {
                            setModalState(() => localError = e.toString());
                          } finally {
                            setModalState(() => localBusy = false);
                          }
                        },
                  child: localBusy
                      ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text('Gerar código'),
                ),
              ] else ...[
                TextFormField(
                  controller: codeController,
                  decoration: InputDecoration(
                    labelText: 'Código recebido por e-mail',
                    hintText: 'Cole o código recebido',
                    prefixIcon: Icon(Icons.pin_rounded),
                  ),
                ),
                SizedBox(height: 14),
                TextFormField(
                  controller: newPassController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Nova senha',
                    hintText: 'Mínimo de 8 caracteres',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: localBusy
                      ? null
                      : () async {
                          if (newPassController.text.length < 8) {
                            setModalState(() => localError = 'A nova senha deve ter no mínimo 8 caracteres.');
                            return;
                          }
                          setModalState(() {
                            localBusy = true;
                            localError = null;
                          });
                          try {
                            await widget.api.resetPassword(
                              email: emailController.text.trim(),
                              resetCode: codeController.text.trim(),
                              newPassword: newPassController.text,
                            );
                            if (ctx.mounted) {
                              Navigator.of(ctx).pop();
                            }
                            if (mounted) {
                              setState(() {
                                _email.text = emailController.text.trim();
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Senha redefinida com sucesso! Faça login com a nova senha.'),
                                  backgroundColor: MobileColors.teal,
                                ),
                              );
                            }
                          } catch (e) {
                            setModalState(() => localError = e.toString());
                          } finally {
                            setModalState(() => localBusy = false);
                          }
                        },
                  child: localBusy
                      ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text('Redefinir senha'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await widget.api.login(email: _email.text.trim(), password: _password.text);
      final profile = response['profile'] is Map<String, dynamic>
          ? response['profile'] as Map<String, dynamic>
          : <String, dynamic>{};
      widget.onSignedIn(profile);
    } on ApiException catch (error) {
      setState(() => _error = error.message);
    } catch (_) {
      setState(() => _error = 'Falha ao autenticar. Verifique suas credenciais.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Entrar no Conecta+')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(22),
            children: [
              SizedBox(height: 10),
              BrandWordmark(fontSize: 28),
              SizedBox(height: 8),
              Text('Que bom ter você de volta!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              SizedBox(height: 24),
              Text('E-mail', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(hintText: 'seu@email.com'),
                validator: (val) => val == null || !val.contains('@') ? 'Informe seu e-mail.' : null,
              ),
              SizedBox(height: 14),
              Text('Senha', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(hintText: 'Sua senha'),
                validator: (val) => val == null || val.isEmpty ? 'Informe sua senha.' : null,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _showForgotPasswordSheet,
                  child: Text(
                    'Esqueceu sua senha?',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600)),
              ],
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _busy ? null : _login,
                child: _busy
                    ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text('Entrar'),
              ),
            ],
          ),
        ),
      );
}

// ---------------------------------------------------------------------------
// ONBOARDING PROFILE SETUP SCREEN
// ---------------------------------------------------------------------------
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    super.key,
    required this.api,
    required this.initialProfile,
    required this.onCompleted,
  });

  final ApiClient api;
  final Map<String, dynamic> initialProfile;
  final ValueChanged<Map<String, dynamic>> onCompleted;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  static const _topics = [
    'Costura', 'Culinária', 'Informática', 'Artesanato', 'Música', 'Jardinagem',
    'Reparos', 'Idiomas', 'Fotografia', 'Leitura', 'Esportes',
  ];
  final _bio = TextEditingController();
  final _skillInput = TextEditingController();
  final _needInput = TextEditingController();
  late final Set<String> _skills;
  late final Set<String> _needs;
  late final Set<String> _interests;
  String _goal = 'LEARN';
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _skills = {...?_stringList(widget.initialProfile['skillsOffered'])};
    _needs = {...?_stringList(widget.initialProfile['needs'])};
    _interests = {...?_stringList(widget.initialProfile['interests'])};
    _bio.text = widget.initialProfile['bio']?.toString() ?? '';
    _goal = widget.initialProfile['connectionGoal']?.toString() ?? 'LEARN';
  }

  @override
  void dispose() {
    _bio.dispose();
    _skillInput.dispose();
    _needInput.dispose();
    super.dispose();
  }

  void _addValue(TextEditingController controller, Set<String> values) {
    final value = controller.text.trim();
    if (value.isEmpty) return;
    setState(() {
      values.add(value);
      controller.clear();
    });
  }

  Future<void> _save() async {
    _addValue(_skillInput, _skills);
    _addValue(_needInput, _needs);
    if (_skills.isEmpty && _needs.isEmpty) {
      setState(() => _error = 'Adicione pelo menos uma habilidade ou necessidade.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final profile = await widget.api.updateProfile({
        'fullName': widget.initialProfile['fullName'],
        'birthDate': widget.initialProfile['birthDate'],
        'city': widget.initialProfile['city'],
        'state': widget.initialProfile['state'] ?? 'SE',
        'bio': _bio.text.trim(),
        'connectionGoal': _goal,
        'skillsOffered': _skills.toList(),
        'needs': _needs.toList(),
        'interests': _interests.toList(),
      });
      widget.onCompleted(profile);
    } on ApiException catch (error) {
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Seu perfil')),
        body: ListView(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 26),
          children: [
            StepLabel('2 de 2 · O que você sabe e procura'),
            SizedBox(height: 12),
            Text('Uma habilidade e uma necessidade ajudam a encontrar pessoas com afinidades.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.4)),
            SizedBox(height: 18),
            Text('O que você pode ensinar ou oferecer?', style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            _TagEditor(
              controller: _skillInput,
              values: _skills,
              onAdd: () => _addValue(_skillInput, _skills),
              onRemove: (value) => setState(() => _skills.remove(value)),
              hint: 'Ex.: conserto de celular',
            ),
            SizedBox(height: 16),
            Text('O que você quer aprender ou precisa?', style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            _TagEditor(
              controller: _needInput,
              values: _needs,
              onAdd: () => _addValue(_needInput, _needs),
              onRemove: (value) => setState(() => _needs.remove(value)),
              hint: 'Ex.: aprender a usar computador',
            ),
            SizedBox(height: 18),
            Text('Interesses', style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _topics.map((topic) {
                final selected = _interests.contains(topic);
                return FilterChip(
                  label: Text(topic),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (value) => setState(() => value ? _interests.add(topic) : _interests.remove(topic)),
                  selectedColor: MobileColors.teal,
                  backgroundColor: Colors.white,
                  side: BorderSide(color: selected ? MobileColors.teal : MobileColors.line),
                  labelStyle: TextStyle(color: selected ? Colors.white : MobileColors.ink, fontWeight: FontWeight.w600),
                );
              }).toList(),
            ),
            SizedBox(height: 16),
            Text('Como prefere se conectar?', style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'LEARN', label: Text('Aprender')),
                ButtonSegment(value: 'TEACH', label: Text('Ensinar')),
                ButtonSegment(value: 'BOTH', label: Text('Trocar')),
              ],
              selected: {_goal},
              onSelectionChanged: (selection) => setState(() => _goal = selection.first),
            ),
            SizedBox(height: 18),
            Text('Uma breve apresentação (opcional)', style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            TextField(controller: _bio, maxLength: 600, maxLines: 3, decoration: InputDecoration(hintText: 'Conte um pouco sobre você.')),
            if (_error != null) ...[
              SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600)),
            ],
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text('Encontrar conexões'),
            ),
          ],
        ),
      );
}

class _TagEditor extends StatelessWidget {
  const _TagEditor({
    required this.controller,
    required this.values,
    required this.onAdd,
    required this.onRemove,
    required this.hint,
  });

  final TextEditingController controller;
  final Set<String> values;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;
  final String hint;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onSubmitted: (_) => onAdd(),
                  decoration: InputDecoration(hintText: hint),
                ),
              ),
              IconButton.filledTonal(
                onPressed: onAdd,
                tooltip: 'Adicionar',
                icon: Icon(Icons.add_rounded),
              ),
            ],
          ),
          if (values.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: values
                  .map((value) => InputChip(
                        label: Text(value),
                        onDeleted: () => onRemove(value),
                      ))
                  .toList(),
            ),
        ],
      );
}

List<String>? _stringList(dynamic value) => value is List ? value.whereType<String>().toList() : null;

// ---------------------------------------------------------------------------
// DASHBOARD SCREEN (MAIN HUB WITH 5 TABS)
// ---------------------------------------------------------------------------
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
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
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  List<String> _extractList(dynamic value) {
    if (value is List) return value.whereType<String>().toList();
    if (value is String && value.isNotEmpty) {
      return value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    return [];
  }

  void _openChat(Map<String, dynamic> connection) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          api: widget.api,
          connection: connection,
          currentUserId: widget.profile['userId']?.toString() ?? widget.profile['id']?.toString() ?? '',
        ),
      ),
    );
  }

  void _onRequestConnectionFromExplore(Map<String, dynamic> user) {
    // switch to connections tab or show feedback
  }

  @override
  Widget build(BuildContext context) {
    final interests = _extractList(widget.profile['interests']);

    final tabs = [
      MatchesTab(
        api: widget.api,
        interests: interests,
      ),
      ExploreTab(
        api: widget.api,
        onRequestConnection: _onRequestConnectionFromExplore,
        active: _currentIndex == 1,
      ),
      ConnectionsTab(
        api: widget.api,
        onOpenChat: _openChat,
        active: _currentIndex == 2,
      ),
      ChatsTab(
        api: widget.api,
        onOpenChat: _openChat,
        active: _currentIndex == 3,
      ),
      ProfileTab(
        api: widget.api,
        profile: widget.profile,
        textScale: widget.textScale,
        highContrast: widget.highContrast,
        onTextScaleChanged: widget.onTextScaleChanged,
        onHighContrastChanged: widget.onHighContrastChanged,
        onProfileChanged: widget.onProfileChanged,
        onSignOut: widget.onSignOut,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(mainAxisSize: MainAxisSize.min, children: [BrandMark(size: 32), SizedBox(width: 8), Flexible(child: BrandWordmark(fontSize: 22))]),
        actions: [
          IconButton(
            tooltip: 'Favoritos',
            icon: Icon(Icons.bookmark_outline),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FavoritesScreen(api: widget.api))),
          ),
          IconButton(
            tooltip: 'Notificações',
            icon: Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => NotificationsScreen(api: widget.api),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Configurações',
            icon: Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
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
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: tabs,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline_rounded),
            selectedIcon: Icon(Icons.lightbulb_rounded),
            label: 'Sugestões',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Conexões',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Conversas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
