import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../Features/auth/presentation/login_page.dart';
import '../../Features/auth/presentation/recovery_page.dart';
import '../../Features/auth/presentation/registration_page.dart';
import '../../Features/dashboard/presentation/dashboard_page.dart';
import '../../Features/fiscal/presentation/fiscal_guide_page.dart';
import '../../Features/onboarding/presentation/onboarding_page.dart';
import '../../Features/shared/presentation/remote_module_page.dart';
import '../../Features/workspace/presentation/app_shell.dart';
import '../api/endpoints.dart';
import '../auth/auth_repository.dart';
import '../auth/session.dart';

class AppRouter {
  AppRouter(this._auth) {
    router = GoRouter(
      initialLocation: '/login',
      refreshListenable: _refresh,
      redirect: (context, state) async {
        if (!_restored) {
          _restored = true;
          try {
            _session = await _auth.restore();
          } catch (_) {
            _session = null;
          }
        }
        const publicRoutes = {'/login', '/cadastro', '/recuperar'};
        final location = state.matchedLocation;
        final onboardingRoute = OnboardingPage.routePaths.contains(location);
        if (_session == null && !publicRoutes.contains(location)) {
          return '/login?from=${Uri.encodeComponent(state.uri.toString())}';
        }
        if (_session != null && publicRoutes.contains(location)) {
          return _session!.companyId == null ? OnboardingPage.routePaths.first : '/dashboard';
        }
        if (_session != null && _session!.companyId == null && !onboardingRoute && location != '/onboarding') return OnboardingPage.routePaths.first;
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => LoginPage(onLogin: (session) {
            _session = session;
            _refresh.notifyListeners();
          }),
        ),
        GoRoute(path: '/cadastro', builder: (context, state) => const RegistrationPage()),
        GoRoute(path: '/recuperar', builder: (context, state) => const RecoveryPage()),
        GoRoute(path: '/onboarding', redirect: (context, state) => OnboardingPage.routePaths.first),
        for (var step = 0; step < OnboardingPage.routePaths.length; step++)
          GoRoute(
            path: OnboardingPage.routePaths[step],
            builder: (context, state) => OnboardingPage(
              initialStep: step,
              draft: state.extra is OnboardingDraft ? state.extra as OnboardingDraft : null,
              onCreated: (session) {
                _session = session;
                _refresh.notifyListeners();
                router.go('/dashboard');
              },
            ),
          ),
        ShellRoute(
          builder: (context, state, child) => AppShell(path: state.matchedLocation, child: child, onLogout: _logout),
          routes: [
            GoRoute(path: '/dashboard', builder: (context, state) => const DashboardPage()),
            GoRoute(path: '/agenda', builder: (context, state) => const RemoteModulePage(title: 'Agenda', subtitle: 'Agendamentos e atendimentos', icon: Icons.calendar_month_outlined, endpoint: Endpoints.appointmentsList)),
            GoRoute(path: '/caixa', builder: (context, state) => const RemoteModulePage(title: 'Meu caixa', subtitle: 'Entradas, despesas e recebíveis', icon: Icons.account_balance_wallet_outlined, endpoint: Endpoints.cashSummary)),
            GoRoute(path: '/notas', builder: (context, state) => const RemoteModulePage(title: 'Notas fiscais', subtitle: 'Documentos fiscais emitidos e habilitados', icon: Icons.receipt_long_outlined, endpoint: Endpoints.invoicesList)),
            GoRoute(path: '/tributos', builder: (context, state) => const FiscalGuidePage()),
            GoRoute(path: '/agentes', builder: (context, state) => const RemoteModulePage(title: 'Central de agentes', subtitle: 'Automações determinísticas e aprovações', icon: Icons.auto_awesome_outlined, endpoint: Endpoints.agentStatus)),
            GoRoute(path: '/clientes', builder: (context, state) => const ModulePage(title: 'Clientes', subtitle: 'Cadastro e histórico da empresa', icon: Icons.people_outline)),
            GoRoute(path: '/ajuda', builder: (context, state) => const ModulePage(title: 'Central de ajuda', subtitle: 'Orientações por segmento e versão', icon: Icons.help_outline)),
            GoRoute(path: '/assinatura', builder: (context, state) => const ModulePage(title: 'Assinatura', subtitle: 'Plano, vigência e cobranças', icon: Icons.credit_card_outlined)),
          ],
        ),
      ],
    );
  }

  final AuthRepository _auth;
  final _refresh = ChangeNotifier();
  bool _restored = false;
  Session? _session;
  late final GoRouter router;

  Future<void> _logout() async {
    try {
      await _auth.logout();
    } finally {
      _session = null;
      _refresh.notifyListeners();
      router.go('/login');
    }
  }
}

class ModulePage extends StatelessWidget {
  const ModulePage({required this.title, required this.subtitle, required this.icon, super.key});
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(subtitle),
            const SizedBox(height: 24),
            Card(child: Padding(padding: const EdgeInsets.all(24), child: Row(children: [Icon(icon, size: 32), const SizedBox(width: 16), const Expanded(child: Text('O módulo aparece no mapa inicial. A conexão funcional será habilitada conforme os contratos e permissões do backend forem publicados.'))]))),
          ],
        ),
      );
}
