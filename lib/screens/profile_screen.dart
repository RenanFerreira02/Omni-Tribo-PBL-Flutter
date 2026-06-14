import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../components/shared_components.dart';
import '../repositories/user_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/extensions.dart';
import '../utils/formatters.dart';
import 'create_mission_screen.dart';

class ProfileScreen extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabTap;

  const ProfileScreen({super.key, required this.selectedIndex, required this.onTabTap});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserRepository>().profile;
    final xpProgress = (profile.xp / profile.xpThreshold).clamp(0.0, 1.0);
    final initials = profile.name.split(' ').take(2).map((w) => w.isNotEmpty ? w[0] : '').join('');

    const badges = [
      (Icons.local_fire_department_outlined, 'Sequência 7d', coral),
      (Icons.emoji_events_outlined, 'Top 10 SP', amber),
      (Icons.groups_outlined, 'Líder Tribo', greenDark),
      (Icons.bolt, '50 missões', greenPrimary),
      (Icons.star_border, '5★ confiança', amber),
      (Icons.qr_code_2, 'Verificada', greenDark),
    ];

    return Scaffold(
      backgroundColor: paper,
      appBar: OmniTopBar(title: 'Perfil'),
      bottomNavigationBar: OmniBottomNav(selectedIndex: selectedIndex, onTabTap: onTabTap),
      floatingActionButton: OmniFab(onTap: () => openCreateMission(context, onTabTap)),
      body: ListView(
        children: [
          // Identity header (dark green)
          Container(
            color: greenDark,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: greenLight,
                            shape: BoxShape.circle,
                            border: Border.all(color: amber, width: 3),
                          ),
                          alignment: Alignment.center,
                          child: Text(initials, style: const TextStyle(color: greenDark, fontSize: 26, fontWeight: FontWeight.bold)),
                        ),
                        Positioned(
                          bottom: -2,
                          right: -2,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: amber,
                              shape: BoxShape.circle,
                              border: Border.all(color: greenDark, width: 2),
                            ),
                            alignment: Alignment.center,
                            child: Text('${profile.level}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(profile.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text('${profile.handle} · ${profile.tribe}', style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 12)),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.local_fire_department, color: coral, size: 14),
                              const SizedBox(width: 4),
                              Text('Sequência de ${profile.streak} dias', style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Stats row
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      ('${profile.missionsCompleted}', 'Missões'),
                      ('${profile.rating.toStringAsFixed(1)}★', 'Avaliação'),
                      ('${profile.tribeMembers}', 'Tribo'),
                    ].asMap().entries.map((e) {
                      final (value, label) = e.value;
                      return Expanded(
                        child: Row(
                          children: [
                            if (e.key > 0)
                              Container(width: 1, height: 48, color: Colors.white.withValues(alpha: 0.15)),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                child: Column(
                                  children: [
                                    Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                    Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Level progress
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Nível ${profile.level} → ${profile.level + 1}', style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w600)),
                    Text('${profile.xp.toFormattedXp()} / ${profile.xpThreshold.toFormattedXp()} XP', style: const TextStyle(color: ink70, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: xpProgress,
                    minHeight: 8,
                    backgroundColor: line,
                    valueColor: const AlwaysStoppedAnimation<Color>(amber),
                  ),
                ),
              ],
            ),
          ),

          // Badges
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('Conquistas', style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.bold)),
                    Text('Ver todas →', style: TextStyle(color: greenPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 10),
                ...badges.slices(3).map((row) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          ...row.map((b) {
                            final (icon, label, color) = b;
                            return Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: line),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: greenLight,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: color, width: 2),
                                      ),
                                      child: Icon(icon, color: color, size: 20),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(label, style: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                                  ],
                                ),
                              ),
                            );
                          }),
                          ...List.generate(3 - row.length, (_) => const Expanded(child: SizedBox())),
                        ],
                      ),
                    )),
              ],
            ),
          ),

          // Settings list
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                (Icons.groups_outlined, 'Minha Tribo', '${profile.tribeMembers} membros'),
                (Icons.track_changes_outlined, 'Histórico de missões', '${profile.missionsCompleted}'),
                (Icons.qr_code_2, 'Verificação de identidade', 'Ativa'),
                (Icons.settings_outlined, 'Configurações', ''),
              ].asMap().entries.map((e) {
                final (icon, label, value) = e.value;
                return Column(
                  children: [
                    Row(
                      children: [
                        Icon(icon, color: greenPrimary, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text(label, style: const TextStyle(color: ink, fontSize: 14))),
                        if (value.isNotEmpty) Text(value, style: const TextStyle(color: ink50, fontSize: 12)),
                        const Icon(Icons.chevron_right, color: ink50, size: 16),
                      ],
                    ).paddedV(12),
                    if (e.key < 3) Divider(height: 1, thickness: 1, color: line),
                  ],
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 24),

          // Credits
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: greenLight, borderRadius: BorderRadius.circular(14)),
              child: const Column(
                children: [
                  Text('Omni-Tribo · 2026', style: TextStyle(color: greenDark, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.4)),
                  SizedBox(height: 4),
                  Text('Renan Kaique · RM 555833', style: AppTextStyles.subtitle),
                  Text('Matheus Eduardo · RM 558232', style: AppTextStyles.subtitle),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

