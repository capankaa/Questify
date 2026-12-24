import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/challenge_data.dart';
import '../models/challenge_item.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';

/// Playful Challenge Hub offering 2 modes requested by user:
/// 1. Skenario (Essay / scenario-based question)
/// 2. Temukan Kesalahan (Find the mistake)
/// Questions are unlocked & linked directly to learned mission materials.
class CaseStudiesTab extends StatefulWidget {
  final UserProfile profile;
  final List<Mission> missions;
  final Future<void> Function(String challengeId, int coins, int gems)
  onCompleteChallenge;

  const CaseStudiesTab({
    super.key,
    required this.profile,
    required this.missions,
    required this.onCompleteChallenge,
  });

  @override
  State<CaseStudiesTab> createState() => _CaseStudiesTabState();
}

class _CaseStudiesTabState extends State<CaseStudiesTab> {
  ChallengeType _mode = ChallengeType.scenario;

  int get _completedMissionsCount =>
      widget.missions.where((m) => m.status == MissionStatus.completed).length;

  void _openScenarioModal(ScenarioChallenge item) {
    final alreadyDone = widget.profile.isChallengeCompleted(item.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ScenarioPlaySheet(
        item: item,
        characterId: widget.profile.characterId,
        alreadyDone: alreadyDone,
        onPassed: () async {
          if (!alreadyDone) {
            await widget.onCompleteChallenge(
              item.id,
              item.rewardCoins,
              item.rewardGems,
            );
          }
        },
      ),
    );
  }

