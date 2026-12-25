import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/leaderboard_entry.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';

/// Arena-style podium Leaderboard inspired by classic mobile game clash boards,
/// themed with Questify's splash palette (#6941E2, #366BE5, #04D6D3, Gold).
class LeaderboardTab extends StatefulWidget {
  final UserProfile profile;
  final List<Mission> missions;
  final VoidCallback? onClose;

  const LeaderboardTab({
    super.key,
    required this.profile,
    this.missions = const [],
    this.onClose,
  });

  @override
  State<LeaderboardTab> createState() => _LeaderboardTabState();
}

class _LeaderboardTabState extends State<LeaderboardTab> {
  final Random _random = Random();
  late List<LeaderboardEntry> _bots;
  Timer? _botTimer;
  bool _weeklyMode = true;
  int _multiplierIndex = 3; // x1, x2, x4, x6, x10

  static const _multipliers = ['x1', 'x2', 'x4', 'x6', 'x10'];

  @override
  void initState() {
    super.initState();
    _bots = LeaderboardBots.createInitialBots();
    _botTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      _simulateBotProgress();
    });
  }

  @override
  void dispose() {
    _botTimer?.cancel();
    super.dispose();
  }

  void _simulateBotProgress() {
    if (_bots.isEmpty) return;
    final idx = _random.nextInt(_bots.length);
    final bump = 5 + _random.nextInt(25);
    setState(() {
      _bots[idx] = _bots[idx].copyWith(points: _bots[idx].points + bump);
    });
  }

  int get _userPoints {
    final completed = widget.missions
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final stars = widget.missions.fold<int>(0, (s, m) => s + m.stars);
    final raw =
        widget.profile.leaderboardPoints +
        (completed * 60) +
        (stars * 20) +
        (widget.profile.gems * 5);
    return _weeklyMode ? raw : (raw * 1.4).round();
  }

  List<LeaderboardEntry> _buildRanking() {
    final list = _bots
        .map(
          (b) => _weeklyMode ? b : b.copyWith(points: (b.points * 1.4).round()),
        )
        .toList();
    list.add(
      LeaderboardEntry(
        id: 'current_user',
        name: widget.profile.name,
        characterId: widget.profile.characterId,
        profession: widget.profile.profession,
        points: _userPoints,
        isBot: false,
      ),
    );
    list.sort((a, b) => b.points.compareTo(a.points));
    return list;
  }

  void _showInfoDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Aturan Arena Rank',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Selesaikan misi, kumpulkan bintang, dan menangkan Challenge untuk menaikkan poin. Tiga peringkat teratas di akhir musim mendapat hadiah koin spesial!',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ranking = _buildRanking();
    final top1 = ranking.isNotEmpty ? ranking[0] : null;
    final top2 = ranking.length > 1 ? ranking[1] : null;
    final top3 = ranking.length > 2 ? ranking[2] : null;
    final rest = ranking.length > 3 ? ranking.sublist(3) : <LeaderboardEntry>[];
    final userRankIdx = ranking.indexWhere((e) => !e.isBot);
    final userRank = userRankIdx == -1 ? ranking.length : userRankIdx + 1;
    final userEntry = userRankIdx == -1 ? null : ranking[userRankIdx];

    return Scaffold(
      body: Stack(
        children: [
          // Deep Questify Arena Sky Background + Colosseum arches
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.36, 0.72, 1.0],
                  colors: [
                    Color(0xFF366BE5),
                    Color(0xFF6941E2),
                    Color(0xFF04D6D3),
                    Color(0xFF1E1B4B),
                  ],
                ),
              ),
              child: CustomPaint(painter: _ArenaArchPainter()),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Top Row: Info (left) + Scroll Title Banner (center) + Close (right)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _RoundHeaderButton(
                        icon: Icons.info_outline_rounded,
                        colors: const [Color(0xFF5E8BF2), Color(0xFF366BE5)],
                        lipColor: const Color(0xFF1F47AA),
                        onTap: _showInfoDialog,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFF3B0), Color(0xFFF5B700)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFFFFBEB),
                            width: 2.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFFB4690E),
                              offset: Offset(0, 4),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: const GameStrokeText(
                          'LEADERBOARD',
                          fontSize: 20,
                          fillColor: Colors.white,
                          strokeColor: Color(0xFF78350F),
                          strokeWidth: 4,
                        ),
                      ),
                      _RoundHeaderButton(
                        icon: Icons.close_rounded,
                        colors: const [Color(0xFFFF7A9A), Color(0xFFE11D48)],
                        lipColor: const Color(0xFF881337),
                        onTap:
                            widget.onClose ??
                            () {
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              }
                            },
                      ),
                    ],
                  ),
                ),

                // Mode Multiplier / Streak Strip (inspired by x1..x10 Shield Clash bar)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B1FA6),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFFFE54C),
                        width: 2.4,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF281270),
                          offset: Offset(0, 3.5),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Row(
                      children: List.generate(_multipliers.length, (i) {
                        final active = i == _multiplierIndex;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _multiplierIndex = i;
                              _weeklyMode = i >= 2;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                gradient: active
                                    ? const LinearGradient(
                                        colors: [
                                          Color(0xFFFFEE58),
                                          Color(0xFFF5B700),
                                        ],
                                      )
                                    : null,
                                color: active ? null : const Color(0xFFF3E8D2),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: active
                                    ? const [
                                        BoxShadow(
                                          color: Color(0xFFB4690E),
                                          offset: Offset(0, 2.5),
                                          blurRadius: 0,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Text(
                                _multipliers[i],
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? const Color(0xFF4B2500)
                                      : const Color(0xFF5D3A1A),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),

                // Season countdown pill
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFEE58), Color(0xFFF5B700)],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.timer_rounded,
                        size: 13,
                        color: Color(0xFF4B2500),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _weeklyMode ? 'Musiman • 1h 23j' : 'Semua Waktu',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF4B2500),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Scrollable Podium + Ranked List inside purple arena wall
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // 3-Step Arena Podium
                      if (top1 != null && top2 != null && top3 != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: _PodiumColumn(
                                  rank: 2,
                                  entry: top2,
                                  slabColors: const [
                                    Color(0xFFBAE6FD),
                                    Color(0xFF38BDF8),
                                  ],
                                  slabLip: const Color(0xFF0284C7),
                                  medalColor: const Color(0xFF38BDF8),
                                  rewardCoins: 500,
                                  pedestalHeight: 112,
                                  avatarSize: 70,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _PodiumColumn(
                                  rank: 1,
                                  entry: top1,
                                  slabColors: const [
                                    Color(0xFFFFEE58),
                                    Color(0xFFF5B700),
                                  ],
                                  slabLip: const Color(0xFFB4690E),
                                  medalColor: const Color(0xFFF5B700),
                                  rewardCoins: 1000,
                                  pedestalHeight: 132,
                                  avatarSize: 82,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _PodiumColumn(
                                  rank: 3,
                                  entry: top3,
                                  slabColors: const [
                                    Color(0xFFFDBA74),
                                    Color(0xFFF97316),
                                  ],
                                  slabLip: const Color(0xFFC2410C),
                                  medalColor: const Color(0xFFF97316),
                                  rewardCoins: 250,
                                  pedestalHeight: 102,
                                  avatarSize: 68,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Ranked List Container (#4 onward)
                      Container(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 102),
                        decoration: const BoxDecoration(
                          color: Color(0xFF3B1FA6),
                          border: Border(
                            top: BorderSide(
                              color: Color(0xFFFFE54C),
                              width: 3,
                            ),
                          ),
                        ),
                        child: Column(
                          children: List.generate(
                            rest.length.clamp(0, 22),
                            (i) => _RankedRowTile(
                              rank: i + 4,
                              entry: rest[i],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Pinned Current User Rank Bar at bottom (glowing gold/yellow!)
          if (userEntry != null)
            Positioned(
              left: 10,
              right: 10,
              bottom: MediaQuery.paddingOf(context).bottom + 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFEE58), Color(0xFFF5B700)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFFB4690E),
                      offset: Offset(0, 4),
                      blurRadius: 0,
                    ),
                    BoxShadow(
                      color: Color(0x55000000),
                      offset: Offset(0, 10),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text(
                        '$userRank',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.jomhuria(
                          fontSize: 32,
                          height: 0.85,
                          color: const Color(0xFF4B2500),
                        ),
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF6941E2),
                          width: 2,
                        ),
                      ),
                      child: IllustratedCharacter(
                        characterId: userEntry.characterId,
                        size: 36,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${userEntry.name} (Kamu)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF4B2500),
                        ),
                      ),
                    ),
                    _ScoreShieldPill(score: userEntry.points),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  final int rank;
  final LeaderboardEntry entry;
  final List<Color> slabColors;
  final Color slabLip;
  final Color medalColor;
  final int rewardCoins;
  final double pedestalHeight;
  final double avatarSize;

  const _PodiumColumn({
    required this.rank,
    required this.entry,
    required this.slabColors,
    required this.slabLip,
    required this.medalColor,
    required this.rewardCoins,
    required this.pedestalHeight,
    required this.avatarSize,
  });

  @override
  Widget build(BuildContext context) {
    final firstName = entry.name.split(' ').first;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Hero standing proudly on top of the podium slab!
        IllustratedCharacter(
          characterId: entry.characterId,
          size: avatarSize,
        ),
        // Colored 3D pedestal top cap + medal
        Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 22,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: slabColors,
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10),
                ),
                border: Border.all(color: Colors.white, width: 1.8),
                boxShadow: [
                  BoxShadow(
                    color: slabLip,
                    offset: const Offset(0, 4),
                    blurRadius: 0,
                  ),
                ],
              ),
            ),
            Positioned(
              top: -12,
              child: Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: medalColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x44000000),
                      offset: Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  '$rank',
                  style: GoogleFonts.jomhuria(
                    fontSize: 24,
                    height: 0.9,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        // Cream plaque body inside purple pedestal wall
        Container(
          height: pedestalHeight,
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(6, 12, 6, 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E7),
            border: Border.all(color: const Color(0xFF3B1FA6), width: 2.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                firstName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF4B2500),
                ),
              ),
              _ScoreShieldPill(score: entry.points, compact: true),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6941E2), Color(0xFF366BE5)],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFFFEE58), width: 1.4),
                ),
                child: Text(
                  '🪙 $rewardCoins',
                  style: GoogleFonts.poppins(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RankedRowTile extends StatelessWidget {
  final int rank;
  final LeaderboardEntry entry;

  const _RankedRowTile({required this.rank, required this.entry});

  @override
  Widget build(BuildContext context) {
    final isMe = !entry.isBot;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFFFFFBEB) : const Color(0xFFFFF8E7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMe ? const Color(0xFFF5B700) : const Color(0xFFE3C188),
          width: isMe ? 2.4 : 1.6,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFD9B277),
            offset: Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: GoogleFonts.jomhuria(
                fontSize: 28,
                height: 0.85,
                color: const Color(0xFF5D3A1A),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: const Color(0xFFEFEAFF),
              shape: BoxShape.circle,
              border: Border.all(
                color: isMe ? const Color(0xFFF5B700) : const Color(0xFF6941E2),
                width: 2,
              ),
            ),
            child: IllustratedCharacter(
              characterId: entry.characterId,
              size: 36,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF4B2500),
                  ),
                ),
                Text(
                  entry.profession.badgeLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6941E2),
                  ),
                ),
              ],
            ),
          ),
          _ScoreShieldPill(score: entry.points),
        ],
      ),
    );
  }
}

