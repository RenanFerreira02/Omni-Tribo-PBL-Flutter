import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../components/shared_components.dart';
import '../components/mission_card.dart';
import '../models/mission.dart';
import '../repositories/missions_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'mission_detail_screen.dart';
import 'create_mission_screen.dart';

class MissionsScreen extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabTap;

  const MissionsScreen({super.key, required this.selectedIndex, required this.onTabTap});

  @override
  State<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<MissionsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final missions = context.select<MissionsRepository, List<Mission>>((r) => r.missions);
    final available = missions.where((m) => !m.completed).toList();
    final completed = missions.where((m) => m.completed).toList();

    final tabLabels = [
      'Disponíveis · ${available.length}',
      'Em andamento · 0',
      'Concluídas · ${completed.length}',
    ];

    return Scaffold(
      backgroundColor: paper,
      appBar: OmniTopBar(title: 'Missões'),
      bottomNavigationBar: OmniBottomNav(selectedIndex: widget.selectedIndex, onTabTap: widget.onTabTap),
      floatingActionButton: OmniFab(onTap: () => openCreateMission(context, widget.onTabTap)),
      body: Column(
        children: [
          _TabBar(labels: tabLabels, selected: _tab, onSelect: (i) => setState(() => _tab = i)),
          Divider(height: 1, thickness: 1, color: line),
          Expanded(child: _tabContent(available, completed)),
        ],
      ),
    );
  }

  Widget _tabContent(List<Mission> available, List<Mission> completed) {
    return switch (_tab) {
      0 => _MissionListView(
          missions: available,
          onTabTap: widget.onTabTap,
          header: const _WeeklyBanner(),
        ),
      1 => const _EmptyTab(message: 'Nenhuma missão em andamento no momento.'),
      2 => _MissionListView(missions: completed, onTabTap: widget.onTabTap),
      _ => const SizedBox.shrink(),
    };
  }
}

// ── Tab bar ───────────────────────────────────────────────────────────────────

class _TabBar extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  const _TabBar({required this.labels, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Row(
        children: labels.asMap().entries.map((e) {
          final active = e.key == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(e.key),
              behavior: HitTestBehavior.opaque,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      e.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: active ? greenPrimary : ink50,
                        fontSize: 12,
                        fontWeight: active ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  Container(height: 2, color: active ? greenPrimary : Colors.transparent),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Tab content ───────────────────────────────────────────────────────────────

class _MissionListView extends StatelessWidget {
  final List<Mission> missions;
  final ValueChanged<int> onTabTap;
  final Widget? header;

  const _MissionListView({required this.missions, required this.onTabTap, this.header});

  @override
  Widget build(BuildContext context) {
    final offset = header != null ? 1 : 0;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: missions.length + offset,
      itemBuilder: (context, index) {
        if (offset == 1 && index == 0) return header!;
        final m = missions[index - offset];
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: MissionCard(
            mission: m,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MissionDetailScreen(missionId: m.id, onTabTap: onTabTap, selectedIndex: 1),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyTab extends StatelessWidget {
  final String message;

  const _EmptyTab({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(message, style: AppTextStyles.subtitle, textAlign: TextAlign.center),
    );
  }
}

// ── Weekly banner ─────────────────────────────────────────────────────────────

class _WeeklyBanner extends StatelessWidget {
  const _WeeklyBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('DESTAQUE DA SEMANA', style: AppTextStyles.sectionLabel),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: greenDark, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('BÔNUS 2× XP',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.6)),
                      const SizedBox(height: 4),
                      const Text(
                        'Acompanhe a Tribo Pinheiros nesse fim de semana',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, height: 1.35),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: coral, borderRadius: BorderRadius.circular(10)),
                        child: const Text('Ver evento →',
                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.emoji_events_outlined, color: amber, size: 32),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
