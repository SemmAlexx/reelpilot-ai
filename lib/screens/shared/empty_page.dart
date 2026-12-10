import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../widgets/premium_page.dart';
import '../../widgets/reelpilot_logo.dart';

class EmptyPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptyPage({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumPage(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 18),
            const ReelPilotLogo(),
            const Spacer(),
            Container(
              height: 88,
              width: 88,
              decoration: BoxDecoration(
                color: AppColors.purple.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.purple, size: 42),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.45),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
