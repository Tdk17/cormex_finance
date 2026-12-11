import 'package:flutter/material.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/api/http_manager.dart';
import '../../../Core/di/service_locator.dart';

class FiscalGuidePage extends StatefulWidget {
  const FiscalGuidePage({super.key});
  @override
  State<FiscalGuidePage> createState() => _FiscalGuidePageState();
}

class _FiscalGuidePageState extends State<FiscalGuidePage> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; _data = null; });
    try {
      final value = await sl<HttpManager>().postFunction(Endpoints.fiscalGuide);
      if (!mounted) return;
      setState(() => _data = value);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Não foi possível conectar ao serviço fiscal.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _label(String? value) => (value ?? 'nao_sei').replaceAll('_', ' ');
  String _status(String? value) => switch (value) {
    'revisao_contabil' => 'Revisão contábil',
    'depende_integracao' => 'Integração pendente',
    _ => 'Orientação',
  };

  @override
  Widget build(BuildContext context) {
    final data = _data;
    final guidance = data?['guidance'] is List
        ? (data!['guidance'] as List).whereType<Map>().toList()
        : <Map>[];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.calculate_outlined),
          const SizedBox(width: 12),
          Expanded(child: Text('Meus tributos', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700))),
          IconButton(tooltip: 'Atualizar', onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh)),
        ]),
        const SizedBox(height: 8),
        const Text('Entenda as mudanças de 2027 e o que precisa revisar no seu negócio.'),
        const SizedBox(height: 16),
        if (_loading) const Center(child: CircularProgressIndicator()),
        if (_error != null) Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_error!), TextButton(onPressed: _load, child: const Text('Tentar novamente')),
        ]))),
        if (!_loading && _error == null && data != null) ...[
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Perfil informado: ${_label(data['profile']?.toString())}', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Regime: ${_label(data['regime']?.toString())}'),
            const SizedBox(height: 6),
            const Text('Emissão e enquadramento ainda requerem validação. Nenhum imposto foi apurado.'),
            const SizedBox(height: 6),
            Text('Referência revisada em ${data['reviewedAt'] ?? '—'} • versão ${data['version'] ?? '—'}'),
          ]))),
          if (guidance.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('Nenhuma orientação recebida. Atualize a consulta.')),
          for (final item in guidance) Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item['title']?.toString() ?? '', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(_status(item['status']?.toString()), style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 8),
            Text(item['detail']?.toString() ?? ''),
            const SizedBox(height: 8),
            SelectableText('Fonte oficial: ${item['source'] ?? ''}', style: Theme.of(context).textTheme.bodySmall),
          ]))),
        ],
      ]),
    );
  }
}
