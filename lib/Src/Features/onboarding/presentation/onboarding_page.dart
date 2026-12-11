import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../App/app_theme.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/api/http_manager.dart';
import '../../../Core/auth/auth_repository.dart';
import '../../../Core/auth/session.dart';
import '../../../Core/di/service_locator.dart';

class OnboardingDraft {
  String name = '', taxId = '', legalName = '', postalCode = '', municipality = '';
  String taxpayerProfile = 'nao_sei', activityDescription = '';
  String segment = 'outros', hiringModel = 'por_servico', billingMode = 'servico', billingPeriod = 'mensal';
  String defaultAmount = '', fiscalRegime = 'nao_sei';
  final Set<String> secondaryActivities = {};
  bool fiscalEnabled = false;

  Map<String, dynamic> toApi() {
    final parsed = double.tryParse(defaultAmount.replaceAll('.', '').replaceAll(',', '.'));
    return {
      'name': name.trim(), 'segment': segment, 'activityDescription': activityDescription.trim(), 'taxpayerProfile': taxpayerProfile, 'taxId': taxId.trim().toUpperCase().replaceAll(RegExp(r'[.\s/\-]'), ''), 'legalName': legalName.trim(),
      'postalCode': _digits(postalCode), 'municipality': municipality.trim(), 'hiringModel': hiringModel,
      'billingMode': billingMode, 'billingPeriod': billingPeriod,
      'defaultAmountCents': parsed == null ? 0 : (parsed * 100).round(),
      'fiscalRegime': fiscalRegime, 'fiscalSetupRequested': fiscalEnabled,
      'secondaryActivities': secondaryActivities.toList(),
    };
  }
  static String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({required this.onCreated, this.initialStep = 0, this.draft, super.key});
  final ValueChanged<Session> onCreated;
  final int initialStep;
  final OnboardingDraft? draft;
  static const routePaths = ['/onboarding/empresa', '/onboarding/atividade', '/onboarding/cobranca', '/onboarding/fiscal', '/onboarding/primeiro-registro'];

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late final OnboardingDraft _draft = widget.draft ?? OnboardingDraft();
  late final int _step = widget.initialStep.clamp(0, 4).toInt();
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _fields = {};
  bool _saving = false;
  String? _error;
  static const _titles = ['Seu cadastro', 'Sua atividade', 'Como você recebe', 'Configuração fiscal', 'Revisar cadastro'];
  static const _subtitles = ['Conte para a gente o básico. Você pode completar os dados depois.', 'Escolha um modelo que combine com seu trabalho.', 'Defina como costuma cobrar pelos seus serviços.', 'Configure a parte fiscal ou deixe para revisar com seu contador.', 'Confirme seus dados reais antes de abrir seu espaço de trabalho.'];

  @override
  void initState() {
    super.initState();
    for (final entry in {
      'name': _draft.name, 'taxId': _draft.taxId, 'legalName': _draft.legalName, 'postalCode': _draft.postalCode,
      'municipality': _draft.municipality, 'defaultAmount': _draft.defaultAmount,
      'activityDescription': _draft.activityDescription,
    }.entries) { _fields[entry.key] = TextEditingController(text: entry.value); }
  }

  @override
  void dispose() { for (final field in _fields.values) { field.dispose(); } super.dispose(); }
  TextEditingController _field(String key) => _fields[key]!;

  void _read() {
    _draft.name = _field('name').text; _draft.taxId = _field('taxId').text; _draft.legalName = _field('legalName').text;
    _draft.postalCode = _field('postalCode').text; _draft.municipality = _field('municipality').text;
    _draft.defaultAmount = _field('defaultAmount').text; _draft.activityDescription = _field('activityDescription').text;
  }

