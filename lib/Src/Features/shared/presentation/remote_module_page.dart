import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:signals/signals.dart' show signal;
import 'package:signals_flutter/signals_flutter.dart' show Watch;
import '../../../Core/di/service_locator.dart';
import '../../../Core/api/http_manager.dart';

class RemoteModulePage extends StatefulWidget {
  const RemoteModulePage({required this.title, required this.subtitle, required this.icon, required this.endpoint, super.key});
  final String title;
  final String subtitle;
  final IconData icon;
  final String endpoint;

  @override
  State<RemoteModulePage> createState() => _RemoteModulePageState();
}

class _RemoteModulePageState extends State<RemoteModulePage> {
  final _data = signal<Map<String, dynamic>?>(null);
  final _loading = signal(false);
  final _error = signal<String?>(null);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    if (_loading.value) return;
    _loading.value = true;
    _error.value = null;
    try {
      _data.value = await sl<HttpManager>().postFunction(widget.endpoint);
    } catch (_) {
      _error.value = 'Não foi possível carregar os dados. Tente novamente.';
    } finally { _loading.value = false; }
  }

  @override
  Widget build(BuildContext context) => Watch((context) {
        final data = _data.value;
        final loading = _loading.value;
        final error = _error.value;
        final items = data?['items'] is List ? (data!['items'] as List).whereType<Map>().map((item) => item.cast<String, dynamic>()).toList() : <Map<String, dynamic>>[];
        final summary = data == null ? <String, dynamic>{} : Map<String, dynamic>.from(data)..remove('items')..remove('nextCursor');
        return SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(widget.icon, color: const Color(0xFF354C36)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)), const SizedBox(height: 5), Text(widget.subtitle)])), IconButton(tooltip: 'Atualizar', onPressed: loading ? null : _load, icon: const Icon(Icons.refresh))]),
          const SizedBox(height: 20),
          if (error != null) Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [const Icon(Icons.error_outline, color: Color(0xFFB42318)), const SizedBox(width: 10), Expanded(child: Text(error)), TextButton(onPressed: _load, child: const Text('Tentar novamente'))]))),
          if (loading && data == null) const Center(child: Padding(padding: EdgeInsets.all(36), child: CircularProgressIndicator())),
          if (!loading && data == null && error == null) const _StatusCard(text: 'Aguardando dados da API.'),
          if (data != null && summary.isNotEmpty) Wrap(spacing: 14, runSpacing: 14, children: [for (final entry in summary.entries) _SummaryCard(label: _label(entry.key), value: _value(entry.key, entry.value))]),
          if (data != null && items.isEmpty && summary.isEmpty) const _StatusCard(text: 'Nenhum registro encontrado.'),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final item in items) _RecordCard(item: item),
            if (data?['nextCursor'] != null) const _StatusCard(text: 'Há mais registros. A paginação será habilitada nesta tela na próxima entrega.'),
          ],
        ]));
      });

  static String _label(String value) => value.replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(0)}').replaceAll('Cents', ' (centavos)').replaceFirstMapped(RegExp(r'^.'), (m) => m.group(0)!.toUpperCase());
  static String _value(String key, Object? value) {
    if (key.toLowerCase().contains('cents') && value is num) return NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(value / 100);
    if (value == null) return '—';
    if (value is String) {
      final date = DateTime.tryParse(value);
      if (date != null) return DateFormat('dd/MM/yyyy HH:mm', 'pt_BR').format(date.toLocal());
    }
    return value.toString();
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value});
  final String label; final String value;
  @override
  Widget build(BuildContext context) => SizedBox(width: 250, child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Color(0xFF526052))), const SizedBox(height: 12), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))]))));
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.item});
  final Map<String, dynamic> item;
  @override
  Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 10), child: Padding(padding: const EdgeInsets.all(16), child: Wrap(spacing: 24, runSpacing: 12, children: [for (final entry in item.entries) SizedBox(width: 220, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(entry.key, style: const TextStyle(fontSize: 12, color: Color(0xFF526052))), const SizedBox(height: 4), Text(_display(entry.value), style: const TextStyle(fontWeight: FontWeight.w600))]))])));

  String _display(Object? value) => value == null ? '—' : value.toString();
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [const Icon(Icons.info_outline), const SizedBox(width: 12), Expanded(child: Text(text))])));
}
