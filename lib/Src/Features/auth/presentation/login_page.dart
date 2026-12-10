import 'package:flutter/material.dart';
import '../../../Core/auth/auth_repository.dart';
import '../../../Core/di/service_locator.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({required this.onLogin, super.key});
  final ValueChanged<dynamic> onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final session = await sl<AuthRepository>().login(_email.text.trim(), _password.text);
      widget.onLogin(session);
    } catch (_) {
      setState(() => _error = 'Não foi possível entrar. Confira os dados ou tente novamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.account_balance_wallet_outlined, size: 42, color: Color(0xFF354C36)),
                      const SizedBox(height: 12),
                      const Text('CormeX Finance Pay', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      const Text('Entre para acessar sua empresa', textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.username],
                        decoration: const InputDecoration(labelText: 'E-mail'),
                        validator: (value) => value == null || !value.contains('@') ? 'Informe um e-mail válido.' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _password,
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        decoration: const InputDecoration(labelText: 'Senha'),
                        validator: (value) => value == null || value.isEmpty ? 'Informe sua senha.' : null,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: const TextStyle(color: Color(0xFFB42318))),
                      ],
                      const SizedBox(height: 18),
                      FilledButton(onPressed: _loading ? null : _submit, child: Text(_loading ? 'Entrando…' : 'Entrar')),
                      TextButton(onPressed: () {}, child: const Text('Esqueci minha senha')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
