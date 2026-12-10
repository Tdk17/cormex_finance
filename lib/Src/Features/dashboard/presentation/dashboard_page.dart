import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:signals_flutter/signals_flutter.dart';
import '../../../Core/di/service_locator.dart';
import 'dashboard_controller.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController _controller = sl<DashboardController>()..load();
  final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth > 900;
        return Watch((context) {
          final summary = _controller.summary.value;
          final loading = _controller.loading.value;
          final error = _controller.errorMessage.value;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Visão geral', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          const Text('Indicadores e atividades da sua empresa'),
                        ],
                      ),
                    ),
                    IconButton(tooltip: 'Atualizar', onPressed: loading ? null : _controller.load, icon: const Icon(Icons.refresh)),
                  ],
                ),
                const SizedBox(height: 22),
                if (error != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Color(0xFFB42318)),
                          const SizedBox(width: 12),
                          Expanded(child: Text(error)),
                          TextButton(onPressed: _controller.load, child: const Text('Tentar novamente')),
                        ],
                      ),
                    ),
                  ),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _SummaryCard(
                      title: 'Recebido no mês',
                      value: summary == null ? (loading ? 'Carregando…' : '—') : _currency.format(summary.receivedCents / 100),
                      icon: Icons.south_west,
                    ),
                    _SummaryCard(
                      title: 'Atendimentos próximos',
                      value: summary == null ? (loading ? 'Carregando…' : '—') : '${summary.upcomingAppointments}',
                      icon: Icons.event_available,
                    ),
                    const _SummaryCard(title: 'A receber', value: '—', icon: Icons.schedule),
                    const _SummaryCard(title: 'Notas fiscais', value: '—', icon: Icons.receipt_long),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(flex: 2, child: _Panel(title: 'Próximos atendimentos', child: _EmptyNotice(text: 'Abra Agenda para consultar os detalhes e horários.'))),
                    if (wide) const SizedBox(width: 16),
                    if (wide) const Expanded(child: _Panel(title: 'Agentes', child: _EmptyNotice(text: 'Nenhuma execução pendente foi confirmada.'))),
                  ],
                ),
                if (!wide) ...[
                  const SizedBox(height: 16),
                  const _Panel(title: 'Agentes', child: _EmptyNotice(text: 'Nenhuma execução pendente foi confirmada.')),
                ],
                const SizedBox(height: 18),
                const _Panel(title: 'Fiscal', child: _EmptyNotice(text: 'A emissão fiscal permanece bloqueada até a configuração e homologação do ambiente.')),
              ],
            ),
          );
        });
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value, required this.icon});
  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 220,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: const Color(0xFF354C36)),
                const SizedBox(height: 16),
                Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(title),
              ],
            ),
          ),
        ),
      );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)), const SizedBox(height: 14), child],
          ),
        ),
      );
}

class _EmptyNotice extends StatelessWidget {
  const _EmptyNotice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(children: [const Icon(Icons.info_outline, size: 20), const SizedBox(width: 10), Expanded(child: Text(text))]),
      );
}
