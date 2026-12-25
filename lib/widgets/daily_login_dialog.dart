import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DailyLoginDialog extends StatelessWidget {
  static const List<int> rewards = [20, 25, 30, 35, 40, 45, 50];

  /// 1-indexed current day (1..7)
  final int currentDay;
  final bool canClaimToday;
  final VoidCallback onClaim;

  const DailyLoginDialog({
    super.key,
    required this.currentDay,
    required this.canClaimToday,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 22),
              padding: const EdgeInsets.fromLTRB(16, 36, 16, 18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFDE047),
                    Color(0xFFFACC15),
                    Color(0xFFEAB308),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Row 1: Hari 1 - 4
                  Row(
                    children: List.generate(4, (i) {
                      final day = i + 1;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: i < 3 ? 8 : 0),
                          child: _DayRewardCard(
                            day: day,
                            reward: rewards[i],
                            isToday: day == currentDay,
                            isClaimed: day < currentDay ||
                                (day == currentDay && !canClaimToday),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  // Row 2: Hari 5, Hari 6, Hari 7 (2x width)
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _DayRewardCard(
                            day: 5,
                            reward: rewards[4],
                            isToday: 5 == currentDay,
                            isClaimed: 5 < currentDay ||
                                (5 == currentDay && !canClaimToday),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _DayRewardCard(
                            day: 6,
                            reward: rewards[5],
                            isToday: 6 == currentDay,
                            isClaimed: 6 < currentDay ||
                                (6 == currentDay && !canClaimToday),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: _Day7RewardCard(
                          reward: rewards[6],
                          isToday: 7 == currentDay,
                          isClaimed: 7 < currentDay ||
                              (7 == currentDay && !canClaimToday),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // KLAIM button
                  GestureDetector(
                    onTap: canClaimToday
                        ? () {
                            onClaim();
                            Navigator.of(context).pop();
                          }
                        : () => Navigator.of(context).pop(),
                    child: Container(
                      width: 210,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: canClaimToday
                              ? const [Color(0xFF6366F1), Color(0xFF4338CA)]
                              : const [Color(0xFF94A3B8), Color(0xFF64748B)],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: canClaimToday
                                ? const Color(0xFF312E81)
                                : const Color(0xFF475569),
                            offset: const Offset(0, 4),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          canClaimToday ? 'KLAIM' : 'SUDAH DIKLAIM',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Hadiah login direset setiap hari Senin',
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
            // Top "LOGIN" pill
            Positioned(
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 42,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF6366F1), Color(0xFF4338CA)],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'LOGIN',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Top-right Close (X) button
            Positioned(
              top: 8,
              right: -4,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayRewardCard extends StatelessWidget {
  final int day;
  final int reward;
  final bool isToday;
  final bool isClaimed;

  const _DayRewardCard({
    required this.day,
    required this.reward,
    required this.isToday,
    required this.isClaimed,
  });

  @override
  Widget build(BuildContext context) {
    final bool highlight = isToday || isClaimed;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Hari $day',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: highlight
                ? Border.all(color: const Color(0xFF0F172A), width: 1.5)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
                child: Column(
                  children: [
                    Text(
                      'Koin',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    _CoinBadge(size: 38),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4),
                color: highlight
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFFACC15),
                child: Center(
                  child: Text(
                    isClaimed && !isToday ? '✓' : '+$reward',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: highlight ? Colors.white : const Color(0xFF0F172A),
                    ),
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

class _Day7RewardCard extends StatelessWidget {
  final int reward;
  final bool isToday;
  final bool isClaimed;

  const _Day7RewardCard({
    required this.reward,
    required this.isToday,
    required this.isClaimed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Hari 7',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                child: Column(
                  children: [
                    Text(
                      'Kantong Koin',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Icon(
                      Icons.savings_rounded,
                      size: 38,
                      color: Color(0xFFFACC15),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4),
                color: const Color(0xFFFACC15),
                child: Center(
                  child: Text(
                    isClaimed && !isToday ? '✓' : '+$reward',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                    ),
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

class _CoinBadge extends StatelessWidget {
  final double size;

  const _CoinBadge({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
        ),
        border: Border.all(color: const Color(0xFFD97706), width: 2),
      ),
      child: Center(
        child: Icon(
          Icons.star_rounded,
          size: size * 0.58,
          color: const Color(0xFF92400E),
        ),
      ),
    );
  }
}