  void _openFindMistakeModal(FindMistakeChallenge item) {
    final alreadyDone = widget.profile.isChallengeCompleted(item.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FindMistakePlaySheet(
        item: item,
        characterId: widget.profile.characterId,
        alreadyDone: alreadyDone,
        onPassed: () async {
          if (!alreadyDone) {
            await widget.onCompleteChallenge(
              item.id,
              item.rewardCoins,
              item.rewardGems,
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scenarios = ChallengeData.scenariosFor(widget.profile.profession);
    final mistakes = ChallengeData.findMistakesFor(widget.profile.profession);
    final completedCount = widget.profile.completedChallengeIds.length;
    final totalCount = scenarios.length + mistakes.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF4F46E5),
              Color(0xFF6366F1),
              Color(0xFFE0F2FE),
              Color(0xFFF0F9FF),
            ],
            stops: [0.0, 0.22, 0.45, 1.0],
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
                    // Hero Banner
                    GameChunkyCard(
                      color: const Color(0xFF1E2B58),
                      borderColor: GamePalette.goldBright,
                      lipColor: GamePalette.navyOutline,
                      borderWidth: 2.8,
                      child: Row(
                        children: [
                          IllustratedCharacter(
                            characterId: widget.profile.characterId,
                            size: 62,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const GameStrokeText(
                                  'ARENA CHALLENGE!',
                                  fontSize: 18,
                                  fillColor: GamePalette.goldBright,
                                  strokeColor: GamePalette.navyOutline,
                                  textAlign: TextAlign.left,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Uji materi yang sudah dipelajari! ($completedCount/$totalCount selesai)',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.2,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Playful 2-Mode Switcher
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: GamePalette.navyDeep.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: GamePalette.navyRim,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _ModeTabButton(
                              active: _mode == ChallengeType.scenario,
                              label: 'Skenario (Essay)',
                              icon: Icons.edit_note_rounded,
                              activeColors: const [
                                GamePalette.eventPurpleTop,
                                GamePalette.eventPurpleBot,
                              ],
                              onTap: () => setState(
                                () => _mode = ChallengeType.scenario,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _ModeTabButton(
                              active: _mode == ChallengeType.findMistake,
                              label: 'Temukan Salah',
                              icon: Icons.search_rounded,
                              activeColors: const [
                                GamePalette.newOrangeTop,
                                GamePalette.newOrangeBot,
                              ],
                              onTap: () => setState(
                                () => _mode = ChallengeType.findMistake,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_mode == ChallengeType.scenario)
                      ...scenarios.map((sc) {
                        final locked =
                            _completedMissionsCount <
                            sc.requiredCompletedMissions;
                        final done = widget.profile.isChallengeCompleted(sc.id);
                        return _ChallengeCard(
                          badgeText: 'SKENARIO • LV.${sc.requiredLevel}',
                          topicTag: sc.topicTag,
                          title: sc.title,
                          subtitle: sc.scenario,
                          rewardCoins: sc.rewardCoins,
                          rewardGems: sc.rewardGems,
                          isLocked: locked,
                          isDone: done,
                          lockHint:
                              'Selesaikan ${sc.requiredCompletedMissions} misi dulu',
                          accentTop: GamePalette.eventPurpleTop,
                          accentBot: GamePalette.eventPurpleBot,
                          icon: Icons.psychology_rounded,
                          onTap: locked ? null : () => _openScenarioModal(sc),
                        );
                      })
                    else
                      ...mistakes.map((fm) {
                        final locked =
                            _completedMissionsCount <
                            fm.requiredCompletedMissions;
                        final done = widget.profile.isChallengeCompleted(fm.id);
                        return _ChallengeCard(
                          badgeText: 'DETEKTIF • LV.${fm.requiredLevel}',
                          topicTag: fm.topicTag,
                          title: fm.title,
                          subtitle: fm.contextHint,
                          rewardCoins: fm.rewardCoins,
                          rewardGems: fm.rewardGems,
                          isLocked: locked,
                          isDone: done,
                          lockHint:
                              'Selesaikan ${fm.requiredCompletedMissions} misi dulu',
                          accentTop: GamePalette.newOrangeTop,
                          accentBot: GamePalette.newOrangeBot,
                          icon: Icons.bug_report_rounded,
                          onTap: locked
                              ? null
                              : () => _openFindMistakeModal(fm),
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

class _ModeTabButton extends StatelessWidget {
  final bool active;
  final String label;
  final IconData icon;
  final List<Color> activeColors;
  final VoidCallback onTap;

  const _ModeTabButton({
    required this.active,
    required this.label,
    required this.icon,
    required this.activeColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          gradient: active ? LinearGradient(colors: activeColors) : null,
          borderRadius: BorderRadius.circular(15),
          border: active ? Border.all(color: Colors.white, width: 1.8) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: active ? Colors.white : Colors.white60),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : Colors.white70,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final String badgeText;
  final String topicTag;
  final String title;
  final String subtitle;
  final int rewardCoins;
  final int rewardGems;
  final bool isLocked;
  final bool isDone;
  final String lockHint;
  final Color accentTop;
  final Color accentBot;
  final IconData icon;
  final VoidCallback? onTap;

  const _ChallengeCard({
    required this.badgeText,
    required this.topicTag,
    required this.title,
    required this.subtitle,
    required this.rewardCoins,
    required this.rewardGems,
    required this.isLocked,
    required this.isDone,
    required this.lockHint,
    required this.accentTop,
    required this.accentBot,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GameChunkyCard(
        color: isLocked ? const Color(0xFFF1F5F9) : Colors.white,
        borderColor: isDone
            ? GamePalette.greenFace
            : isLocked
            ? const Color(0xFFCBD5E1)
            : accentTop,
        lipColor: isDone
            ? GamePalette.greenLip
            : isLocked
            ? const Color(0xFF94A3B8)
            : accentBot,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isLocked
                          ? const [Color(0xFF94A3B8), Color(0xFF64748B)]
                          : [accentTop, accentBot],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isLocked ? Icons.lock_rounded : icon,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        badgeText,
                        style: GoogleFonts.poppins(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isDone
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFFF8DC),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isDone
                          ? GamePalette.greenFace
                          : GamePalette.goldFace,
                    ),
                  ),
                  child: Text(
                    isDone ? '✓ SELESAI' : '+$rewardCoins 🪙 +$rewardGems 💎',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDone
                          ? GamePalette.greenLip
                          : const Color(0xFF92400E),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: isLocked ? Colors.black45 : GamePalette.navyDeep,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12.8,
                fontWeight: FontWeight.w700,
                color: isLocked ? Colors.black38 : const Color(0xFF475569),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            if (isLocked)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      size: 16,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      lockHint,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              )
            else
              GameGlossyButton(
                label: isDone ? 'MAINKAN LAGI' : 'MULAI TANTANGAN!',
                icon: isDone ? Icons.refresh_rounded : Icons.play_arrow_rounded,
                gradientColors: isDone
                    ? const [GamePalette.skyPlusTop, GamePalette.skyPlusFace]
                    : [accentTop, accentBot],
                lipColor: isDone ? GamePalette.skyPlusLip : accentBot,
                onPressed: onTap,
              ),
          ],
        ),
      ),
    );
  }
}

class _ScenarioPlaySheet extends StatefulWidget {
  final ScenarioChallenge item;
  final int characterId;
  final bool alreadyDone;
  final Future<void> Function() onPassed;

  const _ScenarioPlaySheet({
    required this.item,
    required this.characterId,
    required this.alreadyDone,
    required this.onPassed,
  });

  @override
  State<_ScenarioPlaySheet> createState() => _ScenarioPlaySheetState();
}

class _ScenarioPlaySheetState extends State<_ScenarioPlaySheet> {
  final TextEditingController _controller = TextEditingController();
  bool _evaluated = false;
  int _matchedPoints = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submitEssay() async {
    final text = _controller.text.trim().toLowerCase();
    if (text.length < 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tulis jawaban skenario minimal 15 karakter ya!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    var hits = 0;
    for (final kw in widget.item.expectedKeywords) {
      if (text.contains(kw.toLowerCase())) hits++;
    }

    setState(() {
      _evaluated = true;
      _matchedPoints = hits;
    });

    if (hits >= 1 || text.split(' ').length >= 8) {
      await widget.onPassed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(18, 12, 18, 22 + bottomInset),
      decoration: const BoxDecoration(
        color: Color(0xFFF5F3FF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: GamePalette.eventPurpleTop, width: 3),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IllustratedCharacter(
                    characterId: widget.characterId,
                    size: 52,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.item.title,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GamePalette.navyDeep,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GameChunkyCard(
                color: Colors.white,
                borderColor: GamePalette.eventPurpleTop,
                lipColor: GamePalette.eventPurpleBot,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SKENARIO:',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: GamePalette.eventPurpleBot,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.item.scenario,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF334155),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.item.question,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: GamePalette.navyDeep,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                maxLines: 4,
                enabled: !_evaluated,
                decoration: InputDecoration(
                  hintText: 'Tulis analisis & solusimu di sini...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: GamePalette.eventPurpleTop,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: GamePalette.eventPurpleTop,
                      width: 2,
                    ),
                  ),
                ),
              ),
              if (_evaluated) ...[
                const SizedBox(height: 12),
                GameChunkyCard(
                  color: const Color(0xFFDCFCE7),
                  borderColor: GamePalette.greenFace,
                  lipColor: GamePalette.greenLip,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mantap! ($_matchedPoints kata kunci relevan terdeteksi) 🎉',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF14532D),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Contoh Jawaban Ideal:',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF166534),
                        ),
                      ),
                      Text(
                        widget.item.sampleAnswer,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF14532D),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (!_evaluated)
                GameGlossyButton.purple(
                  label: 'KIRIM & DAPAT +${widget.item.rewardCoins} KOIN!',
                  icon: Icons.send_rounded,
                  onPressed: _submitEssay,
                )
              else
                GameGlossyButton(
                  label: 'TUTUP & LANJUT',
                  onPressed: () => Navigator.of(context).pop(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FindMistakePlaySheet extends StatefulWidget {
  final FindMistakeChallenge item;
  final int characterId;
  final bool alreadyDone;
  final Future<void> Function() onPassed;

  const _FindMistakePlaySheet({
    required this.item,
    required this.characterId,
    required this.alreadyDone,
    required this.onPassed,
  });

  @override
  State<_FindMistakePlaySheet> createState() => _FindMistakePlaySheetState();
}

class _FindMistakePlaySheetState extends State<_FindMistakePlaySheet> {
  int? _picked;
  bool _checked = false;

  Future<void> _check() async {
    if (_picked == null) return;
    final right = _picked == widget.item.mistakeIndex;
    setState(() => _checked = true);
    if (right) {
      await widget.onPassed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCorrect = _checked && _picked == widget.item.mistakeIndex;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFBEB),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: GamePalette.newOrangeTop, width: 3),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IllustratedCharacter(
                    characterId: widget.characterId,
                    size: 52,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.item.title,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: GamePalette.navyDeep,
                          ),
                        ),
                        Text(
                          widget.item.contextHint,
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF92400E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...List.generate(widget.item.lines.length, (i) {
                final line = widget.item.lines[i];
                final isPicked = _picked == i;
                final isTarget = i == widget.item.mistakeIndex;

                Color bg = Colors.white;
                Color border = const Color(0xFFFCD34D);
                Color lip = const Color(0xFFD97706);

                if (_checked) {
                  if (isTarget) {
                    bg = const Color(0xFFDCFCE7);
                    border = GamePalette.greenFace;
                    lip = GamePalette.greenLip;
                  } else if (isPicked) {
                    bg = const Color(0xFFFFE4E6);
                    border = GamePalette.coralFace;
                    lip = GamePalette.coralLip;
                  }
                } else if (isPicked) {
                  bg = const Color(0xFFFFEDD5);
                  border = GamePalette.newOrangeBot;
                  lip = const Color(0xFF9A3412);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: _checked ? null : () => setState(() => _picked = i),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: border, width: 2.3),
                        boxShadow: [
                          BoxShadow(
                            color: lip,
                            offset: const Offset(0, 3),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: GamePalette.navyPill,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                line.label,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: GamePalette.goldBright,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              line.content,
                              style: GoogleFonts.poppins(
                                fontSize: 13.2,
                                fontWeight: FontWeight.w600,
                                color: GamePalette.navyDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              if (_checked) ...[
                const SizedBox(height: 6),
                GameChunkyCard(
                  color: isCorrect
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFFE4E6),
                  borderColor: isCorrect
                      ? GamePalette.greenFace
                      : GamePalette.coralFace,
                  lipColor: isCorrect
                      ? GamePalette.greenLip
                      : GamePalette.coralLip,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCorrect
                            ? 'Ketemu! Mata Detektifmu Tajam! 🕵️‍♂️'
                            : 'Belum Tepat! Ini Kesalahan Sebenarnya:',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isCorrect
                              ? const Color(0xFF14532D)
                              : const Color(0xFF881337),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.item.explanation,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Perbaikan: ${widget.item.fixSuggestion}',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF166534),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (!_checked)
                GameGlossyButton.gold(
                  label: 'CEK KESALAHAN!',
                  icon: Icons.search_rounded,
                  onPressed: _picked == null ? null : _check,
                )
              else
                GameGlossyButton(
                  label: isCorrect ? 'TUTUP & AMBIL HADIAH' : 'COBA LAGI',
                  onPressed: () {
                    if (isCorrect) {
                      Navigator.of(context).pop();
                    } else {
                      setState(() {
                        _checked = false;
                        _picked = null;
                      });
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
