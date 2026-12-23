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
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Cute Top 3 Podium
                    if (top3.length >= 3)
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
    );
  }
}