  void _next() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _read();
    if (_step < 4) { context.go(OnboardingPage.routePaths[_step + 1], extra: _draft); } else { _create(); }
  }
  void _back() { _read(); if (_step > 0) context.go(OnboardingPage.routePaths[_step - 1], extra: _draft); }

  Future<void> _create() async {
    if (_saving) return;
    setState(() { _saving = true; _error = null; });
    try {
      await sl<HttpManager>().postFunction(Endpoints.onboardingCreate, _draft.toApi());
      final session = await sl<AuthRepository>().restore();
      if (session == null || session.companyId == null) throw StateError('Sessão da empresa ainda não atualizada.');
      widget.onCreated(session);
    } catch (_) {
      if (mounted) setState(() => _error = 'Não foi possível concluir. Seus dados continuam nesta etapa; tente novamente.');
    } finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppTheme.canvas,
        body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Row(children: [Icon(Icons.account_balance_wallet_rounded, color: AppTheme.moss, size: 28), SizedBox(width: 10), Text('CormeX Finance Pay', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700))]),
            const SizedBox(height: 28),
            Text('CONFIGURAÇÃO INICIAL  •  ${_step + 1} DE 5', style: const TextStyle(fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w700, color: AppTheme.moss)),
            const SizedBox(height: 10), ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: (_step + 1) / 5, minHeight: 7, backgroundColor: AppTheme.border, color: AppTheme.moss)),
            const SizedBox(height: 22),
            Card(child: Padding(padding: const EdgeInsets.all(24), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(_titles[_step], style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6), Text(_subtitles[_step], style: const TextStyle(color: Color(0xFF5C665D), height: 1.45)), const SizedBox(height: 22),
              _content(),
              if (_error != null) ...[const SizedBox(height: 16), _InfoBox(text: _error!, error: true)],
              const SizedBox(height: 22),
              Row(children: [if (_step > 0) OutlinedButton.icon(onPressed: _saving ? null : _back, icon: const Icon(Icons.arrow_back), label: const Text('Voltar')), const Spacer(), FilledButton.icon(onPressed: _saving ? null : _next, icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Icon(_step == 4 ? Icons.check_rounded : Icons.arrow_forward_rounded), label: Text(_saving ? 'Salvando…' : _step == 4 ? 'Concluir configuração' : 'Continuar'))]),
            ])))),
            const SizedBox(height: 14), const Text('O onboarding não emite notas nem cria cobranças reais. A emissão fiscal fica bloqueada até validar conexão e autorização.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Color(0xFF687269), height: 1.5)),
          ]),
        )))),
      );

  Widget _content() => switch (_step) { 0 => _company(), 1 => _activity(), 2 => _billing(), 3 => _fiscal(), _ => _review() };

  Widget _company() => Column(children: [
    TextFormField(controller: _field('name'), textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Seu nome ou nome do negócio *', prefixIcon: Icon(Icons.business_outlined)), validator: (v) => v == null || v.trim().length < 2 ? 'Informe o nome do negócio ou o seu nome.' : null),
    const SizedBox(height: 14), DropdownButtonFormField<String>(initialValue: _draft.taxpayerProfile, isExpanded: true, decoration: const InputDecoration(labelText: 'Como você trabalha?'), items: const [DropdownMenuItem(value: 'nao_sei', child: Text('Ainda não sei')), DropdownMenuItem(value: 'pessoa_fisica', child: Text('Pessoa física / autônomo')), DropdownMenuItem(value: 'nanoempreendedor', child: Text('Nanoempreendedor (a confirmar)')), DropdownMenuItem(value: 'pessoa_fisica_cnpj', child: Text('Pessoa física com CNPJ')), DropdownMenuItem(value: 'mei', child: Text('MEI')), DropdownMenuItem(value: 'empresa', child: Text('Empresa'))], onChanged: (v) { if (v != null) setState(() => _draft.taxpayerProfile = v); }),
    const SizedBox(height: 14), TextFormField(controller: _field('taxId'), textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'CPF ou CNPJ', hintText: 'Opcional nesta etapa', prefixIcon: Icon(Icons.badge_outlined)), validator: (v) { final n = (v ?? '').trim().toUpperCase().replaceAll(RegExp(r'[.\s/\-]'), ''); if (n.isEmpty) return null; if (!RegExp(r'^(\d{11}|[A-Z0-9]{12}\d{2})$').hasMatch(n)) return 'Informe CPF ou CNPJ no formato correto.'; if (const ['mei', 'empresa', 'pessoa_fisica_cnpj'].contains(_draft.taxpayerProfile) && n.length != 14) return 'Informe o CNPJ ou deixe em branco.'; if (_draft.taxpayerProfile == 'pessoa_fisica' && n.length == 14) return 'Selecione pessoa física com CNPJ.'; return null; }),
    const SizedBox(height: 14), TextFormField(controller: _field('legalName'), textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Razão social', prefixIcon: Icon(Icons.article_outlined))),
    const SizedBox(height: 14), Row(children: [Expanded(child: TextFormField(controller: _field('postalCode'), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'CEP', prefixIcon: Icon(Icons.markunread_mailbox_outlined)))), const SizedBox(width: 12), Expanded(flex: 2, child: TextFormField(controller: _field('municipality'), textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Município *', prefixIcon: Icon(Icons.location_city_outlined)), validator: (v) => v == null || v.trim().length < 2 ? 'Informe o município.' : null))]),
  ]);

  Widget _activity() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    DropdownButtonFormField<String>(initialValue: _draft.segment, isExpanded: true, decoration: const InputDecoration(labelText: 'Segmento principal'), items: const [DropdownMenuItem(value: 'beleza', child: Text('Beleza e estética')), DropdownMenuItem(value: 'barbearia', child: Text('Barbearia')), DropdownMenuItem(value: 'jardinagem', child: Text('Jardinagem e paisagismo')), DropdownMenuItem(value: 'construcao', child: Text('Construção e serviços')), DropdownMenuItem(value: 'comercio_ambulante', child: Text('Comércio ambulante')), DropdownMenuItem(value: 'alimentacao', child: Text('Alimentação')), DropdownMenuItem(value: 'varejo', child: Text('Comércio e varejo')), DropdownMenuItem(value: 'servicos_gerais', child: Text('Serviços gerais')), DropdownMenuItem(value: 'tecnologia', child: Text('Tecnologia e serviços digitais')), DropdownMenuItem(value: 'transporte', child: Text('Transporte e entregas')), DropdownMenuItem(value: 'educacao', child: Text('Educação')), DropdownMenuItem(value: 'saude', child: Text('Saúde e bem-estar')), DropdownMenuItem(value: 'rural', child: Text('Atividade rural')), DropdownMenuItem(value: 'artesanato', child: Text('Artesanato')), DropdownMenuItem(value: 'outros', child: Text('Outra atividade'))], onChanged: (v) { if (v != null) setState(() => _draft.segment = v); }),
    const SizedBox(height: 14), TextFormField(controller: _field('activityDescription'), maxLength: 160, decoration: const InputDecoration(labelText: 'Qual é sua atividade?', hintText: 'Descreva o trabalho que realiza'), validator: (v) => _draft.segment == 'outros' && (v ?? '').trim().length < 2 ? 'Descreva sua atividade.' : null),
    const SizedBox(height: 16), DropdownButtonFormField<String>(initialValue: _draft.hiringModel, decoration: const InputDecoration(labelText: 'Modelo de contratação'), items: const [DropdownMenuItem(value: 'por_servico', child: Text('Por serviço ou atendimento')), DropdownMenuItem(value: 'por_hora', child: Text('Por hora ou diária')), DropdownMenuItem(value: 'recorrente', child: Text('Contrato recorrente')), DropdownMenuItem(value: 'por_etapa', child: Text('Por obra ou etapa')), DropdownMenuItem(value: 'por_venda', child: Text('Por venda de produto'))], onChanged: (v) { if (v != null) _draft.hiringModel = v; }),
    const SizedBox(height: 18), const Text('Atividades secundárias', style: TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8),
    Wrap(spacing: 8, runSpacing: 8, children: [
      for (final activity in const {'atendimentos': 'Atendimentos', 'contratos': 'Contratos', 'obras': 'Obras', 'produtos': 'Produtos'}.entries)
        FilterChip(label: Text(activity.value), selected: _draft.secondaryActivities.contains(activity.key), onSelected: (selected) => setState(() { selected ? _draft.secondaryActivities.add(activity.key) : _draft.secondaryActivities.remove(activity.key); })),
    ]),
    const SizedBox(height: 8), const Text('Os módulos exibidos podem variar conforme seu plano e suas permissões.', style: TextStyle(fontSize: 12, color: Color(0xFF687269))),
  ]);

  Widget _billing() => Column(children: [
    DropdownButtonFormField<String>(initialValue: _draft.billingMode, decoration: const InputDecoration(labelText: 'Como você cobra?'), items: const [DropdownMenuItem(value: 'servico', child: Text('Por serviço')), DropdownMenuItem(value: 'hora', child: Text('Por hora')), DropdownMenuItem(value: 'diaria', child: Text('Por diária')), DropdownMenuItem(value: 'unidade', child: Text('Por unidade')), DropdownMenuItem(value: 'metro_quadrado', child: Text('Por m²')), DropdownMenuItem(value: 'metro', child: Text('Por metro')), DropdownMenuItem(value: 'etapa', child: Text('Por etapa')), DropdownMenuItem(value: 'comissao', child: Text('Por comissão')), DropdownMenuItem(value: 'mensalidade', child: Text('Mensalidade'))], onChanged: (v) { if (v != null) _draft.billingMode = v; }),
    const SizedBox(height: 16), Row(children: [Expanded(child: TextFormField(controller: _field('defaultAmount'), keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Valor padrão', prefixText: 'R\$ '))), const SizedBox(width: 12), Expanded(child: DropdownButtonFormField<String>(initialValue: _draft.billingPeriod, decoration: const InputDecoration(labelText: 'Periodicidade'), items: const [DropdownMenuItem(value: 'avulso', child: Text('Avulso')), DropdownMenuItem(value: 'semanal', child: Text('Semanal')), DropdownMenuItem(value: 'quinzenal', child: Text('Quinzenal')), DropdownMenuItem(value: 'mensal', child: Text('Mensal'))], onChanged: (v) { if (v != null) _draft.billingPeriod = v; }))]),
  ]);

  Widget _fiscal() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    DropdownButtonFormField<String>(initialValue: _draft.fiscalRegime, decoration: const InputDecoration(labelText: 'Regime tributário'), items: const [DropdownMenuItem(value: 'nao_sei', child: Text('Ainda não sei')), DropdownMenuItem(value: 'mei', child: Text('MEI')), DropdownMenuItem(value: 'simples', child: Text('Simples Nacional')), DropdownMenuItem(value: 'presumido', child: Text('Lucro Presumido')), DropdownMenuItem(value: 'real', child: Text('Lucro Real'))], onChanged: (v) { if (v != null) _draft.fiscalRegime = v; }),
    const SizedBox(height: 14), TextFormField(controller: _field('municipality'), textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Município de emissão', prefixIcon: Icon(Icons.location_city_outlined))),
    const SizedBox(height: 10), SwitchListTile(value: _draft.fiscalEnabled, contentPadding: EdgeInsets.zero, title: const Text('Já tenho habilitação fiscal'), subtitle: const Text('A emissão segue bloqueada até a validação do provedor.'), onChanged: (v) => setState(() => _draft.fiscalEnabled = v)),
    const _InfoBox(text: 'Você pode pular a conexão e revisar isso com seu contador depois.', error: false),
  ]);

  Widget _review() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const _InfoBox(text: 'Revise seus dados reais. O espaço será aberto sem clientes, vendas, notas ou outros registros pré-carregados.', error: false),
    const SizedBox(height: 16),
    _ReviewLine(label: 'Nome', value: _draft.name),
    _ReviewLine(label: 'Perfil', value: _draft.taxpayerProfile.replaceAll('_', ' ')),
    _ReviewLine(label: 'Segmento', value: _draft.segment.replaceAll('_', ' ')),
    if (_draft.activityDescription.isNotEmpty) _ReviewLine(label: 'Atividade', value: _draft.activityDescription),
    _ReviewLine(label: 'Cobrança', value: _draft.billingMode.replaceAll('_', ' ')),
    _ReviewLine(label: 'Fiscal', value: _draft.fiscalRegime == 'nao_sei' ? 'A revisar com contador' : _draft.fiscalRegime),
  ]);
}

class _ReviewLine extends StatelessWidget {
  const _ReviewLine({required this.label, required this.value}); final String label; final String value;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Color(0xFF687269)))), Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)))]));
}
class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.text, required this.error}); final String text; final bool error;
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: error ? const Color(0xFFFFF0EF) : const Color(0xFFEAF1E9), borderRadius: BorderRadius.circular(10)), child: Row(children: [Icon(error ? Icons.error_outline : Icons.info_outline, color: error ? AppTheme.danger : AppTheme.moss, size: 19), const SizedBox(width: 8), Expanded(child: Text(text, style: TextStyle(color: error ? AppTheme.danger : AppTheme.moss, height: 1.4)))]));
}
