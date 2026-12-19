import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../theme/app_colors.dart';

class ProfessionIllustration extends StatelessWidget {
  final CareerProfession profession;
  final double size;

  const ProfessionIllustration({
    super.key,
    required this.profession,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, iconColor, icon) = switch (profession) {
      CareerProfession.uiux => (
        const Color(0xFFEEF2FF),
        AppColors.indigo,
        Icons.design_services_rounded,
      ),
      CareerProfession.programmer => (
        const Color(0xFFECFDF5),
        const Color(0xFF059669),
        Icons.terminal_rounded,
      ),
      CareerProfession.dataAnalyst => (
        const Color(0xFFFEF3C7),
        const Color(0xFFD97706),
        Icons.insights_rounded,
      ),
      CareerProfession.cybersecurity => (
        AppColors.redSoft,
        AppColors.redText,
        Icons.security_rounded,
      ),
      CareerProfession.qaEngineer => (
        AppColors.aquaSoft,
        const Color(0xFF0E7490),
        Icons.bug_report_rounded,
      ),
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: iconColor.withValues(alpha: 0.22)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              width: size * 0.16,
              height: size * 0.16,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Icon(icon, size: size * 0.5, color: iconColor),
        ],
      ),
    );
  }
}
