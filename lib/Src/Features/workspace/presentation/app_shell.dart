import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.path, required this.child, required this.onLogout, super.key});
  final String path; final Widget child; final Future<void> Function() onLogout;
  static const _items = [
    (label: 'Visão geral', path: '/dashboard', icon: Icons.space_dashboard_outlined),
    (label: 'Agenda', path: '/agenda', icon: Icons.calendar_month_outlined),
    (label: 'Caixa', path: '/caixa', icon: Icons.account_balance_wallet_outlined),
    (label: 'Notas', path: '/notas', icon: Icons.receipt_long_outlined),
    (label: 'Tributos', path: '/tributos', icon: Icons.calculate_outlined),
    (label: 'Agentes', path: '/agentes', icon: Icons.auto_awesome_outlined),
    (label: 'Clientes', path: '/clientes', icon: Icons.people_outline),
    (label: 'Ajuda', path: '/ajuda', icon: Icons.help_outline),
    (label: 'Assinatura', path: '/assinatura', icon: Icons.credit_card_outlined),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        if (box.maxWidth < 700) return Scaffold(body: SafeArea(child: child), bottomNavigationBar: NavigationBar(selectedIndex: _mobileIndex(path), onDestinationSelected: (i) {
          const primary = ['/dashboard', '/caixa', '/notas', '/agentes'];
          if (i < primary.length) { context.go(primary[i]); return; }
          showModalBottomSheet<void>(context: context, builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final item in _items.where((item) => !primary.contains(item.path))) ListTile(leading: Icon(item.icon), title: Text(item.label), onTap: () { Navigator.pop(context); context.go(item.path); }),
            ListTile(leading: const Icon(Icons.logout), title: const Text('Sair'), onTap: () { Navigator.pop(context); onLogout(); }),
          ])));
        }, destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Início'), NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Caixa'), NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Notas'), NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: 'Agentes'), NavigationDestination(icon: Icon(Icons.more_horiz), label: 'Mais')]));
        return Scaffold(body: Row(children: [
          SizedBox(width: 248, child: DecoratedBox(decoration: const BoxDecoration(color: Colors.white, border: Border(right: BorderSide(color: Color(0xFFDCE3DB)))), child: Column(children: [
            const Padding(padding: EdgeInsets.fromLTRB(20, 28, 16, 24), child: Row(children: [Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF354C36)), SizedBox(width: 10), Expanded(child: Text('CormeX Finance', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)))])),
            Expanded(child: ListView(children: [for (final item in _items) ListTile(selected: path == item.path, leading: Icon(item.icon), title: Text(item.label), onTap: () => context.go(item.path))])),
            ListTile(leading: const Icon(Icons.logout), title: const Text('Sair'), onTap: onLogout),
          ]))),
          Expanded(child: Column(children: [Container(height: 68, padding: const EdgeInsets.symmetric(horizontal: 24), decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Color(0xFFDCE3DB)))), child: const Row(children: [Text('Empresa', style: TextStyle(fontWeight: FontWeight.w600)), Spacer(), CircleAvatar(radius: 16, child: Icon(Icons.person, size: 18))])), Expanded(child: child)])),
        ]));
      });

  int _mobileIndex(String current) => switch (current) { '/caixa' => 1, '/notas' => 2, '/agentes' => 3, '/tributos' || '/agenda' || '/clientes' || '/ajuda' || '/assinatura' => 4, _ => 0 };
}
