import 'package:flutter/material.dart';

import '../app/app_colors.dart';

class PremiumPage extends StatelessWidget {
  final Widget child;

  const PremiumPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bg,
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topRight,
            radius: 1.2,
            colors: [Color(0xFF22124A), AppColors.bg],
          ),
        ),
        child: SafeArea(child: child),
      ),
    );
  }
}
