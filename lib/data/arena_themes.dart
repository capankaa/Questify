import 'package:flutter/material.dart';

import '../models/user_profile.dart';

class ArenaTheme {
  final int index;
  final String name;
  final String subtitle;
  final String imageAsset;
  final Color groundColor;
  final Color hillColor;
  final Color hillDarkColor;
  final Color accentColor;
  final IconData icon;

  const ArenaTheme({
    required this.index,
    required this.name,
    required this.subtitle,
    required this.imageAsset,
    required this.groundColor,
    required this.hillColor,
    required this.hillDarkColor,
    required this.accentColor,
    required this.icon,
  });
}

class ArenaThemes {
  static const List<ArenaTheme> all = [
    ArenaTheme(
      index: 0,
      name: 'Lembah Pemula',
      subtitle: 'Arena 1 • Fondasi Dasar',
      imageAsset: 'assets/images/arena_1.jpg',
      groundColor: Color(0xFFFEF3C7),
      hillColor: Color(0xFF4ADE80),
      hillDarkColor: Color(0xFF15803D),
      accentColor: Color(0xFF16A34A),
      icon: Icons.park_rounded,
    ),
    ArenaTheme(
      index: 1,
      name: 'Hutan Strategi',
      subtitle: 'Arena 2 • Alur & Struktur',
      imageAsset: 'assets/images/arena_2.jpg',
      groundColor: Color(0xFFD1FAE5),
      hillColor: Color(0xFF10B981),
      hillDarkColor: Color(0xFF065F46),
      accentColor: Color(0xFF059669),
      icon: Icons.forest_rounded,
    ),
    ArenaTheme(
      index: 2,
      name: 'Ngarai Tantangan',
      subtitle: 'Arena 3 • Sistem & Eksekusi',
      imageAsset: 'assets/images/arena_3.jpg',
      groundColor: Color(0xFFFFEDD5),
      hillColor: Color(0xFFFB923C),
      hillDarkColor: Color(0xFF9A3412),
      accentColor: Color(0xFFEA580C),
      icon: Icons.landscape_rounded,
    ),
    ArenaTheme(
      index: 3,
      name: 'Puncak Salju',
      subtitle: 'Arena 4 • Pengujian & Validasi',
      imageAsset: 'assets/images/arena_4.jpg',
      groundColor: Color(0xFFE0F2FE),
      hillColor: Color(0xFF38BDF8),
      hillDarkColor: Color(0xFF0369A1),
      accentColor: Color(0xFF0284C7),
      icon: Icons.ac_unit_rounded,
    ),
    ArenaTheme(
      index: 4,
      name: 'Benteng Puncak',
      subtitle: 'Arena 5 • Final Portofolio',
      imageAsset: 'assets/images/arena_5.jpg',
      groundColor: Color(0xFFEEF2FF),
      hillColor: Color(0xFF818CF8),
      hillDarkColor: Color(0xFF3730A3),
      accentColor: Color(0xFF4F46E5),
      icon: Icons.castle_rounded,
    ),
  ];

  static const List<ArenaTheme> _programmerArenas = [
    ArenaTheme(
      index: 0,
      name: 'Gerbang Git & Clean Code',
      subtitle: 'Sektor 1 • Tech Circuit',
      imageAsset: 'assets/images/map_programmer.jpg',
      groundColor: Color(0xFF0F172A),
      hillColor: Color(0xFF22D3EE),
      hillDarkColor: Color(0xFF0E7490),
      accentColor: Color(0xFF06B6D4),
      icon: Icons.terminal_rounded,
    ),
    ArenaTheme(
      index: 1,
      name: 'Sirkuit REST API',
      subtitle: 'Sektor 2 • Data Stream',
      imageAsset: 'assets/images/map_programmer.jpg',
      groundColor: Color(0xFF0F172A),
      hillColor: Color(0xFF38BDF8),
      hillDarkColor: Color(0xFF0369A1),
      accentColor: Color(0xFF0284C7),
      icon: Icons.hub_rounded,
    ),
    ArenaTheme(
      index: 2,
      name: 'Benteng Unit Test',
      subtitle: 'Sektor 3 • Quality Shield',
      imageAsset: 'assets/images/map_programmer.jpg',
      groundColor: Color(0xFF0F172A),
      hillColor: Color(0xFF34D399),
      hillDarkColor: Color(0xFF047857),
      accentColor: Color(0xFF10B981),
      icon: Icons.verified_user_rounded,
    ),
    ArenaTheme(
      index: 3,
      name: 'Brankas Offline Storage',
      subtitle: 'Sektor 4 • Local Core',
      imageAsset: 'assets/images/map_programmer.jpg',
      groundColor: Color(0xFF0F172A),
      hillColor: Color(0xFF818CF8),
      hillDarkColor: Color(0xFF3730A3),
      accentColor: Color(0xFF6366F1),
      icon: Icons.storage_rounded,
    ),
    ArenaTheme(
      index: 4,
      name: 'Menara Rilis & Demo',
      subtitle: 'Sektor 5 • Production',
      imageAsset: 'assets/images/map_programmer.jpg',
      groundColor: Color(0xFF0F172A),
      hillColor: Color(0xFFFDE047),
      hillDarkColor: Color(0xFFB45309),
      accentColor: Color(0xFFF59E0B),
      icon: Icons.rocket_launch_rounded,
    ),
  ];

