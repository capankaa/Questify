// ignore_for_file: unreachable_switch_case
import 'package:flutter/material.dart';

import '../models/user_profile.dart';

class CareerMapStyle {
  final List<String> levelAssets; // 5 assets for Level 1..5 thumbnails
  final List<Color> levelTints; // subtle per-level atmospheric shift
  final List<Color> levelTopColors; // seamless vector gradient top (Level 1..5)
  final List<Color> levelBottomColors; // seamless vector gradient bottom (Level 1..5)
  final Color hillLight;
  final Color hillMid;
  final Color hillDark;
  final Color accentPrimary;
  final Color accentSecondary;
  final Color waterColor;
  final Color roadBaseColor;
  final Color roadDashColor;
  final Color roadShadowColor;
  final Color seamMistColor;
  final Color nodeTopColor;
  final Color nodeMidColor;
  final Color nodeLipColor;
  final Color nodeStrokeColor;
  final Color fallbackTopColor;
  final Color fallbackBottomColor;
  final bool flipOddLevels;
  final double pathFrequency;
  final double pathSwingRatio;
  final double nodeRadiusFactor;

  const CareerMapStyle({
    required this.levelAssets,
    required this.levelTints,
    required this.levelTopColors,
    required this.levelBottomColors,
    required this.hillLight,
    required this.hillMid,
    required this.hillDark,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.waterColor,
    required this.roadBaseColor,
    required this.roadDashColor,
    required this.roadShadowColor,
    required this.seamMistColor,
    required this.nodeTopColor,
    required this.nodeMidColor,
    required this.nodeLipColor,
    required this.nodeStrokeColor,
    required this.fallbackTopColor,
    required this.fallbackBottomColor,
    this.flipOddLevels = false,
    this.pathFrequency = 0.85,
    this.pathSwingRatio = 0.23,
    this.nodeRadiusFactor = 1.0,
  });

