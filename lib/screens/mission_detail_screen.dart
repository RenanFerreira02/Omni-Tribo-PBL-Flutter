import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../components/shared_components.dart';
import '../models/mission.dart';
import '../repositories/missions_repository.dart';
import '../repositories/user_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class MissionDetailScreen extends StatefulWidget {
  final int missionId;
  final int selectedIndex;
  final ValueChanged<int> onTabTap;

  const MissionDetailScreen({
    super.key,
    required this.missionId,
    required this.onTabTap,
    this.selectedIndex = 0,
  });

  @override
  State<MissionDetailScreen> createState() => _MissionDetailScreenState();
}

class _MissionDetailScreenState extends State<MissionDetailScreen> {
  bool _accepting = false;

  void _accept(Mission mission) {
    if (_accepting) return;
    setState(() => _accepting = true);
    context.read<UserRepository>().completeMission(mission.xp, mission.brl);
    context.read<MissionsRepository>().completeMission(mission.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final mission = context.select<MissionsRepository, Mission?>(
      (r) => r.getMissionById(widget.missionId),
    );
    final done = mission?.completed == true;

    return Scaffold(
      backgroundColor: paper,
      appBar: OmniTopBar(title: 'Detalhes', onBack: () => Navigator.of(context).pop()),
      bottomNavigationBar: OmniBottomNav(
        selectedIndex: widget.selectedIndex,
        onTabTap: (i) {
          Navigator.of(context).pop();
          widget.onTabTap(i);
        },
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                _HeroSection(tag: mission?.tag),
                _TitleSection(mission: mission),
                _RewardStrip(mission: mission),
                const _RequesterCard(),
                const _RouteCard(),
                const SizedBox(height: 16),
              ],
            ),
          ),
          _CtaBar(
            mission: mission,
            alreadyDone: done || _accepting,
            onAccept: !done && !_accepting && mission != null ? () => _accept(mission) : null,
          ),
        ],
      ),
    );
  }
}

// ── Sections ─────────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  final String? tag;

  const _HeroSection({this.tag});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 180,
          color: greenLight,
          alignment: Alignment.center,
          child: const Text('IMG · capa da missão',
              style: TextStyle(color: ink50, fontSize: 11, fontFamily: 'monospace', letterSpacing: 0.6)),
        ),
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: coral, borderRadius: BorderRadius.circular(10)),
            child: Text(
              '${(tag ?? 'ENTREGA').toUpperCase()} · URGENTE',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.6),
            ),
          ),
        ),
      ],
    );
  }
}

class _TitleSection extends StatelessWidget {
  final Mission? mission;

  const _TitleSection({this.mission});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mission?.title ?? 'Entregar cesta orgânica para vizinha',
            style: const TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.bold, height: 1.25),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: ink70, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  mission?.subtitle ?? 'Vila Madalena → Pinheiros · 320 m',
                  style: AppTextStyles.subtitle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RewardStrip extends StatelessWidget {
  final Mission? mission;

  const _RewardStrip({this.mission});

  @override
  Widget build(BuildContext context) {
    final brlLabel = (mission?.brl != null && mission!.brl != '—') ? 'R\$ ${mission!.brl}' : '—';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          _RewardCell(value: '+ ${mission?.xp ?? 240}', label: 'XP', color: amber),
          const SizedBox(width: 8),
          _RewardCell(value: brlLabel, label: 'Pago', color: greenDark),
          const SizedBox(width: 8),
          _RewardCell(value: mission?.time ?? '25min', label: 'Tempo', color: ink),
          const SizedBox(width: 8),
          const _RewardCell(value: '4.9★', label: 'Pedido', color: ink),
        ],
      ),
    );
  }
}

class _RequesterCard extends StatelessWidget {
  const _RequesterCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('PEDIDO POR', style: AppTextStyles.sectionLabel),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: line),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(color: greenLight, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: const Text('MA',
                      style: TextStyle(color: greenDark, fontSize: 14, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Marina Albuquerque', style: AppTextStyles.cardTitle),
                      Text('Tribo Vila Madalena · 4.9★ · 32 pedidos', style: AppTextStyles.subtitle),
                    ],
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(color: greenLight, shape: BoxShape.circle),
                  child: const Icon(Icons.chat_outlined, color: greenPrimary, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  static const _steps = [
    ('Coletar na Padaria Estrela', 'R. Harmonia, 220 · 9 min'),
    ('Verificar etiqueta da cesta', 'QR code do pedido'),
    ('Entregar para Marina', 'R. Cardeal Arcoverde, 1480 · 14 min'),
  ];

  const _RouteCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text('ROTA', style: AppTextStyles.sectionLabel),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: line),
            ),
            child: Column(
              children: _steps.asMap().entries.map((e) => _RouteStep(
                    title: e.value.$1,
                    subtitle: e.value.$2,
                    isFirst: e.key == 0,
                    isLast: e.key == _steps.length - 1,
                  )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isFirst;
  final bool isLast;

  const _RouteStep({
    required this.title,
    required this.subtitle,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isFirst ? greenPrimary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(color: isFirst ? greenPrimary : line, width: 2),
                ),
              ),
            ),
            if (!isLast) Container(width: 2, height: 32, color: line),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w600)),
                Text(subtitle, style: AppTextStyles.subtitle),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CtaBar extends StatelessWidget {
  final Mission? mission;
  final bool alreadyDone;
  final VoidCallback? onAccept;

  const _CtaBar({required this.mission, required this.alreadyDone, this.onAccept});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: line))),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: alreadyDone ? null : onAccept,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: alreadyDone ? ink50 : greenPrimary,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  alreadyDone ? 'Missão concluída ✓' : 'Aceitar missão · ${mission?.time ?? "25 min"}',
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: line, width: 1.5),
            ),
            child: const Icon(Icons.star_border, color: ink70, size: 20),
          ),
        ],
      ),
    );
  }
}

// ── Shared cell ───────────────────────────────────────────────────────────────

class _RewardCell extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _RewardCell({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: line),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(label.toUpperCase(), style: AppTextStyles.caption.copyWith(letterSpacing: 0.4)),
            ),
          ],
        ),
      ),
    );
  }
}
