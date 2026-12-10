import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../App/app_theme.dart';
import '../../../Core/auth/auth_repository.dart';
import '../../../Core/di/service_locator.dart';
import 'auth_frame.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});
  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _acceptedTerms = false;
  bool _loading = false;
  bool _created = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || !_acceptedTerms || _loading) {
      if (!_acceptedTerms) setState(() => _error = 'É necessário aceitar os termos para criar a conta.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await sl<AuthRepository>().register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        termsVersion: AuthRepository.termsVersion,
      );
      if (mounted) {
        _password.clear();
        _confirmPassword.clear();
        setState(() => _created = true);
      }
    } catch (_) {
      setState(() => _error = 'Não foi possível concluir o cadastro agora. Confira os dados e tente novamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthFrame(child: _created ? _success(context) : _form(context));

  Widget _form(BuildContext context) => Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Abra sua conta', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppTheme.black, fontWeight: FontWeight.w700, letterSpacing: -.5)),
            const SizedBox(height: 8),
            const Text('Comece organizando a rotina financeira da sua empresa.', style: TextStyle(color: Color(0xFF5C665D), height: 1.5)),
            const SizedBox(height: 26),
            TextFormField(controller: _name, textCapitalization: TextCapitalization.words, autofillHints: const [AutofillHints.name], decoration: const InputDecoration(labelText: 'Seu nome', prefixIcon: Icon(Icons.person_outline_rounded)), validator: (v) => v == null || v.trim().length < 2 ? 'Informe seu nome.' : null),
            const SizedBox(height: 14),
            TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email], decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.alternate_email_rounded)), validator: (v) => v == null || !v.contains('@') ? 'Informe um e-mail válido.' : null),
            const SizedBox(height: 14),
            TextFormField(controller: _password, obscureText: true, autofillHints: const [AutofillHints.newPassword], decoration: const InputDecoration(labelText: 'Crie uma senha', helperText: 'Use pelo menos 15 caracteres.'), validator: (v) => v == null || v.length < 15 ? 'A senha precisa ter pelo menos 15 caracteres.' : null),
            const SizedBox(height: 14),
            TextFormField(controller: _confirmPassword, obscureText: true, decoration: const InputDecoration(labelText: 'Confirme sua senha'), validator: (v) => v != _password.text ? 'As senhas não conferem.' : null),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _acceptedTerms,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (value) => setState(() { _acceptedTerms = value ?? false; if (_acceptedTerms) _error = null; }),
              title: const Text('Li e aceito os Termos de Uso e a Política de Privacidade.', style: TextStyle(fontSize: 13, height: 1.4)),
            ),
            if (_error != null) ...[const SizedBox(height: 4), _MessageBox(text: _error!, isError: true)],
            const SizedBox(height: 14),
            SizedBox(height: 52, child: FilledButton(onPressed: _loading ? null : _submit, child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Criar conta'))),
            const SizedBox(height: 18),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('Já tem uma conta? '), TextButton(onPressed: () => context.go('/login'), child: const Text('Entrar'))]),
          ],
        ),
      );

  Widget _success(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.mark_email_read_outlined, color: AppTheme.moss, size: 54),
          const SizedBox(height: 18),
          Text('Confira seu e-mail', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          const Text('Se o cadastro puder ser concluído, enviaremos as instruções de confirmação para o endereço informado.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF5C665D), height: 1.5)),
          const SizedBox(height: 24),
          SizedBox(height: 50, child: FilledButton(onPressed: () => context.go('/login'), child: const Text('Voltar para entrar'))),
        ],
      );
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.text, required this.isError});
  final String text;
  final bool isError;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isError ? const Color(0xFFFFF0EF) : const Color(0xFFEAF1E9), borderRadius: BorderRadius.circular(10)), child: Row(children: [Icon(isError ? Icons.error_outline : Icons.check_circle_outline, size: 19, color: isError ? AppTheme.danger : AppTheme.moss), const SizedBox(width: 8), Expanded(child: Text(text, style: TextStyle(color: isError ? AppTheme.danger : AppTheme.moss, fontSize: 13)))]));
}