  static const List<ArenaTheme> _dataArenas = [
    ArenaTheme(
      index: 0,
      name: 'Kawah Pembersihan Data',
      subtitle: 'Orbit 1 • Raw Data',
      imageAsset: 'assets/images/map_data.jpg',
      groundColor: Color(0xFF1E1B4B),
      hillColor: Color(0xFF38BDF8),
      hillDarkColor: Color(0xFF0369A1),
      accentColor: Color(0xFF0284C7),
      icon: Icons.cleaning_services_rounded,
    ),
    ArenaTheme(
      index: 1,
      name: 'Kuil Query SQL',
      subtitle: 'Orbit 2 • Database',
      imageAsset: 'assets/images/map_data.jpg',
      groundColor: Color(0xFF1E1B4B),
      hillColor: Color(0xFF818CF8),
      hillDarkColor: Color(0xFF3730A3),
      accentColor: Color(0xFF4F46E5),
      icon: Icons.table_chart_rounded,
    ),
    ArenaTheme(
      index: 2,
      name: 'Cermin Dashboard KPI',
      subtitle: 'Orbit 3 • Visualisasi',
      imageAsset: 'assets/images/map_data.jpg',
      groundColor: Color(0xFF1E1B4B),
      hillColor: Color(0xFFA78BFA),
      hillDarkColor: Color(0xFF5B21B6),
      accentColor: Color(0xFF7C3AED),
      icon: Icons.bar_chart_rounded,
    ),
    ArenaTheme(
      index: 3,
      name: 'Lab Eksperimen A/B',
      subtitle: 'Orbit 4 • Hipotesis',
      imageAsset: 'assets/images/map_data.jpg',
      groundColor: Color(0xFF1E1B4B),
      hillColor: Color(0xFF2DD4BF),
      hillDarkColor: Color(0xFF0F766E),
      accentColor: Color(0xFF0D9488),
      icon: Icons.science_rounded,
    ),
    ArenaTheme(
      index: 4,
      name: 'Observatorium Eksekutif',
      subtitle: 'Orbit 5 • Storytelling',
      imageAsset: 'assets/images/map_data.jpg',
      groundColor: Color(0xFF1E1B4B),
      hillColor: Color(0xFFFBBF24),
      hillDarkColor: Color(0xFFB45309),
      accentColor: Color(0xFFD97706),
      icon: Icons.auto_graph_rounded,
    ),
  ];

