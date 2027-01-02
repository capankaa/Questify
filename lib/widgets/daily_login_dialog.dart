import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'game_ui.dart';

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
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              key: const ValueKey('daily_login_dialog_frame'),
              margin: const EdgeInsets.only(top: 22),
              padding: const EdgeInsets.fromLTRB(14, 28, 14, 12),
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
                            isClaimed:
                                day < currentDay ||
                                (day == currentDay && !canClaimToday),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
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
                            isClaimed:
                                5 < currentDay ||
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
                            isClaimed:
                                6 < currentDay ||
                                (6 == currentDay && !canClaimToday),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: _Day7RewardCard(
                          reward: rewards[6],
                          isToday: 7 == currentDay,
                          isClaimed:
                              7 < currentDay ||
                              (7 == currentDay && !canClaimToday),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // KLAIM button
                  GestureDetector(
                    onTap: canClaimToday
                        ? () {
                            onClaim();
                            Navigator.of(context).pop();
                          }
                        : () => Navigator.of(context).pop(),
                    child: Container(
                      key: const ValueKey('daily_login_claim_button'),
                      width: 180,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: canClaimToday
                              ? const [Color(0xFF7A67F7), Color(0xFF5B4ADB)]
                              : const [Color(0xFF94A3B8), Color(0xFF64748B)],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: canClaimToday
                                ? const Color(0xFF30239A)
                                : const Color(0xFF475569),
                            offset: const Offset(0, 4),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: GameStrokeText(
                            canClaimToday ? 'KLAIM' : 'SUDAH DIKLAIM',
                            fontSize: 18,
                            fillColor: Colors.white,
                            strokeColor: const Color(0xFF30239A),
                            strokeWidth: 3.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Hadiah login direset setiap hari Senin',
                    style: GoogleFonts.poppins(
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
              top: -10,
              child: Container(
                key: const ValueKey('daily_login_title'),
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
                  'LOGIN',
                  fontSize: 22,
                  fillColor: Colors.white,
                  strokeColor: Color(0xFF30239A),
                  strokeWidth: 4,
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
                  key: const ValueKey('daily_login_close_button'),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF6D82C7), Color(0xFF334A82)],
                    ),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF1F355E),
                        offset: Offset(0, 3),
                        blurRadius: 0,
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

class DailyLoginClaimedDialog extends StatelessWidget {
  final int currentDay;
  final int reward;

  const DailyLoginClaimedDialog({
    super.key,
    required this.currentDay,
    required this.reward,
  });

  @override
  Widget build(BuildContext context) {
    return ClaimedRewardDialog(
      contextLabel: 'HARI $currentDay',
      rewardCoins: reward,
      description: 'Hadiah login harian berhasil diklaim.',
      onContinue: () => Navigator.of(context).pop(),
      frameKey: const ValueKey('daily_login_claimed_dialog_frame'),
      titleKey: const ValueKey('daily_login_claimed_title'),
      continueButtonKey: const ValueKey('daily_login_claimed_continue_button'),
    );
  }
}

class ClaimedRewardDialog extends StatelessWidget {
  final String contextLabel;
  final int rewardCoins;
  final int? rewardGems;
  final String description;
  final VoidCallback onContinue;
  final Key? frameKey;
  final Key? titleKey;
  final Key? continueButtonKey;

  const ClaimedRewardDialog({
    super.key,
    required this.contextLabel,
    required this.rewardCoins,
    this.rewardGems,
    required this.description,
    required this.onContinue,
    this.frameKey,
    this.titleKey,
    this.continueButtonKey,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              key: frameKey,
              margin: const EdgeInsets.only(top: 22),
              padding: const EdgeInsets.fromLTRB(20, 38, 20, 18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFFACC15), width: 3),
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
                  const _CoinBadge(size: 54),
                  const SizedBox(height: 10),
                  Text(
                    contextLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (rewardGems == null)
                    GameStrokeText(
                      '+$rewardCoins KOIN',
                      fontSize: 26,
                      fillColor: const Color(0xFFFDE047),
                      strokeColor: const Color(0xFFD97706),
                      strokeWidth: 4,
                    )
                  else
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GameStrokeText(
                            '+$rewardCoins KOIN',
                            key: const ValueKey('claimed_reward_coins'),
                            fontSize: 24,
                            fillColor: const Color(0xFFFDE047),
                            strokeColor: const Color(0xFFD97706),
                            strokeWidth: 4,
                          ),
                          const SizedBox(width: 8),
                          GameStrokeText(
                            '+$rewardGems XP',
                            key: const ValueKey('claimed_reward_gems'),
                            fontSize: 24,
                            fillColor: const Color(0xFFFDE047),
                            strokeColor: const Color(0xFFD97706),
                            strokeWidth: 4,
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                      color: const Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(height: 18),
                  GameGlossyButton(
                    key: continueButtonKey,
                    label: 'LANJUTKAN',
                    onPressed: onContinue,
                    gradientColors: const [
                      Color(0xFF7A67F7),
                      Color(0xFF5B4ADB),
                    ],
                    lipColor: const Color(0xFF30239A),
                    borderColor: Colors.transparent,
                    expand: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 12,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -10,
              child: Container(
                key: titleKey,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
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
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: GameStrokeText(
                    'KLAIM BERHASIL',
                    fontSize: 20,
                    fillColor: Colors.white,
                    strokeColor: Color(0xFF30239A),
                    strokeWidth: 3.5,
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
                    _CoinBadge(size: 34),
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
                      size: 34,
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