  static CareerMapStyle forProfession(CareerProfession profession) {
    switch (profession) {
      case CareerProfession.programmer:
      case CareerProfession.cybersecurity:
      case CareerProfession.qaEngineer:
      case CareerProfession.gameDev:
      case CareerProfession.mobileDev:
      case CareerProfession.webDev:
        return const CareerMapStyle(
          levelAssets: [
            'assets/images/map_web_dev.jpg',
            'assets/images/map_web_dev.jpg',
            'assets/images/map_web_dev.jpg',
            'assets/images/map_web_dev.jpg',
            'assets/images/map_web_dev.jpg',
          ],
          levelTints: [
            Color(0x00000000),
            Color(0x0A38BDF8),
            Color(0x16F59E0B),
            Color(0x1CF97316),
            Color(0x28312E81),
          ],
          // Sky-Harbor seamless climb: sunlit turquoise -> cerulean -> twilight indigo castle
          levelTopColors: [
            Color(0xFF7DD3FC),
            Color(0xFF38BDF8),
            Color(0xFF2596E8),
            Color(0xFF366BE5),
            Color(0xFF5443D6),
          ],
          levelBottomColors: [
            Color(0xFFBAE6FD),
            Color(0xFF7DD3FC),
            Color(0xFF38BDF8),
            Color(0xFF2596E8),
            Color(0xFF366BE5),
          ],
          hillLight: Color(0xFF4ADE80),
          hillMid: Color(0xFF22C55E),
          hillDark: Color(0xFF16A34A),
          accentPrimary: Color(0xFFF97316),
          accentSecondary: Color(0xFFFDE047),
          waterColor: Color(0xFF06D6D3),
          roadBaseColor: Color(0xFFFFF8E8),
          roadDashColor: Color(0xFF0284C7),
          roadShadowColor: Color(0x380E2E4A),
          seamMistColor: Color(0x55FFFFFF),
          nodeTopColor: Color(0xFF6CD4FF),
          nodeMidColor: Color(0xFF1A96D8),
          nodeLipColor: Color(0xFF0C5682),
          nodeStrokeColor: Color(0xFF073A59),
          fallbackTopColor: Color(0xFF5443D6),
          fallbackBottomColor: Color(0xFFBAE6FD),
          pathFrequency: 0.78,
          pathSwingRatio: 0.22,
          nodeRadiusFactor: 1.0,
        );
      case CareerProfession.cybersecurity:
        return const CareerMapStyle(
          levelAssets: [
            'assets/images/map_mobile_dev.jpg',
            'assets/images/map_mobile_dev.jpg',
            'assets/images/map_mobile_dev.jpg',
            'assets/images/map_mobile_dev.jpg',
            'assets/images/map_mobile_dev.jpg',
          ],
          levelTints: [
            Color(0x00000000),
            Color(0x0A2DD4BF),
            Color(0x16FACC15),
            Color(0x1CFB7185),
            Color(0x281E3A8A),
          ],
          // Tropical Island seamless climb: sunny mint-aqua -> lagoon -> sunset teal
          levelTopColors: [
            Color(0xFF5EEAD4),
            Color(0xFF2DD4BF),
            Color(0xFF06B6D4),
            Color(0xFF0284C7),
            Color(0xFF3B82F6),
          ],
          levelBottomColors: [
            Color(0xFFCCFBF1),
            Color(0xFF5EEAD4),
            Color(0xFF2DD4BF),
            Color(0xFF06B6D4),
            Color(0xFF0284C7),
          ],
          hillLight: Color(0xFFFDE68A),
          hillMid: Color(0xFF6EE7B7),
          hillDark: Color(0xFF10B981),
          accentPrimary: Color(0xFFFB7185),
          accentSecondary: Color(0xFFFACC15),
          waterColor: Color(0xFF7DD3FC),
          roadBaseColor: Color(0xFFFFF8E8),
          roadDashColor: Color(0xFF0D9488),
          roadShadowColor: Color(0x360C4A6E),
          seamMistColor: Color(0x55E0F7FA),
          nodeTopColor: Color(0xFF5CF2D6),
          nodeMidColor: Color(0xFF12B89A),
          nodeLipColor: Color(0xFF086E5C),
          nodeStrokeColor: Color(0xFF064A3E),
          fallbackTopColor: Color(0xFF3B82F6),
          fallbackBottomColor: Color(0xFFCCFBF1),
          pathFrequency: 0.88,
          pathSwingRatio: 0.24,
          nodeRadiusFactor: 1.0,
        );
      case CareerProfession.qaEngineer:
        return const CareerMapStyle(
          levelAssets: [
            'assets/images/map_game_dev.jpg',
            'assets/images/map_game_dev.jpg',
            'assets/images/map_game_dev.jpg',
            'assets/images/map_game_dev.jpg',
            'assets/images/map_game_dev.jpg',
          ],
          levelTints: [
            Color(0x00000000),
            Color(0x0A22C55E),
            Color(0x16F59E0B),
            Color(0x1C7C3AED),
            Color(0x281E1B4B),
          ],
          // Exact Questify loading-screen palette: meadow aqua -> blue -> violet castle!
          levelTopColors: [
            Color(0xFF3AD8C5),
            Color(0xFF04D6D3),
            Color(0xFF2395DC),
            Color(0xFF366BE5),
            Color(0xFF6941E2),
          ],
          levelBottomColors: [
            Color(0xFF6EE7B7),
            Color(0xFF3AD8C5),
            Color(0xFF04D6D3),
            Color(0xFF2395DC),
            Color(0xFF366BE5),
          ],
          hillLight: Color(0xFF4CE062),
          hillMid: Color(0xFF24C947),
          hillDark: Color(0xFF159B3B),
          accentPrimary: Color(0xFFF5B700),
          accentSecondary: Color(0xFF04D6D3),
          waterColor: Color(0xFF7DD3FC),
          roadBaseColor: Color(0xFFFFF8DC),
          roadDashColor: Color(0xFF16A34A),
          roadShadowColor: Color(0x3D14532D),
          seamMistColor: Color(0x4DFFFFFF),
          nodeTopColor: Color(0xFF9BE15D),
          nodeMidColor: Color(0xFF24C947),
          nodeLipColor: Color(0xFF15803D),
          nodeStrokeColor: Color(0xFF0F441E),
          fallbackTopColor: Color(0xFF6941E2),
          fallbackBottomColor: Color(0xFF6EE7B7),
          pathFrequency: 0.82,
          pathSwingRatio: 0.23,
          nodeRadiusFactor: 1.0,
        );
      case CareerProfession.dataAnalyst:
        return const CareerMapStyle(
          levelAssets: [
            'assets/images/map_data_analyst.jpg',
            'assets/images/map_data_analyst.jpg',
            'assets/images/map_data_analyst.jpg',
            'assets/images/map_data_analyst.jpg',
            'assets/images/map_data_analyst.jpg',
          ],
          levelTints: [
            Color(0x00000000),
            Color(0x0EA78BFA),
            Color(0x16FDBA74),
            Color(0x1C6366F1),
            Color(0x2A1E1B4B),
          ],
          // Starlight Observatory seamless climb: lavender -> periwinkle -> deep violet gold
          levelTopColors: [
            Color(0xFFC4B5FD),
            Color(0xFFA78BFA),
            Color(0xFF818CF8),
            Color(0xFF6366F1),
            Color(0xFF4F46E5),
          ],
          levelBottomColors: [
            Color(0xFFEDE9FE),
            Color(0xFFC4B5FD),
            Color(0xFFA78BFA),
            Color(0xFF818CF8),
            Color(0xFF6366F1),
          ],
          hillLight: Color(0xFFDDD6FE),
          hillMid: Color(0xFF8B5CF6),
          hillDark: Color(0xFF5B21B6),
          accentPrimary: Color(0xFFF59E0B),
          accentSecondary: Color(0xFF2DD4BF),
          waterColor: Color(0xFF67E8F9),
          roadBaseColor: Color(0xFFFFFBEB),
          roadDashColor: Color(0xFFD97706),
          roadShadowColor: Color(0x3D2E1065),
          seamMistColor: Color(0x55FCE7F3),
          nodeTopColor: Color(0xFFD8B4FE),
          nodeMidColor: Color(0xFF8B5CF6),
          nodeLipColor: Color(0xFF4C1D95),
          nodeStrokeColor: Color(0xFF2E1065),
          fallbackTopColor: Color(0xFF4F46E5),
          fallbackBottomColor: Color(0xFFEDE9FE),
          pathFrequency: 0.72,
          pathSwingRatio: 0.24,
          nodeRadiusFactor: 1.0,
        );
      case CareerProfession.uiux:
        return const CareerMapStyle(
          levelAssets: [
            'assets/images/map_uiux.jpg',
            'assets/images/map_uiux.jpg',
            'assets/images/map_uiux.jpg',
            'assets/images/map_uiux.jpg',
            'assets/images/map_uiux.jpg',
          ],
          levelTints: [
            Color(0x00000000),
            Color(0x0CF472B6),
            Color(0x14FDBA74),
            Color(0x1CC084FC),
            Color(0x284C1D95),
          ],
          // Sakura Painter's Valley seamless climb: cream-blush -> rose -> pastel violet
          levelTopColors: [
            Color(0xFFFBCFE8),
            Color(0xFFF9A8D4),
            Color(0xFFF472B6),
            Color(0xFFD96CC8),
            Color(0xFF9362E0),
          ],
          levelBottomColors: [
            Color(0xFFFFF1F2),
            Color(0xFFFBCFE8),
            Color(0xFFF9A8D4),
            Color(0xFFF472B6),
            Color(0xFFD96CC8),
          ],
          hillLight: Color(0xFFBBF7D0),
          hillMid: Color(0xFF86EFAC),
          hillDark: Color(0xFF4ADE80),
          accentPrimary: Color(0xFFEC4899),
          accentSecondary: Color(0xFFFDE047),
          waterColor: Color(0xFF7DD3FC),
          roadBaseColor: Color(0xFFFFF8F3),
          roadDashColor: Color(0xFFDB2777),
          roadShadowColor: Color(0x325C1F3B),
          seamMistColor: Color(0x55FCE7F3),
          nodeTopColor: Color(0xFFFFA3C7),
          nodeMidColor: Color(0xFFEC4899),
          nodeLipColor: Color(0xFF9D174D),
          nodeStrokeColor: Color(0xFF6B0F34),
          fallbackTopColor: Color(0xFF9362E0),
          fallbackBottomColor: Color(0xFFFFF1F2),
          pathFrequency: 0.80,
          pathSwingRatio: 0.22,
          nodeRadiusFactor: 1.0,
        );
    }
  }
}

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
      name: 'Lembah Sakura',
      subtitle: 'Level 1 • Dasar Visual',
      imageAsset: 'assets/images/map_uiux.jpg',
      groundColor: Color(0xFFFFF1F2),
      hillColor: Color(0xFFF472B6),
      hillDarkColor: Color(0xFF9D174D),
      accentColor: Color(0xFFEC4899),
      icon: Icons.local_florist_rounded,
    ),
    ArenaTheme(
      index: 1,
      name: 'Taman Warna',
      subtitle: 'Level 2 • Alur & Wireframe',
      imageAsset: 'assets/images/map_uiux.jpg',
      groundColor: Color(0xFFFFEDD5),
      hillColor: Color(0xFFFB923C),
      hillDarkColor: Color(0xFFC2410C),
      accentColor: Color(0xFFF97316),
      icon: Icons.palette_rounded,
    ),
    ArenaTheme(
      index: 2,
      name: 'Desa Prototipe',
      subtitle: 'Level 3 • Interaksi',
      imageAsset: 'assets/images/map_uiux.jpg',
      groundColor: Color(0xFFECFDF5),
      hillColor: Color(0xFF34D399),
      hillDarkColor: Color(0xFF047857),
      accentColor: Color(0xFF10B981),
      icon: Icons.touch_app_rounded,
    ),
    ArenaTheme(
      index: 3,
      name: 'Bukit Aksesibel',
      subtitle: 'Level 4 • Usability Test',
      imageAsset: 'assets/images/map_uiux.jpg',
      groundColor: Color(0xFFE0F2FE),
      hillColor: Color(0xFF38BDF8),
      hillDarkColor: Color(0xFF0369A1),
      accentColor: Color(0xFF0284C7),
      icon: Icons.accessibility_new_rounded,
    ),
    ArenaTheme(
      index: 4,
      name: 'Istana Desain',
      subtitle: 'Level 5 • Portofolio Final',
      imageAsset: 'assets/images/map_uiux.jpg',
      groundColor: Color(0xFFF3E8FF),
      hillColor: Color(0xFFC084FC),
      hillDarkColor: Color(0xFF6B21A8),
      accentColor: Color(0xFF9333EA),
      icon: Icons.auto_awesome_rounded,
    ),
  ];

  static const List<ArenaTheme> _webDevArenas = [
    ArenaTheme(
      index: 0,
      name: 'Pelabuhan HTML & CSS',
      subtitle: 'Level 1 • Sky Harbor',
      imageAsset: 'assets/images/map_web_dev.jpg',
      groundColor: Color(0xFFE0F2FE),
      hillColor: Color(0xFF38BDF8),
      hillDarkColor: Color(0xFF0369A1),
      accentColor: Color(0xFF0284C7),
      icon: Icons.sailing_rounded,
    ),
    ArenaTheme(
      index: 1,
      name: 'Jembatan JavaScript',
      subtitle: 'Level 2 • Windmill Isle',
      imageAsset: 'assets/images/map_web_dev.jpg',
      groundColor: Color(0xFFFEF3C7),
      hillColor: Color(0xFFFBBF24),
      hillDarkColor: Color(0xFFB45309),
      accentColor: Color(0xFFF59E0B),
      icon: Icons.bolt_rounded,
    ),
    ArenaTheme(
      index: 2,
      name: 'Kota Framework',
      subtitle: 'Level 3 • Frontend Plaza',
      imageAsset: 'assets/images/map_web_dev.jpg',
      groundColor: Color(0xFFECFEFF),
      hillColor: Color(0xFF22D3EE),
      hillDarkColor: Color(0xFF0E7490),
      accentColor: Color(0xFF06B6D4),
      icon: Icons.layers_rounded,
    ),
    ArenaTheme(
      index: 3,
      name: 'Menara API & Server',
      subtitle: 'Level 4 • Cloud Harbor',
      imageAsset: 'assets/images/map_web_dev.jpg',
      groundColor: Color(0xFFE0E7FF),
      hillColor: Color(0xFF818CF8),
      hillDarkColor: Color(0xFF3730A3),
      accentColor: Color(0xFF4F46E5),
      icon: Icons.cloud_done_rounded,
    ),
    ArenaTheme(
      index: 4,
      name: 'Puncak Deploy Web',
      subtitle: 'Level 5 • Production Sky',
      imageAsset: 'assets/images/map_web_dev.jpg',
      groundColor: Color(0xFFFFEDD5),
      hillColor: Color(0xFFFB923C),
      hillDarkColor: Color(0xFF9A3412),
      accentColor: Color(0xFFEA580C),
      icon: Icons.rocket_launch_rounded,
    ),
  ];

  static const List<ArenaTheme> _mobileDevArenas = [
    ArenaTheme(
      index: 0,
      name: 'Pantai Widget',
      subtitle: 'Level 1 • Sunny Cove',
      imageAsset: 'assets/images/map_mobile_dev.jpg',
      groundColor: Color(0xFFCCFBF1),
      hillColor: Color(0xFF2DD4BF),
      hillDarkColor: Color(0xFF0F766E),
      accentColor: Color(0xFF14B8A6),
      icon: Icons.beach_access_rounded,
    ),
    ArenaTheme(
      index: 1,
      name: 'Dermaga Navigasi',
      subtitle: 'Level 2 • Boardwalk Bay',
      imageAsset: 'assets/images/map_mobile_dev.jpg',
      groundColor: Color(0xFFE0F2FE),
      hillColor: Color(0xFF38BDF8),
      hillDarkColor: Color(0xFF0369A1),
      accentColor: Color(0xFF0284C7),
      icon: Icons.explore_rounded,
    ),
    ArenaTheme(
      index: 2,
      name: 'Pulau State & API',
      subtitle: 'Level 3 • Lagoon Dock',
      imageAsset: 'assets/images/map_mobile_dev.jpg',
      groundColor: Color(0xFFFEF9C3),
      hillColor: Color(0xFFFACC15),
      hillDarkColor: Color(0xFFA16207),
      accentColor: Color(0xFFEAB308),
      icon: Icons.sync_rounded,
    ),
    ArenaTheme(
      index: 3,
      name: 'Mercusuar Performa',
      subtitle: 'Level 4 • Offline & Test',
      imageAsset: 'assets/images/map_mobile_dev.jpg',
      groundColor: Color(0xFFFFE4E6),
      hillColor: Color(0xFFFB7185),
      hillDarkColor: Color(0xFFBE123C),
      accentColor: Color(0xFFF43F5E),
      icon: Icons.speed_rounded,
    ),
    ArenaTheme(
      index: 4,
      name: 'Pelabuhan Rilis App',
      subtitle: 'Level 5 • Play & App Store',
      imageAsset: 'assets/images/map_mobile_dev.jpg',
      groundColor: Color(0xFFDCFCE7),
      hillColor: Color(0xFF4ADE80),
      hillDarkColor: Color(0xFF15803D),
      accentColor: Color(0xFF22C55E),
      icon: Icons.phone_iphone_rounded,
    ),
  ];

  static const List<ArenaTheme> _gameDevArenas = [
    ArenaTheme(
      index: 0,
      name: 'Padang Mekanika',
      subtitle: 'Level 1 • Emerald Meadow',
      imageAsset: 'assets/images/map_game_dev.jpg',
      groundColor: Color(0xFFDCFCE7),
      hillColor: Color(0xFF4ADE80),
      hillDarkColor: Color(0xFF15803D),
      accentColor: Color(0xFF22C55E),
      icon: Icons.sports_esports_rounded,
    ),
    ArenaTheme(
      index: 1,
      name: 'Hutan Fisika & Aksi',
      subtitle: 'Level 2 • Lantern Woods',
      imageAsset: 'assets/images/map_game_dev.jpg',
      groundColor: Color(0xFFD1FAE5),
      hillColor: Color(0xFF10B981),
      hillDarkColor: Color(0xFF065F46),
      accentColor: Color(0xFF059669),
      icon: Icons.forest_rounded,
    ),
    ArenaTheme(
      index: 2,
      name: 'Jembatan Level Design',
      subtitle: 'Level 3 • Mossy Ruins',
      imageAsset: 'assets/images/map_game_dev.jpg',
      groundColor: Color(0xFFFEF3C7),
      hillColor: Color(0xFFFBBF24),
      hillDarkColor: Color(0xFFB45309),
      accentColor: Color(0xFFD97706),
      icon: Icons.terrain_rounded,
    ),
    ArenaTheme(
      index: 3,
      name: 'Menara AI & Audio',
      subtitle: 'Level 4 • Mystic Brook',
      imageAsset: 'assets/images/map_game_dev.jpg',
      groundColor: Color(0xFFE0F2FE),
      hillColor: Color(0xFF38BDF8),
      hillDarkColor: Color(0xFF0369A1),
      accentColor: Color(0xFF0284C7),
      icon: Icons.graphic_eq_rounded,
    ),
    ArenaTheme(
      index: 4,
      name: 'Kastil Rilis Game',
      subtitle: 'Level 5 • Kingdom Keep',
      imageAsset: 'assets/images/map_game_dev.jpg',
      groundColor: Color(0xFFEDE9FE),
      hillColor: Color(0xFFA78BFA),
      hillDarkColor: Color(0xFF5B21B6),
      accentColor: Color(0xFF7C3AED),
      icon: Icons.castle_rounded,
    ),
  ];

  static const List<ArenaTheme> _dataArenas = [
    ArenaTheme(
      index: 0,
      name: 'Kebun Data Mentah',
      subtitle: 'Level 1 • Twilight Garden',
      imageAsset: 'assets/images/map_data_analyst.jpg',
      groundColor: Color(0xFFEDE9FE),
      hillColor: Color(0xFFA78BFA),
      hillDarkColor: Color(0xFF5B21B6),
      accentColor: Color(0xFF7C3AED),
      icon: Icons.cleaning_services_rounded,
    ),
    ArenaTheme(
      index: 1,
      name: 'Teras Query SQL',
      subtitle: 'Level 2 • Starlight Terrace',
      imageAsset: 'assets/images/map_data_analyst.jpg',
      groundColor: Color(0xFFE0E7FF),
      hillColor: Color(0xFF818CF8),
      hillDarkColor: Color(0xFF3730A3),
      accentColor: Color(0xFF4F46E5),
      icon: Icons.table_chart_rounded,
    ),
    ArenaTheme(
      index: 2,
      name: 'Cermin Dashboard KPI',
      subtitle: 'Level 3 • Copper Dome',
      imageAsset: 'assets/images/map_data_analyst.jpg',
      groundColor: Color(0xFFFFEDD5),
      hillColor: Color(0xFFFB923C),
      hillDarkColor: Color(0xFFC2410C),
      accentColor: Color(0xFFF97316),
      icon: Icons.bar_chart_rounded,
    ),
    ArenaTheme(
      index: 3,
      name: 'Lab Eksperimen A/B',
      subtitle: 'Level 4 • Cloud Waterfall',
      imageAsset: 'assets/images/map_data_analyst.jpg',
      groundColor: Color(0xFFCCFBF1),
      hillColor: Color(0xFF2DD4BF),
      hillDarkColor: Color(0xFF0F766E),
      accentColor: Color(0xFF0D9488),
      icon: Icons.science_rounded,
    ),
    ArenaTheme(
      index: 4,
      name: 'Observatorium Insight',
      subtitle: 'Level 5 • Golden Star',
      imageAsset: 'assets/images/map_data_analyst.jpg',
      groundColor: Color(0xFFFEF3C7),
      hillColor: Color(0xFFFBBF24),
      hillDarkColor: Color(0xFFB45309),
      accentColor: Color(0xFFD97706),
      icon: Icons.auto_graph_rounded,
    ),
  ];

  static ArenaTheme byIndex(int idx) => all[idx.clamp(0, all.length - 1)];

  static ArenaTheme forProfession(CareerProfession profession, int idx) {
    final safeIdx = idx.clamp(0, 4);
    switch (profession) {
      case CareerProfession.programmer:
      case CareerProfession.cybersecurity:
      case CareerProfession.qaEngineer:
      case CareerProfession.gameDev:
      case CareerProfession.mobileDev:
      case CareerProfession.webDev:
        return _webDevArenas[safeIdx];
      case CareerProfession.cybersecurity:
        return _mobileDevArenas[safeIdx];
      case CareerProfession.qaEngineer:
        return _gameDevArenas[safeIdx];
      case CareerProfession.dataAnalyst:
        return _dataArenas[safeIdx];
      case CareerProfession.uiux:
        return all[safeIdx];
    }
  }
}
