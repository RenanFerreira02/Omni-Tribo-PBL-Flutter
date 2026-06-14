import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../components/shared_components.dart';
import '../models/user_profile.dart';
import '../repositories/user_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/formatters.dart';
import 'create_mission_screen.dart';

typedef _Tx = ({bool isCredit, bool isBonus, String title, String meta, String amount, String sub});

const _transactions = <_Tx>[
  (isCredit: true,  isBonus: false, title: 'Missão · Cesta orgânica',    meta: 'Hoje, 11:42',  amount: '+240 XP',    sub: 'R\$ 18,00'),
  (isCredit: true,  isBonus: true,  title: 'Bônus sequência · 7 dias',   meta: 'Hoje, 09:00',  amount: '+100 XP',    sub: 'Conquista'),
  (isCredit: false, isBonus: false, title: 'Resgate · Camiseta da Tribo', meta: 'Ontem, 18:20', amount: '−1.200 XP',  sub: '—'),
  (isCredit: true,  isBonus: false, title: 'Missão · Coleta recicláveis', meta: 'Ontem, 15:08', amount: '+480 XP',    sub: 'R\$ 32,00'),
  (isCredit: true,  isBonus: false, title: 'Indicação · Lucas P.',        meta: '23 mai',       amount: '+300 XP',    sub: 'Bônus tribo'),
];

class WalletScreen extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabTap;

  const WalletScreen({super.key, required this.selectedIndex, required this.onTabTap});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserRepository>().profile;
    final xpProgress = (profile.xp / profile.xpThreshold).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: paper,
      appBar: OmniTopBar(title: 'Carteira'),
      bottomNavigationBar: OmniBottomNav(selectedIndex: selectedIndex, onTabTap: onTabTap),
      floatingActionButton: OmniFab(onTap: () => openCreateMission(context, onTabTap)),
      body: ListView(
        children: [
          _BalanceCard(profile: profile, xpProgress: xpProgress),
          const SizedBox(height: 14),
          const _QuickActions(),
          const SizedBox(height: 14),
          const _HistoryHeader(),
          _TransactionList(transactions: _transactions),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Balance card ──────────────────────────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  final UserProfile profile;
  final double xpProgress;

  const _BalanceCard({required this.profile, required this.xpProgress});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: greenDark, borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.all(18),
        child: Stack(
            children: [
              Positioned(
                top: -30,
                right: -30,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bolt, color: amber, size: 16),
                      const SizedBox(width: 8),
                      Text('SALDO DE XP',
                          style: AppTextStyles.sectionLabel.copyWith(
                              color: Colors.white.withValues(alpha: 0.85))),
                      const Spacer(),
                      Text('Nível ${profile.level}',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        profile.xp.toFormattedXp(),
                        style: const TextStyle(
                            color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 4, left: 6),
                        child: Text('XP', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${profile.xpThreshold - profile.xp} XP até o nível ${profile.level + 1}',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: xpProgress,
                      minHeight: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      valueColor: const AlwaysStoppedAnimation<Color>(amber),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: _BalanceSubCard(label: 'Saldo R\$', value: profile.brl.toBrlFormatted())),
                      const SizedBox(width: 10),
                      Expanded(child: _BalanceSubCard(label: 'Tokens', value: '${profile.tokens} ★')),
                    ],
                  ),
                ],
              ),
            ],
        ),
      ),
    );
  }
}

class _BalanceSubCard extends StatelessWidget {
  final String label;
  final String value;

  const _BalanceSubCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ── Quick actions ─────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  static const _actions = [
    (Icons.arrow_upward, 'Sacar'),
    (Icons.qr_code, 'Pagar'),
    (Icons.arrow_downward, 'Receber'),
    (Icons.emoji_events_outlined, 'Resgatar'),
  ];

  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: _actions.map((item) {
          final (icon, label) = item;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: line),
              ),
              child: Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(color: greenLight, shape: BoxShape.circle),
                    child: Icon(icon, color: greenPrimary, size: 18),
                  ),
                  const SizedBox(height: 6),
                  Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ink)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Transaction history ───────────────────────────────────────────────────────

class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Row(
        children: ['Histórico', 'Conquistas', 'Recompensas'].asMap().entries.map((e) {
          final active = e.key == 0;
          return Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Column(
              children: [
                Text(e.value,
                    style: TextStyle(
                        color: active ? ink : ink50,
                        fontSize: 13,
                        fontWeight: active ? FontWeight.bold : FontWeight.normal)),
                const SizedBox(height: 4),
                if (active)
                  Container(
                      height: 2, width: 40, decoration: BoxDecoration(color: greenPrimary, borderRadius: BorderRadius.circular(1))),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TransactionList extends StatelessWidget {
  final List<_Tx> transactions;

  const _TransactionList({required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: transactions.asMap().entries.map((e) => Column(
              children: [
                _TransactionRow(tx: e.value),
                if (e.key < transactions.length - 1) Divider(height: 1, thickness: 1, color: line),
              ],
            )).toList(),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  final _Tx tx;

  const _TransactionRow({required this.tx});

  @override
  Widget build(BuildContext context) {
    final bgColor = tx.isBonus ? amberLight : (tx.isCredit ? greenLight : coralLight);
    final iconTint = tx.isBonus ? amber : (tx.isCredit ? greenDark : coral);
    final amountColor = tx.isCredit ? greenDark : coral;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(tx.isCredit ? Icons.arrow_downward : Icons.arrow_upward, color: iconTint, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title, style: AppTextStyles.cardTitle.copyWith(fontSize: 13)),
                Text(tx.meta, style: AppTextStyles.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(tx.amount, style: TextStyle(color: amountColor, fontSize: 13, fontWeight: FontWeight.bold)),
              Text(tx.sub, style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}
