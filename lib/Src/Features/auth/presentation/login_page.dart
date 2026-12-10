import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../App/app_theme.dart';
import '../../../Core/auth/auth_repository.dart';
import '../../../Core/auth/session.dart';
import '../../../Core/di/service_locator.dart';
import 'auth_frame.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({required this.onLogin, super.key});
  final ValueChanged<Session> onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() { _loading = true; _error = null; });
    try {
      final session = await sl<AuthRepository>().login(_email.text.trim(), _password.text);
      widget.onLogin(session);
    } catch (_) {
      setState(() => _error = 'Não foi possível entrar. Confira seus dados ou tente novamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthFrame(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Bem-vindo de volta', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppTheme.black, fontWeight: FontWeight.w700, letterSpacing: -.5)),
              const SizedBox(height: 8),
              const Text('Acesse sua conta para acompanhar o seu negócio.', style: TextStyle(color: Color(0xFF5C665D), height: 1.5)),
              const SizedBox(height: 30),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.alternate_email_rounded)),
                validator: (value) => value == null || !value.contains('@') ? 'Informe um e-mail válido.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Senha',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(tooltip: _hidePassword ? 'Mostrar senha' : 'Ocultar senha', onPressed: () => setState(() => _hidePassword = !_hidePassword), icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined)),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Informe sua senha.' : null,
              ),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => context.go('/recuperar'), child: const Text('Esqueci minha senha'))),
              if (_error != null) ...[
                const SizedBox(height: 4),
                _InlineError(message: _error!),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),
              SizedBox(height: 52, child: FilledButton(onPressed: _loading ? null : _submit, child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Entrar na minha conta'))),
              const SizedBox(height: 26),
              Row(children: const [Expanded(child: Divider()), Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('PRIMEIRO ACESSO?', style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: Color(0xFF737C74), fontWeight: FontWeight.w700))), Expanded(child: Divider())]),
              const SizedBox(height: 14),
              SizedBox(height: 50, child: OutlinedButton.icon(onPressed: () => context.go('/cadastro'), icon: const Icon(Icons.person_add_alt_1_rounded), label: const Text('Criar minha conta'))),
              const SizedBox(height: 24),
              const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.verified_user_outlined, size: 16, color: AppTheme.moss), SizedBox(width: 8), Text('Acesso protegido e separado por empresa', style: TextStyle(fontSize: 12, color: Color(0xFF687269)))]),
            ],
          ),
        ),
      );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF0EF), borderRadius: BorderRadius.circular(10)), child: Row(children: [const Icon(Icons.error_outline, color: AppTheme.danger, size: 19), const SizedBox(width: 8), Expanded(child: Text(message, style: const TextStyle(color: AppTheme.danger, fontSize: 13)))]));
}
