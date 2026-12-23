import 'package:flutter/material.dart';

import '../models/user_profile.dart';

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
      CareerProfession.programmer => (
        const Color(0xFFE0F2FE),
        const Color(0xFF0284C7),
        Icons.language_rounded,
      ),
      CareerProfession.cybersecurity => (
        const Color(0xFFDCFCE7),
        const Color(0xFF059669),
        Icons.phone_iphone_rounded,
      ),
      CareerProfession.qaEngineer => (
        const Color(0xFFEDE9FE),
        const Color(0xFF7C3AED),
        Icons.sports_esports_rounded,
      ),
      CareerProfession.dataAnalyst => (
        const Color(0xFFFEF3C7),
        const Color(0xFFD97706),
        Icons.insights_rounded,
      ),
      CareerProfession.uiux => (
        const Color(0xFFFCE7F3),
        const Color(0xFFDB2777),
        Icons.design_services_rounded,
      ),
      _ => (
        const Color(0xFFE0F2FE),
        const Color(0xFF0284C7),
        Icons.code_rounded,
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
