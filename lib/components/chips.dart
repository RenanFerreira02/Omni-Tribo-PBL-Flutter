import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class XpChip extends StatelessWidget {
  final int xp;

  const XpChip({super.key, required this.xp});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: amberLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bolt_outlined, color: amber, size: 12),
          const SizedBox(width: 4),
          Text(
            '+$xp XP',
            style: const TextStyle(color: amber, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class BrlChip extends StatelessWidget {
  final String amount;

  const BrlChip({super.key, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: greenLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'R\$ $amount',
        style: const TextStyle(color: greenDark, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
