import 'package:flutter/material.dart';

enum HomeFeatureType {
  bazi,
  tarot,
}

@immutable
class MenuFeature {
  const MenuFeature({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.imagePath,
    required this.isEmphasized,
  });

  final HomeFeatureType type;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final String imagePath;
  final bool isEmphasized;
}