import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract final class AppTextStyles {
  static const sectionLabel = TextStyle(
    color: ink70,
    fontSize: 11,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.6,
  );

  static const caption = TextStyle(color: ink50, fontSize: 11);
  static const subtitle = TextStyle(color: ink70, fontSize: 12);
  static const cardTitle = TextStyle(color: ink, fontWeight: FontWeight.w600, fontSize: 14);
}
