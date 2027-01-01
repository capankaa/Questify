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
  bool _filterByMyRole = false;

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
    return widget.profile.leaderboardPoints +
        (completed * 60) +
        (stars * 20) +
        (widget.profile.gems * 5);
  }

  List<LeaderboardEntry> _buildRanking() {
    final list = _filterByMyRole
        ? _bots.where((b) => b.profession == widget.profile.profession).toList()
        : List<LeaderboardEntry>.from(_bots);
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

  Widget _buildFilterTabButton({
    required Key key,
    required String label,
    required bool active,
    required Duration animationDuration,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Semantics(
        label: label,
        button: true,
        selected: active,
        onTap: onTap,
        excludeSemantics: true,
        child: GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: AnimatedDefaultTextStyle(
              duration: animationDuration,
              curve: Curves.easeInOutCubic,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : Colors.white70,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The shared highlight travels to the selected filter to clarify scope.
    final filterAnimationDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
    final ranking = _buildRanking();
    final top1 = ranking.isNotEmpty ? ranking[0] : null;
    final top2 = ranking.length > 1 ? ranking[1] : null;
    final top3 = ranking.length > 2 ? ranking[2] : null;
    final rest = ranking.length > 3 ? ranking.sublist(3) : <LeaderboardEntry>[];
    final userRankIdx = ranking.indexWhere((e) => !e.isBot);
    final userRank = userRankIdx == -1 ? ranking.length : userRankIdx + 1;
    final userEntry = userRankIdx == -1 ? null : ranking[userRankIdx];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: 26,
            child: ClipRRect(
              key: const ValueKey('leaderboard_content_panel'),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(30),
              ),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.10, 0.58, 1.0],
                    colors: [
                      Color(0xFFFFC527),
                      Color(0xFFFFC527),
                      Color(0xFFF5AA1D),
                      Color(0xFFFFDD21),
                    ],
                  ),
                ),
                child: CustomPaint(painter: _ArenaArchPainter()),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                const SizedBox(height: 56),

                // Filter Tab Strip: Semua (Global) vs Role yang sedang dipilih player
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131D3A),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFFFE54C),
                        width: 2.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF281270),
                          offset: Offset(0, 3.5),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        const tabSpacing = 4.0;
                        final tabWidth =
                            (constraints.maxWidth - tabSpacing) / 2;
                        return SizedBox(
                          height: 32,
                          child: Stack(
                            children: [
                              AnimatedPositioned(
                                duration: filterAnimationDuration,
                                curve: Curves.easeInOutCubic,
                                left: _filterByMyRole
                                    ? tabWidth + tabSpacing
                                    : 0,
                                top: 0,
                                bottom: 0,
                                width: tabWidth,
                                child: IgnorePointer(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    child: Container(
                                      key: const ValueKey(
                                        'leaderboard_active_filter',
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFF7A67F7),
                                            Color(0xFF5B4ADB),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(13),
                                        border: Border.all(
                                          color: const Color(0xFFDCD2FF),
                                          width: 1.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  _buildFilterTabButton(
                                    key: const ValueKey(
                                      'leaderboard_filter_all',
                                    ),
                                    label: 'Semua',
                                    active: !_filterByMyRole,
                                    animationDuration: filterAnimationDuration,
                                    onTap: () =>
                                        setState(() => _filterByMyRole = false),
                                  ),
                                  const SizedBox(width: tabSpacing),
                                  _buildFilterTabButton(
                                    key: const ValueKey(
                                      'leaderboard_filter_role',
                                    ),
                                    label: widget.profile.profession.title,
                                    active: _filterByMyRole,
                                    animationDuration: filterAnimationDuration,
                                    onTap: () =>
                                        setState(() => _filterByMyRole = true),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Scrollable Podium + Ranked List inside purple arena wall
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(top: 24),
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
                                    Color(0xFF4CE2A2),
                                    Color(0xFF22B96C),
                                  ],
                                  slabLip: const Color(0xFF087A42),
                                  medalColor: const Color(0xFF22B96C),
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
                                    Color(0xFF4A5A80),
                                    Color(0xFF26385D),
                                  ],
                                  slabLip: const Color(0xFF172744),
                                  medalColor: const Color(0xFF26385D),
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
                                    Color(0xFFFFA24A),
                                    Color(0xFFE56D24),
                                  ],
                                  slabLip: const Color(0xFFB84A18),
                                  medalColor: const Color(0xFFE56D24),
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
                          color: Color(0xFFFFD21D),
                          border: Border(
                            top: BorderSide(color: Color(0xFFF4A900), width: 3),
                          ),
                        ),
                        child: Column(
                          children: List.generate(
                            rest.length.clamp(0, 22),
                            (i) => _RankedRowTile(rank: i + 4, entry: rest[i]),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF7A67F7), Color(0xFF5140C9)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFFFBEB),
                      width: 2.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF30239A),
                        offset: Offset(0, 4),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: const GameStrokeText(
                    'PERINGKAT',
                    fontSize: 22,
                    fillColor: Colors.white,
                    strokeColor: Color(0xFF30239A),
                    strokeWidth: 4,
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: 10,
            right: 10,
            child: _RoundHeaderButton(
              icon: Icons.close_rounded,
              colors: const [Color(0xFF6D82C7), Color(0xFF334A82)],
              lipColor: const Color(0xFF1F355E),
              onTap:
                  widget.onClose ??
                  () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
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
                    colors: [Color(0xFF7A67F7), Color(0xFF5140C9)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF30239A),
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFF30239A),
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
                          color: Colors.white,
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
                          color: const Color(0xFFFFD21D),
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
                          color: Colors.white,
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
  final double pedestalHeight;
  final double avatarSize;

  const _PodiumColumn({
    required this.rank,
    required this.entry,
    required this.slabColors,
    required this.slabLip,
    required this.medalColor,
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
        IllustratedCharacter(characterId: entry.characterId, size: avatarSize),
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
            color: const Color(0xFFFFFFFF),
            border: Border.all(color: const Color(0xFF26385D), width: 2.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                firstName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF26385D),
                ),
              ),
              const SizedBox(height: 4),
              _ScoreShieldPill(score: entry.points, compact: true),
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
        color: isMe ? const Color(0xFFFFFDF7) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMe ? const Color(0xFF6D57EF) : const Color(0xFFE8EAF2),
          width: isMe ? 2.4 : 1.6,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFB9C0D5),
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
                color: const Color(0xFF26385D),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F3F8),
              shape: BoxShape.circle,
              border: Border.all(
                color: isMe ? const Color(0xFF6D57EF) : const Color(0xFF26385D),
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
                    color: const Color(0xFF26385D),
                  ),
                ),
                Text(
                  entry.profession.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF667085),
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
        horizontal: compact ? 8 : 10,
        vertical: compact ? 2.5 : 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF26385D), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/misi/hud_xp.png',
            width: compact ? 14 : 16,
            height: compact ? 14 : 16,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 4),
          Text(
            '$score',
            style: GoogleFonts.poppins(
              fontSize: compact ? 10.5 : 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF26385D),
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
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          border: Border.all(color: Colors.white, width: 2.2),
          boxShadow: [
            BoxShadow(
              color: lipColor,
              offset: const Offset(0, 3),
              blurRadius: 0,
            ),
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

    const sparkles = <Offset>[
      Offset(0.08, 0.30),
      Offset(0.22, 0.22),
      Offset(0.50, 0.36),
      Offset(0.70, 0.27),
      Offset(0.92, 0.34),
      Offset(0.13, 0.48),
      Offset(0.82, 0.48),
      Offset(0.38, 0.16),
      Offset(0.62, 0.52),
    ];

    final sparklePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.88)
      ..style = PaintingStyle.fill;
    final smallGlowPaint = Paint()
      ..color = const Color(0xFFFFF4A8).withValues(alpha: 0.82)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < sparkles.length; i++) {
      final sparkle = sparkles[i];
      final radius = i.isEven ? 9.0 : 6.0;
      final center = Offset(size.width * sparkle.dx, size.height * sparkle.dy);
      canvas.drawPath(
        _fourPointStar(center, radius),
        i.isEven ? smallGlowPaint : sparklePaint,
      );
      if (i.isEven) {
        canvas.drawCircle(
          center,
          radius * 0.18,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.95)
            ..style = PaintingStyle.fill,
        );
      }
    }
  }

  Path _fourPointStar(Offset center, double radius) {
    return Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + radius * 0.16,
        center.dy - radius * 0.16,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.16,
        center.dy + radius * 0.16,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.16,
        center.dy + radius * 0.16,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.16,
        center.dy - radius * 0.16,
        center.dx,
        center.dy - radius,
      )
      ..close();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
