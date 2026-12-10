import 'package:flutter/material.dart';
import '../../../App/app_theme.dart';

class AuthFrame extends StatelessWidget {
  const AuthFrame({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= 900;
          if (desktop) {
            return Scaffold(
              backgroundColor: AppTheme.canvas,
              body: SafeArea(
                child: Row(
                  children: [
                    const Expanded(flex: 11, child: _BrandPanel()),
                    Expanded(
                      flex: 9,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
                          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: child),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return Scaffold(
            backgroundColor: AppTheme.canvas,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [const _CompactBrand(), const SizedBox(height: 24), child],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.all(12),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF101410), Color(0xFF263D2B), Color(0xFF354C36)]),
        ),
        child: Stack(
          children: [
            Positioned(right: -120, top: -100, child: _Glow(size: 380, color: Colors.white.withValues(alpha: .055))),
            Positioned(left: -190, bottom: -230, child: _Glow(size: 460, color: const Color(0xFF9CB69A).withValues(alpha: .10))),
            Padding(
              padding: const EdgeInsets.fromLTRB(52, 44, 52, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _BrandMark(),
                  const Spacer(),
                  Text('CUIDADO COM O SEU NEGÓCIO', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: const Color(0xFFC8D7C8), letterSpacing: 2.1, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 18),
                  Text('Finanças em ordem.\nDecisões com clareza.', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700, height: 1.12, letterSpacing: -.8)),
                  const SizedBox(height: 18),
                  Text('Uma visão mais simples do caixa, da agenda e da rotina da sua empresa.', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: const Color(0xFFE1E9E1), height: 1.5)),
                  const SizedBox(height: 34),
                  const _PreviewCard(),
                  const Spacer(),
                  const Text('CormeX Finance Pay  •  Gestão feita para o dia a dia', style: TextStyle(color: Color(0xFFD2DED2), fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _CompactBrand extends StatelessWidget {
  const _CompactBrand();
  @override
  Widget build(BuildContext context) => const Row(
        children: [
          _BrandMark(compact: true),
          SizedBox(width: 12),
          Expanded(child: Text('CormeX Finance Pay', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17, color: AppTheme.black))),
        ],
      );
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 42 : 50,
            height: compact ? 42 : 50,
            decoration: BoxDecoration(color: compact ? AppTheme.moss : Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(15), border: Border.all(color: compact ? AppTheme.moss : Colors.white.withValues(alpha: .18))),
            child: Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: compact ? 23 : 27),
          ),
          if (!compact) ...[
            const SizedBox(width: 14),
            const Text('CormeX', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(width: 8),
            const Text('FINANCE PAY', style: TextStyle(color: Color(0xFFC8D7C8), fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
          ],
        ],
      );
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .09), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withValues(alpha: .14))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [Icon(Icons.auto_awesome_outlined, color: Color(0xFFD9E6D8), size: 20), SizedBox(width: 10), Text('Sua rotina, conectada', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600))]),
            const SizedBox(height: 18),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: const [
                _FeatureChip(icon: Icons.account_balance_wallet_outlined, label: 'Caixa'),
                _FeatureChip(icon: Icons.calendar_month_outlined, label: 'Agenda'),
                _FeatureChip(icon: Icons.receipt_long_outlined, label: 'Fiscal'),
              ],
            ),
          ],
        ),
      );
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .08), borderRadius: BorderRadius.circular(11)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 17, color: const Color(0xFFD9E6D8)), const SizedBox(width: 8), Text(label, style: const TextStyle(color: Colors.white, fontSize: 13))]),
      );
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));
}
