import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../App/app_theme.dart';
import '../../../Core/auth/auth_repository.dart';
import '../../../Core/di/service_locator.dart';
import 'auth_frame.dart';

class RecoveryPage extends StatefulWidget {
  const RecoveryPage({super.key});
  @override
  State<RecoveryPage> createState() => _RecoveryPageState();
}

class _RecoveryPageState extends State<RecoveryPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() { _email.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() { _loading = true; _error = null; });
    try {
      await sl<AuthRepository>().recoverPassword(_email.text.trim());
      if (mounted) setState(() => _sent = true);
    } catch (_) {
      setState(() => _error = 'Não foi possível enviar a solicitação agora. Tente novamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthFrame(
        child: _sent
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.mark_email_read_outlined, size: 52, color: AppTheme.moss),
                  const SizedBox(height: 18),
                  Text('Verifique seu e-mail', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  const Text('Se existir uma conta com esse endereço, enviaremos as instruções para recuperar o acesso.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF5C665D), height: 1.5)),
                  const SizedBox(height: 24),
                  SizedBox(height: 50, child: OutlinedButton(onPressed: () => context.go('/login'), child: const Text('Voltar para entrar'))),
                ],
              )
            : Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Recupere seu acesso', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    const Text('Informe o e-mail usado no cadastro. Enviaremos as instruções caso ele esteja vinculado a uma conta.', style: TextStyle(color: Color(0xFF5C665D), height: 1.5)),
                    const SizedBox(height: 26),
                    TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email], decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.alternate_email_rounded)), validator: (value) => value == null || !value.contains('@') ? 'Informe um e-mail válido.' : null),
                    if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: const TextStyle(color: AppTheme.danger))],
                    const SizedBox(height: 20),
                    SizedBox(height: 52, child: FilledButton(onPressed: _loading ? null : _submit, child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Enviar instruções'))),
                    const SizedBox(height: 14),
                    TextButton(onPressed: () => context.go('/login'), child: const Text('Voltar para entrar')),
                  ],
                ),
              ),
      );
}