  static const List<ArenaTheme> _cybersecurityArenas = [
    ArenaTheme(
      index: 0,
      name: 'Gerbang Fundamental Keamanan',
      subtitle: 'Distrik 1 • CIA Triad',
      imageAsset: 'assets/images/map_programmer.jpg',
      groundColor: Color(0xFFFFF1F2),
      hillColor: Color(0xFFFB7185),
      hillDarkColor: Color(0xFFBE123C),
      accentColor: Color(0xFFE11D48),
      icon: Icons.shield_rounded,
    ),
    ArenaTheme(
      index: 1,
      name: 'Benteng Jaringan & Firewall',
      subtitle: 'Distrik 2 • Network Sec',
      imageAsset: 'assets/images/map_programmer.jpg',
      groundColor: Color(0xFFFFF1F2),
      hillColor: Color(0xFFF43F5E),
      hillDarkColor: Color(0xFF9F1239),
      accentColor: Color(0xFFBE123C),
      icon: Icons.lan_rounded,
    ),
    ArenaTheme(
      index: 2,
      name: 'Lab OWASP & Web Security',
      subtitle: 'Distrik 3 • AppSec',
      imageAsset: 'assets/images/map_programmer.jpg',
      groundColor: Color(0xFFFFF1F2),
      hillColor: Color(0xFF818CF8),
      hillDarkColor: Color(0xFF4338CA),
      accentColor: Color(0xFF4F46E5),
      icon: Icons.security_rounded,
    ),
    ArenaTheme(
      index: 3,
      name: 'Arena Threat Hunting & SOC',
      subtitle: 'Distrik 4 • Incident Response',
      imageAsset: 'assets/images/map_programmer.jpg',
      groundColor: Color(0xFFFFF1F2),
      hillColor: Color(0xFFC084FC),
      hillDarkColor: Color(0xFF7E22CE),
      accentColor: Color(0xFF9333EA),
      icon: Icons.radar_rounded,
    ),
    ArenaTheme(
      index: 4,
      name: 'Puncak Audit & Pentest Final',
      subtitle: 'Distrik 5 • Laporan Audit',
      imageAsset: 'assets/images/map_programmer.jpg',
      groundColor: Color(0xFFFFF1F2),
      hillColor: Color(0xFFFBBF24),
      hillDarkColor: Color(0xFFB45309),
      accentColor: Color(0xFFD97706),
      icon: Icons.verified_user_rounded,
    ),
  ];

  static const List<ArenaTheme> _qaArenas = [
    ArenaTheme(
      index: 0,
      name: 'Posko Dasar Pengujian',
      subtitle: 'Distrik 1 • STLC & Test Case',
      imageAsset: 'assets/images/map_data.jpg',
      groundColor: Color(0xFFECFEFF),
      hillColor: Color(0xFF22D3EE),
      hillDarkColor: Color(0xFF0E7490),
      accentColor: Color(0xFF0891B2),
      icon: Icons.fact_check_rounded,
    ),
    ArenaTheme(
      index: 1,
      name: 'Lembah Bug Hunting',
      subtitle: 'Distrik 2 • Defect Tracking',
      imageAsset: 'assets/images/map_data.jpg',
      groundColor: Color(0xFFECFEFF),
      hillColor: Color(0xFF2DD4BF),
      hillDarkColor: Color(0xFF0F766E),
      accentColor: Color(0xFF0D9488),
      icon: Icons.bug_report_rounded,
    ),
    ArenaTheme(
      index: 2,
      name: 'Jembatan API & Database Test',
      subtitle: 'Distrik 3 • Integration',
      imageAsset: 'assets/images/map_data.jpg',
      groundColor: Color(0xFFECFEFF),
      hillColor: Color(0xFF60A5FA),
      hillDarkColor: Color(0xFF1D4ED8),
      accentColor: Color(0xFF2563EB),
      icon: Icons.api_rounded,
    ),
    ArenaTheme(
      index: 3,
      name: 'Arena Automation Testing',
      subtitle: 'Distrik 4 • E2E & CI/CD',
      imageAsset: 'assets/images/map_data.jpg',
      groundColor: Color(0xFFECFEFF),
      hillColor: Color(0xFFA78BFA),
      hillDarkColor: Color(0xFF6D28D9),
      accentColor: Color(0xFF7C3AED),
      icon: Icons.smart_toy_rounded,
    ),
    ArenaTheme(
      index: 4,
      name: 'Puncak Release Readiness',
      subtitle: 'Distrik 5 • Sign-Off Final',
      imageAsset: 'assets/images/map_data.jpg',
      groundColor: Color(0xFFECFEFF),
      hillColor: Color(0xFFFBBF24),
      hillDarkColor: Color(0xFFB45309),
      accentColor: Color(0xFFD97706),
      icon: Icons.rocket_launch_rounded,
    ),
  ];

  static ArenaTheme byIndex(int idx) => all[idx.clamp(0, all.length - 1)];

  static ArenaTheme forProfession(CareerProfession profession, int idx) {
    final safeIdx = idx.clamp(0, 4);
    switch (profession) {
      case CareerProfession.uiux:
        return all[safeIdx];
      case CareerProfession.programmer:
        return _programmerArenas[safeIdx];
      case CareerProfession.dataAnalyst:
        return _dataArenas[safeIdx];
      case CareerProfession.cybersecurity:
        return _cybersecurityArenas[safeIdx];
      case CareerProfession.qaEngineer:
        return _qaArenas[safeIdx];
    }
  }
}