class _ScoreShieldPill extends StatelessWidget {
  final int score;
  final bool compact;

  const _ScoreShieldPill({required this.score, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 2.5 : 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD9B277), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shield_rounded,
            size: compact ? 13 : 15,
            color: const Color(0xFF366BE5),
          ),
          const SizedBox(width: 3),
          Text(
            '$score',
            style: GoogleFonts.poppins(
              fontSize: compact ? 10.5 : 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF4B2500),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundHeaderButton extends StatelessWidget {
  final IconData icon;
  final List<Color> colors;
  final Color lipColor;
  final VoidCallback onTap;

  const _RoundHeaderButton({
    required this.icon,
    required this.colors,
    required this.lipColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          border: Border.all(color: Colors.white, width: 2.2),
          boxShadow: [
            BoxShadow(color: lipColor, offset: const Offset(0, 3), blurRadius: 0),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

/// Subtle translucent colosseum arch silhouettes behind the arena podium.
class _ArenaArchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;

    final baseY = size.height * 0.42;
    for (var i = 0; i < 6; i++) {
      final w = size.width / 5.2;
      final x = i * (w - 6) - 10;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, baseY - 120 - (i % 2) * 18, w - 12, 160),
          topLeft: const Radius.circular(40),
          topRight: const Radius.circular(40),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
