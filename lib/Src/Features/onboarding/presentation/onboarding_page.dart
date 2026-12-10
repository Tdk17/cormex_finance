import 'package:flutter/material.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/api/http_manager.dart';
import '../../../Core/auth/session.dart';
import '../../../Core/di/service_locator.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({required this.onCreated, super.key});
  final ValueChanged<Session> onCreated;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _name = TextEditingController();
  String _segment = 'beleza';
  bool _saving = false;
  String? _error;

  @override
  void dispose() { _name.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Configurar empresa')),
        body: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Card(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Vamos preparar seu espaço', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text('Escolha um modelo inicial. Ele pode ser alterado sem apagar seu histórico.'),
              const SizedBox(height: 20),
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nome da empresa')),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _segment,
                decoration: const InputDecoration(labelText: 'Atividade'),
                items: const [
                  DropdownMenuItem(value: 'beleza', child: Text('Beleza')),
                  DropdownMenuItem(value: 'barbearia', child: Text('Barbearia')),
                  DropdownMenuItem(value: 'jardinagem', child: Text('Jardinagem')),
                  DropdownMenuItem(value: 'construcao', child: Text('Construção')),
                ],
                onChanged: (value) { if (value != null) setState(() => _segment = value); },
              ),
              if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: const TextStyle(color: Color(0xFFB42318)))],
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: FilledButton(onPressed: _saving ? null : _create, child: Text(_saving ? 'Salvando…' : 'Continuar'))),
              const SizedBox(height: 8),
              const Text('A empresa só será criada após confirmação do backend.', style: TextStyle(fontSize: 12)),
            ]),
          )),
        )),
      );

  Future<void> _create() async {
    if (_name.text.trim().isEmpty || _saving) { setState(() => _error = 'Informe o nome da empresa.'); return; }
    setState(() { _saving = true; _error = null; });
    try {
      final data = await sl<HttpManager>().postFunction(Endpoints.onboardingCreate, {'name': _name.text.trim(), 'segment': _segment});
      widget.onCreated(Session(userId: '', companyId: data['companyId']?.toString(), companyName: data['companyName']?.toString()));
    } catch (_) {
      setState(() => _error = 'Não foi possível salvar. Tente novamente.');
    } finally { if (mounted) setState(() => _saving = false); }
  }
}
