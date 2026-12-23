import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/leaderboard_data.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';

class LeaderboardTab extends StatefulWidget {
  final UserProfile profile;
  final List<Mission> missions;

  const LeaderboardTab({
    super.key,
    required this.profile,
    required this.missions,
  });
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/leaderboard_entry.dart';
import '../models/user_profile.dart';
import '../theme/app_colors.dart';
import '../widgets/illustrated_character.dart';
import '../widgets/tactile_card.dart';

class LeaderboardTab extends StatefulWidget {
  final UserProfile profile;

  const LeaderboardTab({super.key, required this.profile});

  @override
  State<LeaderboardTab> createState() => _LeaderboardTabState();
}

class _LeaderboardTabState extends State<LeaderboardTab> {
  int _filterIndex = 0; // 0 = Mingguan, 1 = Semua, 2 = Teman

  @override
  Widget build(BuildContext context) {
    final userMissionsDone = widget.missions
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final userStars = widget.missions.fold<int>(0, (s, m) => s + m.stars);
    final entries = LeaderboardData.build(
      profile: widget.profile,
      userMissionsDone: userMissionsDone,
      userStars: userStars,
      userChallengesDone: widget.profile.completedChallengeIds.length,
      weeklyMode: _filterIndex == 0,
      friendsOnly: _filterIndex == 2,
    );

    final top3 = entries.take(3).toList();
    final userRank = entries.indexWhere((e) => e.isCurrentUser) + 1;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0284C7),
              Color(0xFF38BDF8),
              Color(0xFFE0F2FE),
              Color(0xFFF8FAFC),
            ],
            stops: [0.0, 0.25, 0.52, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              GameTopHudBar(
                energy: widget.profile.energy,
                maxEnergy: UserProfile.maxEnergy,
                gems: widget.profile.gems,
                coins: widget.profile.coins,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 118),
                  children: [
                    const Center(
                      child: GameStrokeText(
                        'PAPAN PERINGKAT',
                        fontSize: 22,
                        fillColor: GamePalette.goldBright,
                        strokeColor: GamePalette.navyDeep,
                        strokeWidth: 4,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Filter Switcher
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: GamePalette.navyDeep.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: GamePalette.navyRim,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          _RankFilterChip(
                            label: 'Mingguan',
                            selected: _filterIndex == 0,
                            onTap: () => setState(() => _filterIndex = 0),
                          ),
                          _RankFilterChip(
                            label: 'Semua',
                            selected: _filterIndex == 1,
                            onTap: () => setState(() => _filterIndex = 1),
                          ),
                          _RankFilterChip(
                            label: 'Teman',
                            selected: _filterIndex == 2,
                            onTap: () => setState(() => _filterIndex = 2),
  final Random _random = Random();
  late List<LeaderboardEntry> _bots;
  Timer? _botTimer;
  String? _lastUpdatedBotName;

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
    final updateCount = _random.nextBool() ? 1 : 2;
    final updatedBots = List<LeaderboardEntry>.from(_bots);
    String? recentName;

    for (var i = 0; i < updateCount; i++) {
      final idx = _random.nextInt(updatedBots.length);
      final gain = 10 + _random.nextInt(26); // +10 .. +35 pts
      updatedBots[idx] = updatedBots[idx].copyWith(
        points: updatedBots[idx].points + gain,
      );
      recentName = '${updatedBots[idx].name} (+$gain pts)';
    }

    setState(() {
      _bots = updatedBots;
      _lastUpdatedBotName = recentName;
    });
  }

  List<LeaderboardEntry> _buildSortedEntries() {
    final userEntry = LeaderboardEntry(
      id: 'current_user',
      name: widget.profile.name,
      characterId: widget.profile.characterId,
      profession: widget.profile.profession,
      points: widget.profile.leaderboardPoints,
      isBot: false,
    );

    final all = [..._bots, userEntry];
    all.sort((a, b) => b.points.compareTo(a.points));
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final entries = _buildSortedEntries();
    final userRank = entries.indexWhere((e) => !e.isBot) + 1;
    final topThree = entries.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Leaderboard Arena',
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Selesaikan arena & challenge untuk naik peringkat!',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF10B981).withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'LIVE',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF047857),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_lastUpdatedBotName != null) ...[
                      const SizedBox(height: 10),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Container(
                          key: ValueKey(_lastUpdatedBotName),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.indigo.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                size: 16,
                                color: AppColors.indigo,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Aktivitas terbaru: $_lastUpdatedBotName',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.indigo,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TactileCard(
                      color: const Color(0xFFEEF2FF),
                      borderColor: AppColors.indigo.withValues(alpha: 0.35),
                      lipColor: AppColors.indigo.withValues(alpha: 0.25),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          IllustratedCharacter(
                            characterId: widget.profile.characterId,
                            size: 48,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Peringkat Kamu Saat Ini',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.indigo,
                                  ),
                                ),
                                Text(
                                  '#$userRank dari ${entries.length} Pemain',
                                  style: GoogleFonts.poppins(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.indigo,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '${widget.profile.leaderboardPoints} pts',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Cute Top 3 Podium
                    if (top3.length >= 3)
                    if (topThree.length >= 3)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: _PodiumColumn(
                              entry: top3[1],
                              rank: 2,
                              pedestalHeight: 68,
                              colors: const [
                                Color(0xFFE2E8F0),
                                Color(0xFF94A3B8),
                              ],
                            child: _PodiumCard(
                              entry: topThree[1],
                              rank: 2,
                              height: 128,
                              accentColor: const Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _PodiumColumn(
                              entry: top3[0],
                              rank: 1,
                              pedestalHeight: 92,
                              colors: const [
                                GamePalette.goldBright,
                                GamePalette.goldFace,
                              ],
                            child: _PodiumCard(
                              entry: topThree[0],
                              rank: 1,
                              height: 148,
                              accentColor: const Color(0xFFF59E0B),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _PodiumColumn(
                              entry: top3[2],
                              rank: 3,
                              pedestalHeight: 54,
                              colors: const [
                                Color(0xFFFDBA74),
                                Color(0xFFEA580C),
                              ],
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),

                    // User rank highlight banner
                    GameChunkyCard(
                      color: const Color(0xFF152542),
                      borderColor: GamePalette.goldBright,
                      lipColor: GamePalette.navyOutline,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: GamePalette.goldFace,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Center(
                              child: Text(
                                '#$userRank',
                                style: GoogleFonts.fredoka(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF6B3100),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Posisimu sekarang • Terus kumpulkan bintang!',
                              style: GoogleFonts.nunito(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Full List
                    ...List.generate(entries.length, (i) {
                      final entry = entries[i];
                      final rank = i + 1;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GameChunkyCard(
                          color: entry.isCurrentUser
                              ? const Color(0xFFFFFBEB)
                              : Colors.white,
                          borderColor: entry.isCurrentUser
                              ? GamePalette.goldFace
                              : const Color(0xFFBFDBFE),
                          lipColor: entry.isCurrentUser
                              ? GamePalette.goldLip
                              : const Color(0xFF93C5FD),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 30,
                                child: Text(
                                  rank == 1
                                      ? '🥇'
                                      : rank == 2
                                      ? '🥈'
                                      : rank == 3
                                      ? '🥉'
                                      : '#$rank',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.fredoka(
                                    fontSize: rank <= 3 ? 20 : 14,
                                    fontWeight: FontWeight.w700,
                                    color: GamePalette.navyDeep,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              IllustratedCharacter(
                                characterId: entry.characterId,
                                size: 42,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.isCurrentUser
                                          ? '${entry.name} (Kamu)'
                                          : entry.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.fredoka(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: GamePalette.navyDeep,
                                      ),
                                    ),
                                    Text(
                                      '${entry.professionLabel} • ${entry.missionsDone} misi • ${entry.stars} ★',
                                      style: GoogleFonts.nunito(
                                        fontSize: 11.2,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: GamePalette.navyPill,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${entry.score}',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: GamePalette.goldBright,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RankFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RankFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [GamePalette.skyPlusTop, GamePalette.skyPlusFace],
                  )
                : null,
            borderRadius: BorderRadius.circular(13),
            border: selected
                ? Border.all(color: Colors.white, width: 1.5)
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : Colors.white70,
            ),
          ),
        ),
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final double pedestalHeight;
  final List<Color> colors;

  const _PodiumColumn({
    required this.entry,
    required this.rank,
    required this.pedestalHeight,
    required this.colors,
                            child: _PodiumCard(
                              entry: topThree[2],
                              rank: 3,
                              height: 118,
                              accentColor: const Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              sliver: SliverList.separated(
                itemCount: entries.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  final rank = index + 1;
                  final isUser = !entry.isBot;

                  return TactileCard(
                    color: isUser ? const Color(0xFFE0E7FF) : Colors.white,
                    borderColor: isUser
                        ? AppColors.indigo
                        : const Color(0xFFE2E8F0),
                    lipColor: isUser
                        ? AppColors.indigo.withValues(alpha: 0.45)
                        : const Color(0xFFCBD5E1),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: Text(
                            '#$rank',
                            maxLines: 1,
                            softWrap: false,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: rank <= 3
                                  ? const Color(0xFFD97706)
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        IllustratedCharacter(
                          characterId: entry.characterId,
                          size: 40,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      entry.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (entry.isBot) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'BOT',
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                entry.profession.title,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${entry.points} pts',
                          maxLines: 1,
                          softWrap: false,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isUser
                                ? AppColors.indigo
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PodiumCard extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final double height;
  final Color accentColor;

  const _PodiumCard({
    required this.entry,
    required this.rank,
    required this.height,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rank == 1)
          const Icon(
            Icons.workspace_premium_rounded,
            color: GamePalette.goldBright,
            size: 28,
          ),
        IllustratedCharacter(
          characterId: entry.characterId,
          size: rank == 1 ? 62 : 52,
        ),
        const SizedBox(height: 4),
        Text(
          entry.name.split(' ').first,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.fredoka(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: GamePalette.navyDeep,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: pedestalHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            border: Border.all(color: Colors.white, width: 2.2),
            boxShadow: const [
              BoxShadow(
                color: GamePalette.navyOutline,
                offset: Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GameStrokeText(
                '#$rank',
                fontSize: rank == 1 ? 24 : 19,
                fillColor: Colors.white,
                strokeColor: GamePalette.navyDeep,
              ),
              Text(
                '${entry.score}',
                style: GoogleFonts.fredoka(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: GamePalette.navyDeep,
                ),
              ),
            ],
          ),
        ),
      ],
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withValues(alpha: 0.6), width: 1.8),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '#$rank',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 6),
          IllustratedCharacter(characterId: entry.characterId, size: 38),
          const SizedBox(height: 4),
          Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            '${entry.points} pts',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
