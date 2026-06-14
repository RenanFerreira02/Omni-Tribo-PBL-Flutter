import 'package:flutter/material.dart';
import '../models/mission.dart';
import '../theme/app_colors.dart';
import 'chips.dart';

class MissionCard extends StatelessWidget {
  final Mission mission;
  final VoidCallback onTap;

  const MissionCard({super.key, required this.mission, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: greenLight, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    mission.tag.toUpperCase(),
                    style: const TextStyle(color: greenDark, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.4),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.location_on_outlined, color: ink70, size: 14),
                const SizedBox(width: 2),
                Text(mission.dist, style: const TextStyle(color: ink70, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 6),
            Text(mission.title, style: const TextStyle(color: ink, fontWeight: FontWeight.w600, fontSize: 16)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(mission.subtitle, style: const TextStyle(color: ink70, fontSize: 13, height: 1.4)),
            ),
            Row(
              children: [
                XpChip(xp: mission.xp),
                if (mission.brl != '—') ...[
                  const SizedBox(width: 6),
                  BrlChip(amount: mission.brl),
                ],
                const Spacer(),
                const Icon(Icons.access_time, color: ink50, size: 12),
                const SizedBox(width: 2),
                Text(mission.time, style: const TextStyle(color: ink50, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
