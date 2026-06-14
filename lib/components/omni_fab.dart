import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class OmniFab extends StatelessWidget {
  final VoidCallback onTap;

  const OmniFab({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onTap,
      backgroundColor: coral,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 8,
      child: const Icon(Icons.add, size: 26),
    );
  }
}
